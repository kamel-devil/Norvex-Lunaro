import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/data/datasource/remote/dio/dio_client.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/controllers/auth_controller.dart';
import 'package:kk_thotix_norvex_lunaro/main.dart';
import 'package:kk_thotix_norvex_lunaro/utill/app_constants.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationController extends ChangeNotifier {
  final SharedPreferences? sharedPreferences;
  final DioClient? dioClient;

  LocalizationController(
      {required this.sharedPreferences, required this.dioClient}) {
    _loadCurrentLanguage();
  }

  Locale _locale = Locale(AppConstants.languages[0].languageCode!,
      AppConstants.languages[0].countryCode);
  bool _isLtr = true;
  int? _languageIndex;

  Locale get locale => _locale;
  bool get isLtr => _isLtr;
  int? get languageIndex => _languageIndex;

  void setLanguage(Locale locale) {
    _locale = locale;
    _isLtr = _locale.languageCode != 'ar';
    dioClient!.updateHeader(null, locale.countryCode);
    Provider.of<AuthController>(Get.context!, listen: false).setCurrentLanguage(
        locale.countryCode == 'US' ? 'en' : _locale.countryCode!.toLowerCase());
    for (int index = 0; index < AppConstants.languages.length; index++) {
      if (AppConstants.languages[index].languageCode == locale.languageCode) {
        _languageIndex = index;
        break;
      }
    }
    _saveLanguage(_locale);
    notifyListeners();
  }

  Future<void> _loadCurrentLanguage() async {
    final String savedLang = sharedPreferences!.getString(AppConstants.languageCode) ??
        AppConstants.languages[0].languageCode!;
    final String savedCountry = sharedPreferences!.getString(AppConstants.countryCode) ??
        AppConstants.languages[0].countryCode!;
    final int matchedIndex = AppConstants.languages.indexWhere((l) => l.languageCode == savedLang);
    if (matchedIndex >= 0) {
      _locale = Locale(savedLang, savedCountry);
      _languageIndex = matchedIndex;
    } else {
      _locale = Locale(AppConstants.languages[0].languageCode!, AppConstants.languages[0].countryCode);
      _languageIndex = 0;
    }
    _isLtr = _locale.languageCode != 'ar';
    notifyListeners();
  }

  Future<void> _saveLanguage(Locale locale) async {
    sharedPreferences!
        .setString(AppConstants.languageCode, locale.languageCode);
    sharedPreferences!.setString(AppConstants.countryCode, locale.countryCode!);
    sharedPreferences!.setBool(AppConstants.langKey, true);
  }

  bool isLanguageSelected() {
    return sharedPreferences!.getBool(AppConstants.langKey) ?? false;
  }

  String? getCurrentLanguage() {
    final String code = sharedPreferences!.getString(AppConstants.countryCode) ??
        AppConstants.languages[0].countryCode ??
        'SA';
    return code == 'US' ? 'en' : code.toLowerCase();
  }
}
