import 'dart:convert';
import 'package:kk_thotix_norvex_lunaro/features/product/domain/models/product_model.dart';

class SizingUnitConverter {
  static double cmToInch(double cm) => double.parse((cm / 2.54).toStringAsFixed(1));
  static double inchToCm(double inch) => double.parse((inch * 2.54).toStringAsFixed(1));
  static double kgToLbs(double kg) => double.parse((kg / 0.453592).toStringAsFixed(1));
  static double lbsToKg(double lbs) => double.parse((lbs * 0.453592).toStringAsFixed(1));

  static String formatRange(double? minVal, double? maxVal, {bool useInches = false}) {
    if (minVal == null && maxVal == null) return '-';
    double? fMin = minVal != null ? (useInches ? cmToInch(minVal) : minVal) : null;
    double? fMax = maxVal != null ? (useInches ? cmToInch(maxVal) : maxVal) : null;
    String fmt(double v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);
    if (fMin != null && fMax != null && (fMin - fMax).abs() > 0.05) {
      return '${fmt(fMin)} - ${fmt(fMax)}';
    }
    final single = fMin ?? fMax!;
    return fmt(single);
  }
}

double? _toDouble(dynamic value) {
  if (value == null || value.toString().trim().isEmpty) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

int _toInt(dynamic value, [int fallback = 0]) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? fallback;
}

class BodyProfileModel {
  final int? id;
  final String profileName;
  final String gender;
  final double? heightCm;
  final double? weightKg;
  final double? chestCm;
  final double? waistCm;
  final double? hipCm;
  final double? shoulderCm;
  final double? inseamCm;
  final double? footLengthMm;
  final String bodyShape;
  final String fitPreference;
  final bool isDefault;

  const BodyProfileModel({
    this.id,
    this.profileName = 'My Fit',
    this.gender = 'male',
    this.heightCm,
    this.weightKg,
    this.chestCm,
    this.waistCm,
    this.hipCm,
    this.shoulderCm,
    this.inseamCm,
    this.footLengthMm,
    this.bodyShape = 'average',
    this.fitPreference = 'regular',
    this.isDefault = true,
  });

  bool get hasMeasurements =>
      heightCm != null ||
      weightKg != null ||
      chestCm != null ||
      waistCm != null ||
      hipCm != null ||
      shoulderCm != null ||
      inseamCm != null ||
      footLengthMm != null;

  factory BodyProfileModel.fromJson(Map<String, dynamic> json) {
    return BodyProfileModel(
      id: json['id'] != null ? _toInt(json['id']) : null,
      profileName: (json['profile_name'] ?? 'My Fit').toString(),
      gender: (json['gender'] ?? 'male').toString(),
      heightCm: _toDouble(json['height_cm']),
      weightKg: _toDouble(json['weight_kg']),
      chestCm: _toDouble(json['chest_cm']),
      waistCm: _toDouble(json['waist_cm']),
      hipCm: _toDouble(json['hip_cm']),
      shoulderCm: _toDouble(json['shoulder_cm']),
      inseamCm: _toDouble(json['inseam_cm']),
      footLengthMm: _toDouble(json['foot_length_mm']),
      bodyShape: (json['body_shape'] ?? 'average').toString(),
      fitPreference: (json['fit_preference'] ?? 'regular').toString(),
      isDefault: json['is_default'] == true || json['is_default'] == 1,
    );
  }

  Map<String, dynamic> toApiMap({bool saveProfile = true}) {
    final map = <String, dynamic>{
      'profile_name': profileName,
      'gender': gender,
      'body_shape': bodyShape,
      'fit_preference': fitPreference,
      'is_default': isDefault,
      'save_profile': saveProfile,
    };
    if (heightCm != null) map['height_cm'] = heightCm;
    if (weightKg != null) map['weight_kg'] = weightKg;
    if (chestCm != null) map['chest_cm'] = chestCm;
    if (waistCm != null) map['waist_cm'] = waistCm;
    if (hipCm != null) map['hip_cm'] = hipCm;
    if (shoulderCm != null) map['shoulder_cm'] = shoulderCm;
    if (inseamCm != null) map['inseam_cm'] = inseamCm;
    if (footLengthMm != null) map['foot_length_mm'] = footLengthMm;
    return map;
  }

