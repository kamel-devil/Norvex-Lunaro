import 'package:dio/dio.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/error_response.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/controllers/auth_controller.dart';
import 'package:kk_thotix_norvex_lunaro/main.dart';
import 'package:provider/provider.dart';

class ApiErrorHandler {
  static dynamic getMessage(dynamic error) {
    dynamic errorDescription = "";
    if (error is Exception) {
      try {
        if (error is DioException) {
          switch (error.type) {
            case DioExceptionType.cancel:
              errorDescription = "Request to API server was cancelled";
              break;
            case DioExceptionType.connectionTimeout:
              errorDescription = "Connection timeout with API server";
              break;
            case DioExceptionType.sendTimeout:
              errorDescription = "Send timeout";
              break;
            case DioExceptionType.receiveTimeout:
              errorDescription =
                  "Receive timeout in connection with API server";
              break;
            case DioExceptionType.badResponse:
              final dynamic respData = error.response?.data;
              final Map<String, dynamic>? respMap =
                  respData is Map<String, dynamic> ? respData : null;
              switch (error.response?.statusCode) {
                case 403:
                  if (respMap != null && respMap['errors'] != null) {
                    ErrorResponse errorResponse =
                        ErrorResponse.fromJson(respMap);
                    errorDescription = errorResponse.errors?.isNotEmpty == true
                        ? errorResponse.errors![0].message
                        : 'Forbidden';
                  } else {
                    errorDescription = respMap?['message'] ?? 'Forbidden';
                  }
                  break;
                case 401:
                  if (respMap != null && respMap['errors'] != null) {
                    ErrorResponse errorResponse =
                        ErrorResponse.fromJson(respMap);
                    errorDescription = errorResponse.errors?.isNotEmpty == true
                        ? errorResponse.errors![0].message
                        : 'Unauthorized';
                  } else {
                    errorDescription = respMap?['message'] ?? 'Unauthorized';
                  }
                  if (Get.context != null) {
                    Provider.of<AuthController>(Get.context!, listen: false)
                        .clearSharedData();
                  }
                  break;
                case 404:
                  errorDescription = respMap?['message'] ?? 'Not found';
                  break;
                case 400:
                  if (respMap != null && respMap['errors'] != null) {
                    ErrorResponse errorResponse =
                        ErrorResponse.fromJson(respMap);
                    errorDescription = errorResponse.errors?.isNotEmpty == true
                        ? errorResponse.errors![0].message
                        : '';
                  } else {
                    errorDescription = respMap?['message'] ?? '';
                  }
                  break;
                case 500:
                  errorDescription = 'Internal server error';
                  break;
                case 503:
                  errorDescription = respMap?['message'] ?? 'Service unavailable';
                  break;
                case 429:
                  errorDescription = error.response?.statusMessage ?? 'Too many requests';
                  break;
                default:
                  if (respMap != null && respMap['errors'] != null) {
                    ErrorResponse errorResponse =
                        ErrorResponse.fromJson(respMap);
                    if (errorResponse.errors != null &&
                        errorResponse.errors!.isNotEmpty) {
                      errorDescription = errorResponse;
                    } else {
                      errorDescription =
                          "Failed to load data - status code: ${error.response?.statusCode}";
                    }
                  } else {
                    errorDescription =
                        respMap?['message'] ??
                        "Failed to load data - status code: ${error.response?.statusCode}";
                  }
              }
              break;
            case DioExceptionType.badCertificate:
              errorDescription = "SSL certificate verification failed";
              break;
            case DioExceptionType.connectionError:
              errorDescription = "Connection to API server failed due to internet connection";
              break;
            case DioExceptionType.unknown:
              errorDescription = "Connection to API server failed due to internet connection";
              break;
            // pubspec.lock is not committed, so dio versions differ between
            // machines: newer ones add types (e.g. transformTimeout) that older
            // ones do not have. A default compiles with both.
            // ignore: unreachable_switch_default
            default:
              errorDescription = "Response processing timeout";
              break;
          }
        } else {
          errorDescription = "Unexpected error occured";
        }
      } on FormatException catch (e) {
        errorDescription = e.toString();
      }
    } else {
      errorDescription = "is not a subtype of exception";
    }
    return errorDescription;
  }
}
