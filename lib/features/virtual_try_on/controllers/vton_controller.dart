import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/error_response.dart';
import 'package:kk_thotix_norvex_lunaro/features/virtual_try_on/domain/models/vton_models.dart';
import 'package:kk_thotix_norvex_lunaro/features/virtual_try_on/domain/repositories/vton_repository.dart';

class VtonController extends ChangeNotifier {
  final VtonRepository repository;
  VtonController({required this.repository});

  VtonStatusModel? _status;
  VtonStatusModel? get status => _status;

  VtonSessionModel? _activeSession;
  VtonSessionModel? get activeSession => _activeSession;

  bool _isStatusLoading = false;
  bool get isStatusLoading => _isStatusLoading;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  bool _isPolling = false;
  bool get isPolling => _isPolling;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Timer? _pollTimer;
  CancelToken? _activeCancelToken;
  int _pollAttempts = 0;
  int _generationNonce = 0;

  void resetSession({bool notify = true, bool clearStatus = false}) {
    _generationNonce++;
    _stopPolling();
    _activeCancelToken?.cancel('reset');
    _activeCancelToken = null;
    _activeSession = null;
    if (clearStatus) {
      _status = null;
    }
    _errorMessage = null;
    _isSubmitting = false;
    if (notify) notifyListeners();
  }

  /// Called from `VirtualTryOnScreen.dispose()` so navigating away immediately halts
  /// in-flight uploads, stops chained polling, and cleans up temporary share files.
  void cancelActiveWork() {
    _generationNonce++;
    _stopPolling();
    _activeCancelToken?.cancel('screen_disposed');
    _activeCancelToken = null;
    _isSubmitting = false;
    repository.cleanupTempFiles();
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _isPolling = false;
    _pollAttempts = 0;
  }

  Future<void> loadStatus({bool isGuest = false}) async {
    _isStatusLoading = true;
    notifyListeners();

    final resp = await repository.getStatus(isGuest: isGuest);
    _isStatusLoading = false;
    if (resp.response != null && resp.response!.statusCode == 200 && resp.response!.data is Map<String, dynamic>) {
      _status = VtonStatusModel.fromJson(resp.response!.data as Map<String, dynamic>);
    }
    notifyListeners();
  }

  Future<void> startTryOn({
    required int productId,
    XFile? photo,
    int? savedPhotoId,
    String? colorHex,
    String? sizeLabel,
    String fitPreference = 'regular',
    bool savePhoto = false,
    bool isGuest = false,
  }) async {
    final nonce = ++_generationNonce;
    _stopPolling();
    _activeCancelToken?.cancel('new_session');
    _activeCancelToken = CancelToken();

    _isSubmitting = true;
    _errorMessage = null;
    _activeSession = null;
    notifyListeners();

    final resp = await repository.createSession(
      productId: productId,
      photo: photo,
      savedPhotoId: savedPhotoId,
      colorHex: colorHex,
      sizeLabel: sizeLabel,
      fitPreference: fitPreference,
      savePhoto: savePhoto,
      isGuest: isGuest,
      cancelToken: _activeCancelToken,
    );

    if (nonce != _generationNonce) return;

    _isSubmitting = false;

    if (resp.response != null &&
        (resp.response!.statusCode == 200 || resp.response!.statusCode == 202) &&
        resp.response!.data is Map<String, dynamic>) {
      final data = resp.response!.data as Map<String, dynamic>;
      if (data['session'] is Map<String, dynamic>) {
        _activeSession = VtonSessionModel.fromJson(data['session'] as Map<String, dynamic>);
      }
      if (data['quota'] is Map<String, dynamic> && _status != null) {
        _status = VtonStatusModel(
          enabled: _status!.enabled,
          allowGuests: _status!.allowGuests,
          retentionHours: _status!.retentionHours,
          quota: VtonQuotaModel.fromJson(data['quota'] as Map<String, dynamic>),
          savedPhoto: _status!.savedPhoto,
        );
      }

      notifyListeners();

      if (_activeSession != null && _activeSession!.isPending) {
        _scheduleNextPoll(_activeSession!.uuid, isGuest: isGuest, nonce: nonce);
      }
      return;
    }

    _errorMessage = _extractErrorMessage(resp.error) ?? 'vton_err_start_failed';
    notifyListeners();
  }

