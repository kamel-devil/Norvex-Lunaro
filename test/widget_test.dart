import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kk_thotix_norvex_lunaro/data/datasource/remote/dio/dio_client.dart';
import 'package:kk_thotix_norvex_lunaro/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:kk_thotix_norvex_lunaro/data/datasource/remote/exception/api_error_handler.dart';
import 'package:kk_thotix_norvex_lunaro/localization/controllers/localization_controller.dart';
import 'package:kk_thotix_norvex_lunaro/utill/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Norvex Lunaro Backend ↔ Mobile Contract Tests', () {
    test('AppConstants targets nfl.thotix.net and supports only Arabic (SA) and English (US)', () {
      expect(AppConstants.baseUrl, 'https://nfl.thotix.net');
      expect(AppConstants.languages.length, 2);
      expect(AppConstants.languages[0].languageCode, 'ar');
      expect(AppConstants.languages[0].countryCode, 'SA');
      expect(AppConstants.languages[1].languageCode, 'en');
      expect(AppConstants.languages[1].countryCode, 'US');
    });

    test('DioClient omits Authorization header when guest (no Bearer null)', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final client = DioClient(
        AppConstants.baseUrl,
        Dio(),
        loggingInterceptor: LoggingInterceptor(),
        sharedPreferences: prefs,
      );

      expect(client.dio!.options.headers.containsKey('Authorization'), isFalse);
      expect(client.dio!.options.headers[AppConstants.langKey], 'sa');

      client.updateHeader('null', 'US');
      expect(client.dio!.options.headers.containsKey('Authorization'), isFalse);
      expect(client.dio!.options.headers[AppConstants.langKey], 'en');

      client.updateHeader('valid-token-123', 'SA');
      expect(client.dio!.options.headers['Authorization'], 'Bearer valid-token-123');
      expect(client.dio!.options.headers[AppConstants.langKey], 'sa');

      client.updateHeader('', null);
      expect(client.dio!.options.headers.containsKey('Authorization'), isFalse);
    });

    test('LocalizationController returns API-compatible lowercase language codes and falls back safely', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        AppConstants.languageCode: 'fr',
        AppConstants.countryCode: 'FR',
      });
      final prefs = await SharedPreferences.getInstance();
      final client = DioClient(
        AppConstants.baseUrl,
        Dio(),
        loggingInterceptor: LoggingInterceptor(),
        sharedPreferences: prefs,
      );
      final loc = LocalizationController(sharedPreferences: prefs, dioClient: client);

      // Unsupported legacy saved locale ('fr') must fall back to default Arabic ('ar', 'SA')
      expect(loc.locale, const Locale('ar', 'SA'));
      expect(loc.isLtr, isFalse);

      await prefs.setString(AppConstants.countryCode, 'US');
      expect(loc.getCurrentLanguage(), 'en');

      await prefs.setString(AppConstants.countryCode, 'SA');
      expect(loc.getCurrentLanguage(), 'sa');
    });

    test('ApiErrorHandler parses structured 401, 403, and 500 backend error envelopes cleanly', () {
      final req = RequestOptions(path: '/api/v1/cart');

      final err401 = DioException(
        requestOptions: req,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: req,
          statusCode: 401,
          data: <String, dynamic>{
            'errors': [
              {'code': 'auth-001', 'message': 'Unauthorized'}
            ],
          },
        ),
      );
      expect(ApiErrorHandler.getMessage(err401), 'Unauthorized');

      final err403 = DioException(
        requestOptions: req,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: req,
          statusCode: 403,
          data: <String, dynamic>{
            'errors': [
              {'code': 'auth-001', 'message': 'Invalid_or_expired_verification_session'}
            ],
          },
        ),
      );
      expect(ApiErrorHandler.getMessage(err403), 'Invalid_or_expired_verification_session');

      final err500 = DioException(
        requestOptions: req,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: req, statusCode: 500, data: 'error'),
      );
      expect(ApiErrorHandler.getMessage(err500), 'Internal server error');
    });
  });
}
