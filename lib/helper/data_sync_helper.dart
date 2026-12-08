import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:kk_thotix_norvex_lunaro/common/enums/data_source_enum.dart';
import 'package:kk_thotix_norvex_lunaro/data/local/cache_response.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/api_response.dart';
import 'package:kk_thotix_norvex_lunaro/helper/api_checker.dart';

class DataSyncHelper {
  /// Generic method to fetch data from local and remote sources
  static Future<void> fetchAndSyncData({
    required Future<ApiResponseModel<CacheResponseData>> Function() fetchFromLocal,
    required Future<ApiResponseModel<Response>> Function() fetchFromClient,
    required Function(dynamic, DataSourceEnum source) onResponse,
  }) async {
    // Fire local read and remote fetch concurrently so network isn't delayed by SQLite.
    final Future<ApiResponseModel<Response>> clientFuture = fetchFromClient();
    final localResponse = await fetchFromLocal();

    String? localRaw;
    if (localResponse.isSuccess) {
      localRaw = localResponse.response!.response;
      final decoded = normalizeJson(localRaw);
      final decoded2 = normalizeJson(decoded);
      if (!(decoded2 is List && decoded2.length == 2 && decoded2[0] == 'Unauthorized')) {
        onResponse(decoded2, DataSourceEnum.local);
      } else {
        localRaw = null;
      }
    }

    final clientResponse = await clientFuture;
    if (clientResponse.isSuccess) {
      final dynamic rawData = clientResponse.response?.data;
      final decoded = normalizeJson(rawData);
      final decoded2 = normalizeJson(decoded);
      if (decoded2 is List && decoded2.length == 2 && decoded2[0] == 'Unauthorized') {
        return;
      }
      // Avoid a duplicate full UI rebuild if remote response is identical to cached response.
      if (localRaw != null) {
        try {
          final String clientRaw = rawData is String ? rawData : jsonEncode(rawData);
          if (clientRaw == localRaw) return;
        } catch (_) {}
      }
      onResponse(decoded2, DataSourceEnum.client);
    } else if (localRaw == null) {
      ApiChecker.checkApi(clientResponse);
    }
  }

}
dynamic normalizeJson(dynamic data) {
  if (data is String) {
    try {
      return jsonDecode(data);
    } catch (_) {
      return data; // keep as-is if it's not JSON
    }
  }
  return data;
}