  Map<String, dynamic> toQueryParams({String? garmentType, String? search, int limit = 20, int offset = 1}) {
    final params = <String, dynamic>{
      'my_fit': 1,
      'gender': gender,
      'body_shape': bodyShape,
      'fit_preference': fitPreference,
      'limit': limit,
      'offset': offset,
    };
    if (heightCm != null) params['height_cm'] = heightCm;
    if (weightKg != null) params['weight_kg'] = weightKg;
    if (chestCm != null) params['chest_cm'] = chestCm;
    if (waistCm != null) params['waist_cm'] = waistCm;
    if (hipCm != null) params['hip_cm'] = hipCm;
    if (shoulderCm != null) params['shoulder_cm'] = shoulderCm;
    if (inseamCm != null) params['inseam_cm'] = inseamCm;
    if (footLengthMm != null) params['foot_length_mm'] = footLengthMm;
    if (garmentType != null && garmentType.isNotEmpty) params['garment_type'] = garmentType;
    if (search != null && search.trim().isNotEmpty) params['search'] = search.trim();
    return params;
  }

  String toStorageJson() {
    final map = toApiMap(saveProfile: false);
    if (id != null) {
      map['id'] = id;
    }
    return jsonEncode(map);
  }

  static BodyProfileModel? fromStorageJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return BodyProfileModel.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  BodyProfileModel copyWith({
    int? id,
    String? profileName,
    String? gender,
    double? heightCm,
    double? weightKg,
    double? chestCm,
    double? waistCm,
    double? hipCm,
    double? shoulderCm,
    double? inseamCm,
    double? footLengthMm,
    String? bodyShape,
    String? fitPreference,
    bool? isDefault,
  }) {
    return BodyProfileModel(
      id: id ?? this.id,
      profileName: profileName ?? this.profileName,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      chestCm: chestCm ?? this.chestCm,
      waistCm: waistCm ?? this.waistCm,
      hipCm: hipCm ?? this.hipCm,
      shoulderCm: shoulderCm ?? this.shoulderCm,
      inseamCm: inseamCm ?? this.inseamCm,
      footLengthMm: footLengthMm ?? this.footLengthMm,
      bodyShape: bodyShape ?? this.bodyShape,
      fitPreference: fitPreference ?? this.fitPreference,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

class SizeMeasurementRow {
  final String sizeLabel;
  final String? cnEquivalent;
  final String? euEquivalent;
  final String? usEquivalent;
  final String? ukEquivalent;
  final double? chestMin;
  final double? chestMax;
  final double? waistMin;
  final double? waistMax;
  final double? hipMin;
  final double? hipMax;
  final double? shoulderMin;
  final double? shoulderMax;
  final double? lengthCm;
  final double? sleeveCm;
  final double? inseamCm;
  final double? footLengthMm;
  final bool inStock;
  final int stockQty;

  const SizeMeasurementRow({
    required this.sizeLabel,
    this.cnEquivalent,
    this.euEquivalent,
    this.usEquivalent,
    this.ukEquivalent,
    this.chestMin,
    this.chestMax,
    this.waistMin,
    this.waistMax,
    this.hipMin,
    this.hipMax,
    this.shoulderMin,
    this.shoulderMax,
    this.lengthCm,
    this.sleeveCm,
    this.inseamCm,
    this.footLengthMm,
    this.inStock = true,
    this.stockQty = 0,
  });

  factory SizeMeasurementRow.fromJson(Map<String, dynamic> json) {
    return SizeMeasurementRow(
      sizeLabel: (json['size_label'] ?? '').toString(),
      cnEquivalent: json['cn_equivalent']?.toString(),
      euEquivalent: json['eu_equivalent']?.toString(),
      usEquivalent: json['us_equivalent']?.toString(),
      ukEquivalent: json['uk_equivalent']?.toString(),
      chestMin: _toDouble(json['chest_min']),
      chestMax: _toDouble(json['chest_max']),
      waistMin: _toDouble(json['waist_min']),
      waistMax: _toDouble(json['waist_max']),
      hipMin: _toDouble(json['hip_min']),
      hipMax: _toDouble(json['hip_max']),
      shoulderMin: _toDouble(json['shoulder_min']),
      shoulderMax: _toDouble(json['shoulder_max']),
      lengthCm: _toDouble(json['length_cm']),
      sleeveCm: _toDouble(json['sleeve_cm']),
      inseamCm: _toDouble(json['inseam_cm']),
      footLengthMm: _toDouble(json['foot_length_mm']),
      inStock: json['in_stock'] != false && json['in_stock'] != 0,
      stockQty: _toInt(json['stock_qty']),
    );
  }
}

class ZoneFitModel {
  final String dimension;
  final String label;
  final String status;
  final String statusLabel;
  final int score;
  final double? userValue;
  final double? rangeMin;
  final double? rangeMax;
  final String unit;

  const ZoneFitModel({
    required this.dimension,
    required this.label,
    required this.status,
    required this.statusLabel,
    required this.score,
    this.userValue,
    this.rangeMin,
    this.rangeMax,
    this.unit = 'cm',
  });

  factory ZoneFitModel.fromJson(Map<String, dynamic> json) {
    return ZoneFitModel(
      dimension: (json['dimension'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      status: (json['status'] ?? 'ideal').toString(),
      statusLabel: (json['status_label'] ?? '').toString(),
      score: _toInt(json['score']),
      userValue: _toDouble(json['user_value']),
      rangeMin: _toDouble(json['range_min']),
      rangeMax: _toDouble(json['range_max']),
      unit: (json['unit'] ?? 'cm').toString(),
    );
  }
}

class CommunityFitModel {
  final int total;
  final int runsSmallPct;
  final int trueToSizePct;
  final int runsLargePct;

  const CommunityFitModel({
    this.total = 0,
    this.runsSmallPct = 0,
    this.trueToSizePct = 100,
    this.runsLargePct = 0,
  });

  factory CommunityFitModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const CommunityFitModel();
    return CommunityFitModel(
      total: _toInt(json['total']),
      runsSmallPct: _toInt(json['runs_small_pct']),
      trueToSizePct: _toInt(json['true_to_size_pct'], 100),
      runsLargePct: _toInt(json['runs_large_pct']),
    );
  }
}

class SizeRecommendationModel {
  final bool hasSizeGuide;
  final String? recommendedSize;
  final bool recommendedInStock;
  final int confidence;
  final String fitSummary;
  final String? outOfStockWarning;
  final List<ZoneFitModel> zoneBreakdown;
  final CommunityFitModel communityFit;

  const SizeRecommendationModel({
    required this.hasSizeGuide,
    this.recommendedSize,
    this.recommendedInStock = true,
    this.confidence = 0,
    this.fitSummary = 'perfect',
    this.outOfStockWarning,
    this.zoneBreakdown = const [],
    this.communityFit = const CommunityFitModel(),
  });

  factory SizeRecommendationModel.fromJson(Map<String, dynamic> json) {
    final zonesRaw = json['zone_breakdown'];
    final zones = <ZoneFitModel>[];
    if (zonesRaw is List) {
      for (final z in zonesRaw) {
        if (z is Map<String, dynamic>) {
          zones.add(ZoneFitModel.fromJson(z));
        }
      }
    }
    return SizeRecommendationModel(
      hasSizeGuide: json['has_size_guide'] == true || json['has_size_guide'] == 1,
      recommendedSize: json['recommended_size']?.toString(),
      recommendedInStock: json['recommended_in_stock'] != false,
      confidence: _toInt(json['confidence']),
      fitSummary: (json['fit_summary'] ?? 'perfect').toString(),
      outOfStockWarning: json['out_of_stock_warning']?.toString(),
      zoneBreakdown: zones,
      communityFit: CommunityFitModel.fromJson(
        json['community_fit'] is Map<String, dynamic> ? json['community_fit'] as Map<String, dynamic> : null,
      ),
    );
  }
}

class ProductSizeGuideModel {
  final bool hasSizeGuide;
  final int productId;
  final String garmentType;
  final String garmentTypeLabel;
  final String gender;
  final String sizeSystem;
  final String fitCut;
  final String fitCutLabel;
  final String stretchLevel;
  final String stretchLabel;
  final String measurementBasis;
  final String? fitNotes;
  final List<SizeMeasurementRow> measurements;
  final CommunityFitModel communityFit;
  final SizeRecommendationModel? recommendation;

  const ProductSizeGuideModel({
    required this.hasSizeGuide,
    required this.productId,
    this.garmentType = 'tops',
    this.garmentTypeLabel = 'ملابس',
    this.gender = 'unisex',
    this.sizeSystem = 'INT',
    this.fitCut = 'regular',
    this.fitCutLabel = 'عادي',
    this.stretchLevel = 'low',
    this.stretchLabel = 'مرونة خفيفة',
    this.measurementBasis = 'garment_flat',
    this.fitNotes,
    this.measurements = const [],
    this.communityFit = const CommunityFitModel(),
    this.recommendation,
  });

  factory ProductSizeGuideModel.fromJson(Map<String, dynamic> json) {
    final hasGuide = json['has_size_guide'] == true || json['has_size_guide'] == 1;
    final profile = json['profile'] is Map<String, dynamic> ? json['profile'] as Map<String, dynamic> : <String, dynamic>{};
    final rowsRaw = json['measurements'];
    final rows = <SizeMeasurementRow>[];
    if (rowsRaw is List) {
      for (final r in rowsRaw) {
        if (r is Map<String, dynamic>) {
          rows.add(SizeMeasurementRow.fromJson(r));
        }
      }
    }

    return ProductSizeGuideModel(
      hasSizeGuide: hasGuide,
      productId: _toInt(json['product_id']),
      garmentType: (profile['garment_type'] ?? 'tops').toString(),
      garmentTypeLabel: (profile['garment_type_label'] ?? 'ملابس').toString(),
      gender: (profile['gender'] ?? 'unisex').toString(),
      sizeSystem: (profile['size_system'] ?? 'INT').toString(),
      fitCut: (profile['fit_cut'] ?? 'regular').toString(),
      fitCutLabel: (profile['fit_cut_label'] ?? 'عادي').toString(),
      stretchLevel: (profile['stretch_level'] ?? 'low').toString(),
      stretchLabel: (profile['stretch_label'] ?? 'مرونة خفيفة').toString(),
      measurementBasis: (profile['measurement_basis'] ?? 'garment_flat').toString(),
      fitNotes: profile['fit_notes']?.toString(),
      measurements: rows,
      communityFit: CommunityFitModel.fromJson(
        json['community_fit'] is Map<String, dynamic> ? json['community_fit'] as Map<String, dynamic> : null,
      ),
      recommendation: json['recommendation'] is Map<String, dynamic>
          ? SizeRecommendationModel.fromJson(json['recommendation'] as Map<String, dynamic>)
          : null,
    );
  }
}

class MyFitMatchedProduct {
  final Product product;
  final String? recommendedSize;
  final int confidence;
  final bool inStock;
  final String? garmentType;

  const MyFitMatchedProduct({
    required this.product,
    this.recommendedSize,
    this.confidence = 0,
    this.inStock = true,
    this.garmentType,
  });

  factory MyFitMatchedProduct.fromJson(Map<String, dynamic> json) {
    final fit = json['my_fit'] is Map<String, dynamic> ? json['my_fit'] as Map<String, dynamic> : null;
    return MyFitMatchedProduct(
      product: Product.fromJson(json),
      recommendedSize: fit?['recommended_size']?.toString(),
      confidence: _toInt(fit?['confidence']),
      inStock: fit?['in_stock'] != false,
      garmentType: fit?['garment_type']?.toString(),
    );
  }
}
