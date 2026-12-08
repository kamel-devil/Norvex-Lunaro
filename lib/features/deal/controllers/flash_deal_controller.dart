import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/data/local/cache_response.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/api_response.dart';
import 'package:kk_thotix_norvex_lunaro/features/deal/domain/models/flash_deal_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/deal/domain/services/flash_deal_service_interface.dart';
import 'package:kk_thotix_norvex_lunaro/features/product/domain/models/product_model.dart';
import 'package:kk_thotix_norvex_lunaro/helper/api_checker.dart';
import 'package:kk_thotix_norvex_lunaro/main.dart';
import 'package:kk_thotix_norvex_lunaro/helper/data_sync_helper.dart';
import 'package:kk_thotix_norvex_lunaro/utill/app_constants.dart';
import 'package:intl/intl.dart';

class FlashDealController extends ChangeNotifier {
  final FlashDealServiceInterface flashDealServiceInterface;
  FlashDealController({required this.flashDealServiceInterface});

  FlashDealModel? _flashDeal;
  final List<Product> _flashDealList = [];
  Duration? _duration;
  Timer? _timer;
  final ValueNotifier<Duration?> durationNotifier = ValueNotifier<Duration?>(null);

  FlashDealModel? get flashDeal => _flashDeal;
  List<Product> get flashDealList => _flashDealList;
  Duration? get duration => _duration;
  int? _currentIndex;
  int? get currentIndex => _currentIndex;

  void _startCountdown(String? endDateStr) {
    if (endDateStr == null || endDateStr.isEmpty) return;
    try {
      DateTime endTime = DateFormat("yyyy-MM-dd").parse(endDateStr).add(const Duration(days: 2));
      _duration = endTime.difference(DateTime.now());
      if (_duration!.isNegative) _duration = Duration.zero;
      durationNotifier.value = _duration;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_duration == null || _duration!.inSeconds <= 0) {
          timer.cancel();
          return;
        }
        _duration = _duration! - const Duration(seconds: 1);
        // Only notify countdown widgets via ValueNotifier — never rebuild the full CarouselSlider every second!
        durationNotifier.value = _duration;
      });
    } catch (_) {}
  }

  Future<void> getFlashDealList(bool reload, bool notify) async {
    var localData = await database.getCacheResponseById(AppConstants.flashDealUri);
    CacheResponseData? localData2;

    if (localData != null) {
      try {
        var normalizedData = normalizeJson(localData.response);
        if (normalizedData is Map<String, dynamic>) {
          _flashDeal = FlashDealModel.fromJson(normalizedData);

          if (_flashDeal!.id != null) {
            _startCountdown(_flashDeal!.endDate);

            localData2 = await database.getCacheResponseById(AppConstants.flashDealProductUri);

            if (localData2 != null) {
              _flashDealList.clear();
              var products = normalizeJson(localData2.response);

              if (products is List) {
                for (final flashDeal in products) {
                  if (flashDeal is Map<String, dynamic>) {
                    _flashDealList.add(Product.fromJson(flashDeal));
                  }
                }
                _currentIndex = 0;
              }
            }
          }
        }
      } catch (e) {
        _flashDealList.clear();
      }
      notifyListeners();
    }

    if (_flashDealList.isEmpty || reload) {
      ApiResponseModel apiResponse = await flashDealServiceInterface.getFlashDeal();
      if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
        final dynamic rawDeal = apiResponse.response!.data;
        if (rawDeal is! Map<String, dynamic>) {
          _flashDeal = null;
          _flashDealList.clear();
          notifyListeners();
          return;
        }
        _flashDeal = FlashDealModel.fromJson(rawDeal);

        try {
          await database.upsertCacheResponse(
            CacheResponseCompanion(
              endPoint: const Value(AppConstants.flashDealUri),
              header: const Value('{}'),
              response: Value(jsonEncode(rawDeal)),
            ),
          );
        } catch (_) {}

        if (_flashDeal!.id != null) {
          _startCountdown(_flashDeal!.endDate);

          ApiResponseModel megaDealResponse = await flashDealServiceInterface.get(_flashDeal!.id.toString());

          if (megaDealResponse.response != null && megaDealResponse.response!.statusCode == 200) {
            _flashDealList.clear();
            var responseData = megaDealResponse.response!.data;
            if (responseData is List) {
              for (final flashDeal in responseData) {
                if (flashDeal is Map<String, dynamic>) {
                  _flashDealList.add(Product.fromJson(flashDeal));
                }
              }
              _currentIndex = 0;
            }

            try {
              await database.upsertCacheResponse(
                CacheResponseCompanion(
                  endPoint: const Value(AppConstants.flashDealProductUri),
                  header: const Value('{}'),
                  response: Value(jsonEncode(responseData)),
                ),
              );
            } catch (_) {}
            notifyListeners();
          } else {
            ApiChecker.checkApi(megaDealResponse);
          }
        } else {
          notifyListeners();
        }
      } else {
        ApiChecker.checkApi(apiResponse);
      }
    }
  }

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    durationNotifier.dispose();
    super.dispose();
  }
}
