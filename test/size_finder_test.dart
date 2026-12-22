import 'package:flutter_test/flutter_test.dart';
import 'package:kk_thotix_norvex_lunaro/features/product_details/domain/models/product_details_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/size_finder/domain/models/size_finder_models.dart';
import 'package:kk_thotix_norvex_lunaro/utill/app_constants.dart';

void main() {
  group('Smart Garment Sizing Flutter Unit Tests', () {
    test('Sizing API endpoints are configured properly', () {
      expect(AppConstants.sizingMetaUri, '/api/v1/sizing/meta');
      expect(AppConstants.sizingProductUri, '/api/v1/sizing/product/');
      expect(AppConstants.sizingRecommendUri, '/api/v1/sizing/recommend/');
      expect(AppConstants.sizingFilterProductsUri, '/api/v1/sizing/filter-products');
      expect(AppConstants.sizingFeedbackUri, '/api/v1/sizing/feedback');
      expect(AppConstants.customerBodyProfilesUri, '/api/v1/customer/body-profiles');
    });

    test('SizingUnitConverter converts metric <-> imperial accurately', () {
      expect(SizingUnitConverter.cmToInch(100.0), closeTo(39.4, 0.1));
      expect(SizingUnitConverter.inchToCm(39.4), closeTo(100.1, 0.2));
      expect(SizingUnitConverter.kgToLbs(75.0), closeTo(165.3, 0.2));
      expect(SizingUnitConverter.lbsToKg(165.3), closeTo(75.0, 0.2));
      expect(SizingUnitConverter.formatRange(96, 102, useInches: false), '96 - 102');
      expect(SizingUnitConverter.formatRange(96, 102, useInches: true), '37.8 - 40.2');
      expect(SizingUnitConverter.formatRange(null, null), '-');
    });

    test('BodyProfileModel serializes and restores cleanly for local cache and API', () {
      const profile = BodyProfileModel(
        gender: 'male',
        heightCm: 178,
        weightKg: 78,
        chestCm: 100,
        waistCm: 84,
        fitPreference: 'regular',
      );
      expect(profile.hasMeasurements, isTrue);

      final raw = profile.toStorageJson();
      final restored = BodyProfileModel.fromStorageJson(raw);
      expect(restored, isNotNull);
      expect(restored!.gender, 'male');
      expect(restored.heightCm, 178);
      expect(restored.weightKg, 78);
      expect(restored.chestCm, 100);

      final query = profile.toQueryParams(garmentType: 'tops');
      expect(query['my_fit'], 1);
      expect(query['garment_type'], 'tops');
      expect(query['height_cm'], 178);
    });

    test('ProductSizeGuideModel and SizeRecommendationModel parse backend payloads', () {
      final guide = ProductSizeGuideModel.fromJson({
        'has_size_guide': true,
        'product_id': 999,
        'profile': {
          'garment_type': 'tops',
          'garment_type_label': 'ملابس علوية',
          'gender': 'men',
          'size_system': 'INT',
          'fit_cut': 'regular',
          'fit_cut_label': 'عادي',
          'stretch_level': 'low',
          'stretch_label': 'مرونة خفيفة',
          'measurement_basis': 'garment_flat',
        },
        'measurements': [
          {
            'size_label': 'L',
            'cn_equivalent': '175/96A',
            'eu_equivalent': '50',
            'us_equivalent': 'L',
            'chest_min': 106,
            'chest_max': 110,
            'in_stock': true,
            'stock_qty': 12,
          },
        ],
        'community_fit': {
          'total': 5,
          'runs_small_pct': 0,
          'true_to_size_pct': 100,
          'runs_large_pct': 0,
        },
        'recommendation': {
          'has_size_guide': true,
          'recommended_size': 'L',
          'recommended_in_stock': true,
          'confidence': 95,
          'fit_summary': 'perfect',
          'zone_breakdown': [
            {
              'dimension': 'chest',
              'label': 'الصدر',
              'status': 'ideal',
              'status_label': 'مظبوط مثالي',
              'score': 96,
              'user_value': 99,
              'range_min': 94,
              'range_max': 104,
              'unit': 'cm',
            },
          ],
        },
      });

      expect(guide.hasSizeGuide, isTrue);
      expect(guide.measurements.length, 1);
      expect(guide.measurements.first.cnEquivalent, '175/96A');
      expect(guide.recommendation?.recommendedSize, 'L');
      expect(guide.recommendation?.confidence, 95);
      expect(guide.recommendation?.zoneBreakdown.first.status, 'ideal');
    });

    test('ProductDetailsModel parses has_size_guide boolean safely', () {
      final nonApparel = ProductDetailsModel(id: 1, hasSizeGuide: false);
      final apparel = ProductDetailsModel(id: 2, hasSizeGuide: true);
      expect(nonApparel.hasSizeGuide, isFalse);
      expect(apparel.hasSizeGuide, isTrue);
    });
  });
}