  /// Non-overlapping chained single-shot polling that halts immediately on terminal errors (4xx/5xx).
  void _scheduleNextPoll(String uuid, {required bool isGuest, required int nonce}) {
    _pollTimer?.cancel();
    if (nonce != _generationNonce) return;

    _isPolling = true;
    if (_pollAttempts == 0) {
      notifyListeners();
    }

    _pollTimer = Timer(const Duration(seconds: 2), () async {
      if (nonce != _generationNonce) return;

      _pollAttempts++;
      if (_pollAttempts > 40) {
        _stopPolling();
        _errorMessage = 'vton_err_timeout';
        notifyListeners();
        return;
      }

      final resp = await repository.getSession(
        uuid,
        isGuest: isGuest,
        cancelToken: _activeCancelToken,
      );
      if (nonce != _generationNonce) return;

      final statusCode = resp.response?.statusCode;
      if (statusCode == 200 && resp.response?.data is Map<String, dynamic>) {
        final data = resp.response!.data as Map<String, dynamic>;
        if (data['session'] is Map<String, dynamic>) {
          _activeSession = VtonSessionModel.fromJson(data['session'] as Map<String, dynamic>);
          if (_activeSession!.isCompleted) {
            _stopPolling();
            loadStatus(isGuest: isGuest);
            notifyListeners();
            return;
          }
          if (_activeSession!.isFailed) {
            _stopPolling();
            _errorMessage = _activeSession!.errorMessage ?? 'vton_err_generation_failed';
            notifyListeners();
            return;
          }
        }
        _scheduleNextPoll(uuid, isGuest: isGuest, nonce: nonce);
        return;
      }

      // Stop immediately on terminal HTTP/API errors instead of spinning for 80 seconds!
      if (resp.error != null || (statusCode != null && statusCode >= 400)) {
        _stopPolling();
        _errorMessage = _extractErrorMessage(resp.error) ?? 'vton_err_poll_failed';
        notifyListeners();
        return;
      }

      _scheduleNextPoll(uuid, isGuest: isGuest, nonce: nonce);
    });
  }

  Future<bool> deleteActiveSession({bool isGuest = false}) async {
    final uuid = _activeSession?.uuid;
    _generationNonce++;
    _stopPolling();
    _activeCancelToken?.cancel('deleted');
    _activeCancelToken = null;

    if (uuid != null && uuid.isNotEmpty) {
      final resp = await repository.deleteSession(uuid, isGuest: isGuest);
      final ok = resp.response != null && (resp.response!.statusCode == 200 || resp.response!.statusCode == 404);
      if (!ok) {
        _errorMessage = _extractErrorMessage(resp.error) ?? 'vton_err_delete_failed';
        notifyListeners();
        return false;
      }
    }

    await repository.cleanupTempFiles();
    _activeSession = null;
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  Future<bool> deleteSavedPhoto({bool isGuest = false}) async {
    final resp = await repository.deleteSavedPhoto();
    if (resp.response != null && resp.response!.statusCode == 200) {
      await loadStatus(isGuest: isGuest);
      return true;
    }
    return false;
  }

  Future<File?> prepareShareableResultFile() async {
    final sess = _activeSession;
    if (sess == null || sess.resultImageUrl == null || sess.resultImageUrl!.isEmpty) {
      return null;
    }
    return repository.downloadResultToTempFile(sess.resultImageUrl!, sess.uuid);
  }

  String? _extractErrorMessage(dynamic err) {
    if (err == null) return null;
    if (err is ErrorResponse) {
      final firstMsg = err.errors?.isNotEmpty == true ? err.errors!.first.message?.trim() : null;
      if (firstMsg != null && firstMsg.isNotEmpty) return firstMsg;
      return null;
    }
    if (err is Map<String, dynamic>) {
      final msg = err['message']?.toString().trim();
      if (msg != null && msg.isNotEmpty) return msg;
    }
    final text = err.toString().trim();
    if (text.isEmpty || text.startsWith("Instance of '")) return null;
    return text;
  }

  @override
  void dispose() {
    cancelActiveWork();
    super.dispose();
  }
}
