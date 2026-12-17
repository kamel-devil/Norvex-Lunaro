import 'package:kk_thotix_norvex_lunaro/data/model/api_response.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/error_response.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/main.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/controllers/auth_controller.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:provider/provider.dart';

class ApiChecker {
  static void checkApi(ApiResponseModel apiResponse, {bool firebaseResponse = false}) {
    final context = Get.context;
    if (context == null) return;

    dynamic errorResponse;
    if (apiResponse.error is String) {
      errorResponse = apiResponse.error;
    } else if (apiResponse.error is ErrorResponse) {
      errorResponse = apiResponse.error;
    } else if (apiResponse.error is Map<String, dynamic>) {
      errorResponse = ErrorResponse.fromJson(apiResponse.error);
    } else {
      errorResponse = apiResponse.error?.toString() ?? '';
    }

    if (apiResponse.response?.statusCode == 401 ||
        apiResponse.error == "Failed to load data - status code: 401") {
      final authController = Provider.of<AuthController>(context, listen: false);
      if (authController.isLoggedIn()) {
        authController.clearSharedData();
      }
    } else if (apiResponse.response?.statusCode == 500) {
      showCustomSnackBar(getTranslated('internal_server_error', context), context);
    } else if (apiResponse.response?.statusCode == 503) {
      final dynamic data = apiResponse.response?.data;
      final String msg = data is Map ? (data['message']?.toString() ?? '') : '';
      showCustomSnackBar(msg, context);
    } else {
      String? errorMessage;
      if (errorResponse is String) {
        errorMessage = firebaseResponse ? errorResponse.replaceAll('_', ' ') : errorResponse;
      } else if (errorResponse is ErrorResponse && errorResponse.errors?.isNotEmpty == true) {
        errorMessage = errorResponse.errors![0].message;
      } else {
        errorMessage = apiResponse.error?.toString();
      }
      if (errorMessage != null && errorMessage.trim().isNotEmpty) {
        showCustomSnackBar(errorMessage, context);
      }
    }
  }


  static ErrorResponse getError(ApiResponseModel apiResponse){
    ErrorResponse error;

    try{
      if (apiResponse.response?.data is Map<String, dynamic>) {
        error = ErrorResponse.fromJson(apiResponse.response!.data);
      } else {
        throw const FormatException('Not a map');
      }
    }catch(e){
      if (apiResponse.error is ErrorResponse) {
        error = apiResponse.error as ErrorResponse;
      } else if (apiResponse.error is Map<String, dynamic>) {
        error = ErrorResponse.fromJson(apiResponse.error);
      } else {
        error = ErrorResponse(errors: [Errors(code: '', message: apiResponse.error?.toString() ?? '')]);
      }
    }
    return error;
  }
}