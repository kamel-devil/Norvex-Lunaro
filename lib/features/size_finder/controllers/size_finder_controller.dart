import 'package:flutter/foundation.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/api_response.dart';
import 'package:kk_thotix_norvex_lunaro/features/size_finder/domain/models/size_finder_models.dart';
import 'package:kk_thotix_norvex_lunaro/features/size_finder/domain/repositories/size_finder_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SizeFinderController extends ChangeNotifier {
  static const String _localProfileKey = 'smart_garment_body_profile_v1';

  final SizeFinderRepository repository;
  final SharedPreferences sharedPreferences;

  SizeFinderController({
    required this.repository,
    required this.sharedPreferences,
  }) {
    _savedProfile = BodyProfileModel.fromStorageJson(sharedPreferences.getString(_localProfileKey));
  }

  BodyProfileModel? _savedProfile;
  BodyProfileModel? get savedProfile => _savedProfile;

  bool _useInches = false;
  bool get useInches => _useInches;

  bool _isGuideLoading = false;
  bool get isGuideLoading => _isGuideLoading;

  bool _isRecommending = false;
  bool get isRecommending => _isRecommending;

  bool _isFiltering = false;
  bool get isFiltering => _isFiltering;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  ProductSizeGuideModel? _currentGuide;
  ProductSizeGuideModel? get currentGuide => _currentGuide;

  SizeRecommendationModel? _currentRecommendation;
  SizeRecommendationModel? get currentRecommendation => _currentRecommendation;

  List<MyFitMatchedProduct> _myFitProducts = [];
  List<MyFitMatchedProduct> get myFitProducts => _myFitProducts;

  int _myFitTotal = 0;
  int get myFitTotal => _myFitTotal;

  String _selectedGarmentType = '';
  String get selectedGarmentType => _selectedGarmentType;

  void setUseInches(bool value) {
    if (_useInches == value) return;
    _useInches = value;
    notifyListeners();
  }

  void setSelectedGarmentType(String garmentType) {
    _selectedGarmentType = garmentType;
    notifyListeners();
  }

  Future<void> syncProfileFromServerIfLoggedIn(bool isLoggedIn) async {
    if (!isLoggedIn) return;
    final ApiResponseModel resp = await repository.getBodyProfiles();
    if (resp.response != null && resp.response!.statusCode == 200) {
      final data = resp.response!.data;
      if (data is Map<String, dynamic> && data['profiles'] is List) {
        final list = data['profiles'] as List;
        if (list.isNotEmpty && list.first is Map<String, dynamic>) {
          _savedProfile = BodyProfileModel.fromJson(list.first as Map<String, dynamic>);
          await sharedPreferences.setString(_localProfileKey, _savedProfile!.toStorageJson());
          notifyListeners();
        }
      }
    }
  }

  Future<void> saveProfileLocally(BodyProfileModel profile, {bool syncServer = false}) async {
    _savedProfile = profile;
    await sharedPreferences.setString(_localProfileKey, profile.toStorageJson());
    notifyListeners();
    if (syncServer) {
      await repository.saveBodyProfile(profile.toApiMap(saveProfile: true));
    }
  }

  Future<void> fetchProductSizeGuide(int productId) async {
    _isGuideLoading = true;
    _errorMessage = null;
    _currentRecommendation = null;
    notifyListeners();

    final query = _savedProfile?.hasMeasurements == true
        ? _savedProfile!.toQueryParams()
        : null;

    final ApiResponseModel resp = await repository.getProductSizeGuide(productId, queryParams: query);
    _isGuideLoading = false;

    if (resp.response != null && resp.response!.statusCode == 200 && resp.response!.data is Map<String, dynamic>) {
      _currentGuide = ProductSizeGuideModel.fromJson(resp.response!.data as Map<String, dynamic>);
      if (_currentGuide?.recommendation != null) {
        _currentRecommendation = _currentGuide!.recommendation;
      }
    } else {
      _currentGuide = null;
      _errorMessage = 'تعذر تحميل جدول المقاسات حالياً.';
    }
    notifyListeners();
  }

  Future<SizeRecommendationModel?> calculateRecommendation({
    required int productId,
    required BodyProfileModel profile,
    required bool saveProfile,
    required bool isLoggedIn,
  }) async {
    _isRecommending = true;
    _errorMessage = null;
    notifyListeners();

    if (saveProfile) {
      _savedProfile = profile;
      await sharedPreferences.setString(_localProfileKey, profile.toStorageJson());
    }

    final ApiResponseModel resp = await repository.recommendForProduct(
      productId,
      profile.toApiMap(saveProfile: saveProfile && isLoggedIn),
    );
    _isRecommending = false;

    if (resp.response != null && resp.response!.statusCode == 200 && resp.response!.data is Map<String, dynamic>) {
      _currentRecommendation = SizeRecommendationModel.fromJson(resp.response!.data as Map<String, dynamic>);
      notifyListeners();
      return _currentRecommendation;
    }

    _errorMessage = 'يرجى التأكد من إدخال أبعادك بشكل صحيح.';
    notifyListeners();
    return null;
  }

  Future<void> loadMyFitProducts({
    required BodyProfileModel profile,
    String? garmentType,
    String? search,
    bool isLoggedIn = false,
  }) async {
    _isFiltering = true;
    _errorMessage = null;
    _selectedGarmentType = garmentType ?? _selectedGarmentType;
    notifyListeners();

    await saveProfileLocally(profile, syncServer: isLoggedIn);

    final ApiResponseModel resp = await repository.filterProductsByMyFit(
      profile.toQueryParams(
        garmentType: _selectedGarmentType.isNotEmpty ? _selectedGarmentType : null,
        search: search,
      ),
    );
    _isFiltering = false;

    if (resp.response != null && resp.response!.statusCode == 200 && resp.response!.data is Map<String, dynamic>) {
      final data = resp.response!.data as Map<String, dynamic>;
      _myFitTotal = int.tryParse(data['total_size']?.toString() ?? '0') ?? 0;
      final list = data['products'];
      final parsed = <MyFitMatchedProduct>[];
      if (list is List) {
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            try {
              parsed.add(MyFitMatchedProduct.fromJson(item));
            } catch (e) {
              debugPrint('MyFit product parse error: $e');
            }
          }
        }
      }
      _myFitProducts = parsed;
    } else {
      _myFitProducts = [];
      _myFitTotal = 0;
      _errorMessage = 'تعذر تحميل الملابس المتوافقة مع مقاسك حالياً.';
    }
    notifyListeners();
  }

  Future<bool> submitFitVote(int productId, int fitRating) async {
    final ApiResponseModel resp = await repository.submitFitFeedback(productId, fitRating);
    if (resp.response != null && resp.response!.statusCode == 200 && resp.response!.data is Map<String, dynamic>) {
      final data = resp.response!.data as Map<String, dynamic>;
      if (data['community_fit'] is Map<String, dynamic> && _currentGuide != null) {
        final cf = CommunityFitModel.fromJson(data['community_fit'] as Map<String, dynamic>);
        _currentGuide = ProductSizeGuideModel(
          hasSizeGuide: _currentGuide!.hasSizeGuide,
          productId: _currentGuide!.productId,
          garmentType: _currentGuide!.garmentType,
          garmentTypeLabel: _currentGuide!.garmentTypeLabel,
          gender: _currentGuide!.gender,
          sizeSystem: _currentGuide!.sizeSystem,
          fitCut: _currentGuide!.fitCut,
          fitCutLabel: _currentGuide!.fitCutLabel,
          stretchLevel: _currentGuide!.stretchLevel,
          stretchLabel: _currentGuide!.stretchLabel,
          measurementBasis: _currentGuide!.measurementBasis,
          fitNotes: _currentGuide!.fitNotes,
          measurements: _currentGuide!.measurements,
          communityFit: cf,
          recommendation: _currentGuide!.recommendation,
        );
        notifyListeners();
      }
      return true;
    }
    return false;
  }
}
