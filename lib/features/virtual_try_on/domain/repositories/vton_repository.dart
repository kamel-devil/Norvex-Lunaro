import 'dart:io';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kk_thotix_norvex_lunaro/data/datasource/remote/dio/dio_client.dart';
import 'package:kk_thotix_norvex_lunaro/data/datasource/remote/exception/api_error_handler.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/api_response.dart';
import 'package:kk_thotix_norvex_lunaro/utill/app_constants.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VtonRepository {
  static const String _guestSecretPrefKey = 'vton_guest_secret_v1';
  static const String guestTokenHeader = 'X-Vton-Guest-Token';

  final DioClient dioClient;
  final SharedPreferences sharedPreferences;
  final Set<String> _tempFilePaths = <String>{};

  VtonRepository({
    required this.dioClient,
    required this.sharedPreferences,
  });

  /// Generates & persists a cryptographically random 32-byte (64-hex-char) guest secret per device.
  /// Never reuses sequential backend `guest_id` integers (prevents cross-guest IDOR photo access).
  String getOrCreateGuestSecret() {
    final existing = sharedPreferences.getString(_guestSecretPrefKey);
    if (existing != null && existing.length >= 32) {
      return existing;
    }
    final rng = Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    final secret = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    sharedPreferences.setString(_guestSecretPrefKey, secret);
    return secret;
  }

  Options? _guestOptions({
    required bool isGuest,
    String? contentType,
    Duration? sendTimeout,
    Duration? receiveTimeout,
  }) {
    final headers = isGuest ? <String, dynamic>{guestTokenHeader: getOrCreateGuestSecret()} : null;
    if (headers == null && contentType == null && sendTimeout == null && receiveTimeout == null) {
      return null;
    }
    return Options(
      headers: headers,
      contentType: contentType,
      sendTimeout: sendTimeout,
      receiveTimeout: receiveTimeout,
    );
  }

  Future<ApiResponseModel> getStatus({bool isGuest = false}) async {
    try {
      final response = await dioClient.get(
        AppConstants.vtonStatusUri,
        options: _guestOptions(isGuest: isGuest),
      );
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponseModel> createSession({
    required int productId,
    XFile? photo,
    int? savedPhotoId,
    String? colorHex,
    String? sizeLabel,
    String fitPreference = 'regular',
    bool savePhoto = false,
    bool isGuest = false,
    CancelToken? cancelToken,
  }) async {
    try {
      final map = <String, dynamic>{
        'product_id': productId,
        'fit_preference': fitPreference,
        'save_photo': savePhoto ? 1 : 0,
      };
      if (colorHex != null && colorHex.isNotEmpty) {
        map['color_hex'] = colorHex;
      }
      if (sizeLabel != null && sizeLabel.isNotEmpty) {
        map['size_label'] = sizeLabel;
      }
      if (savedPhotoId != null) {
        map['saved_photo_id'] = savedPhotoId;
      }
      if (photo != null) {
        final bytes = await photo.readAsBytes();
        map['photo'] = MultipartFile.fromBytes(
          bytes,
          filename: photo.name.isNotEmpty ? photo.name : 'tryon.jpg',
        );
      }

      final formData = FormData.fromMap(map);
      final response = await dioClient.post(
        AppConstants.vtonSessionsUri,
        data: formData,
        cancelToken: cancelToken,
        options: _guestOptions(
          isGuest: isGuest,
          contentType: Headers.multipartFormDataContentType,
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 120),
        ),
      );
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponseModel> getSession(
    String uuid, {
    bool isGuest = false,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await dioClient.get(
        '${AppConstants.vtonSessionsUri}/$uuid',
        cancelToken: cancelToken,
        options: _guestOptions(isGuest: isGuest),
      );
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponseModel> deleteSession(String uuid, {bool isGuest = false}) async {
    try {
      final response = await dioClient.delete(
        '${AppConstants.vtonSessionsUri}/$uuid',
        options: _guestOptions(isGuest: isGuest),
      );
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponseModel> deleteSavedPhoto() async {
    try {
      final response = await dioClient.delete(AppConstants.vtonSavedPhotoUri);
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<File?> downloadResultToTempFile(String imageUrl, String uuid) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final safeUuid = uuid.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
      final outPath = '${tempDir.path}/ntl_tryon_$safeUuid.jpg';
      final response = await Dio().get<List<int>>(
        imageUrl,
        options: Options(
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );
      if (response.data != null && response.data!.isNotEmpty) {
        final file = File(outPath);
        await file.writeAsBytes(response.data!, flush: true);
        _tempFilePaths.add(outPath);
        return file;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Securely removes any local temporary try-on share files created during this session.
  Future<void> cleanupTempFiles() async {
    final paths = List<String>.from(_tempFilePaths);
    _tempFilePaths.clear();
    for (final path in paths) {
      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }
  }
}
