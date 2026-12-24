import 'package:kk_thotix_norvex_lunaro/data/datasource/remote/dio/dio_client.dart';
import 'package:kk_thotix_norvex_lunaro/data/datasource/remote/exception/api_error_handler.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/api_response.dart';
import 'package:kk_thotix_norvex_lunaro/utill/app_constants.dart';

class SizeFinderRepository {
  final DioClient dioClient;
  SizeFinderRepository({required this.dioClient});

  Future<ApiResponseModel> getProductSizeGuide(int productId, {Map<String, dynamic>? queryParams}) async {
    try {
      final response = await dioClient.get(
        '${AppConstants.sizingProductUri}$productId',
        queryParameters: queryParams,
      );
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponseModel> recommendForProduct(int productId, Map<String, dynamic> payload) async {
    try {
      final response = await dioClient.post(
        '${AppConstants.sizingRecommendUri}$productId',
        data: payload,
      );
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponseModel> filterProductsByMyFit(Map<String, dynamic> queryParams) async {
    try {
      final response = await dioClient.get(
        AppConstants.sizingFilterProductsUri,
        queryParameters: queryParams,
      );
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponseModel> getBodyProfiles() async {
    try {
      final response = await dioClient.get(AppConstants.customerBodyProfilesUri);
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponseModel> saveBodyProfile(Map<String, dynamic> payload) async {
    try {
      final response = await dioClient.post(
        AppConstants.customerBodyProfilesUri,
        data: payload,
      );
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponseModel> updateBodyProfile(int id, Map<String, dynamic> payload) async {
    try {
      final response = await dioClient.put(
        '${AppConstants.customerBodyProfilesUri}/$id',
        data: payload,
      );
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponseModel> submitFitFeedback(int productId, int fitRating) async {
    try {
      final response = await dioClient.post(
        AppConstants.sizingFeedbackUri,
        data: {
          'product_id': productId,
          'fit_rating': fitRating,
        },
      );
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }
}
