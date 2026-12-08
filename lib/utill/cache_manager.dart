import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:kk_thotix_norvex_lunaro/data/local/cache_response.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/api_response.dart';
import 'package:kk_thotix_norvex_lunaro/main.dart';

class CacheManager {

  static Future<CacheResponseData?> getLocalData(String endpoint) async {
    return await database.getCacheResponseById(endpoint);
  }

  static Future<void> storeBrandListInCache(bool hasLocalData, String endpoint, ApiResponseModel apiResponse) async {
    final cacheData = CacheResponseCompanion(
      endPoint: Value(endpoint),
      header: const Value('{}'),
      response: Value(jsonEncode(apiResponse.response!.data)),
    );

    // if(hasLocalData) {
    //   print("=update lcoal data=");
    //   await database.updateCacheResponse(endpoint, cacheData);
    // } else {
      await database.insertCacheResponse(cacheData);
   // }
  }




}
