import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:kk_thotix_norvex_lunaro/data/datasource/remote/dio/dio_client.dart';
import 'package:kk_thotix_norvex_lunaro/data/datasource/remote/exception/api_error_handler.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/api_response.dart';
import 'package:kk_thotix_norvex_lunaro/features/search_product/domain/repositories/search_product_repository_interface.dart';
import 'package:kk_thotix_norvex_lunaro/utill/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchProductRepository implements SearchProductRepositoryInterface{
  final DioClient? dioClient;
  final SharedPreferences? sharedPreferences;
  SearchProductRepository({required this.dioClient, required this.sharedPreferences});

  @override
  Future<ApiResponseModel> getSearchProductList(String query, String? categoryIds, String? brandIds, String? authorIds, String? publishingIds, String? sort, String? priceMin, String? priceMax, int offset, String? productType, {String? code}) async {

    try {
      log("===limit==>" );
      final response = await dioClient!.post(AppConstants.searchUri,
          data: {'search' : base64.encode(utf8.encode(query)),
            'code': code,  // Add barcode code parameter
            'category': categoryIds??'[]',
            'brand' : brandIds??'[]',
            'product_authors' : authorIds ?? '[]',
            'publishing_houses' : publishingIds ?? '[]',
            'sort_by': sort,
            'price_min' : priceMin,
            'price_max' : priceMax,
            'limit' : '20',
            'offset' : offset,
            'guest_id' : '1',
            'product_type' : productType ?? 'all',
      });
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }


  @override
  Future<ApiResponseModel> getSearchProductName(String name, {CancelToken? cancelToken}) async {
    try {
      // Same Elasticsearch backed endpoint as the results list: unlike the
      // suggestion endpoint it returns the image, price and total match count.
      final response = await dioClient!.post(AppConstants.searchUri,
          data: {
            'search': base64.encode(utf8.encode(name.trim())),
            'category': '[]',
            'brand': '[]',
            'product_authors': '[]',
            'publishing_houses': '[]',
            'limit': '6',
            'offset': 1,
            'guest_id': '1',
            'product_type': 'all',
          },
          cancelToken: cancelToken);
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }


  @override
  Future<void> saveSearchProductName(String searchAddress) async {
    try {
      List<String> searchKeywordList = sharedPreferences!.getStringList(AppConstants.searchProductName)??[];
      if (!searchKeywordList.contains(searchAddress)) {
        searchKeywordList.add(searchAddress);
      }
      await sharedPreferences!.setStringList(AppConstants.searchProductName, searchKeywordList);
    } catch (e) {
      rethrow;
    }
  }

  @override
  List<String> getSavedSearchProductName() {
    return sharedPreferences!.getStringList(AppConstants.searchProductName) ?? [];
  }

  @override
  Future<bool> clearSavedSearchProductName() async {
    return sharedPreferences!.setStringList(AppConstants.searchProductName, []);
  }

  @override
  Future add(value) {
    // TODO: implement add
    throw UnimplementedError();
  }

  @override
  Future delete(int id) {
    // TODO: implement delete
    throw UnimplementedError();
  }

  @override
  Future get(String id) {
    // TODO: implement get
    throw UnimplementedError();
  }

  @override
  Future getList({int? offset = 1}) {
    // TODO: implement getList
    throw UnimplementedError();
  }

  @override
  Future update(Map<String, dynamic> body, int id) {
    // TODO: implement update
    throw UnimplementedError();
  }


  @override
  Future<ApiResponseModel> getAuthorList(int? sellerId) async {
    try {
      final response = await dioClient!.get('${AppConstants.getDigitalAuthorList}&seller_id=$sellerId');
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponseModel> getPublishingHouse(int? sellerId) async {
    try {
      final response = await dioClient!.get('${AppConstants.getDigitalPublishingHouse}&seller_id=$sellerId');
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }
}
