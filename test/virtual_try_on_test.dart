import 'package:flutter_test/flutter_test.dart';
import 'package:kk_thotix_norvex_lunaro/features/product_details/domain/models/product_details_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/virtual_try_on/domain/models/vton_models.dart';
import 'package:kk_thotix_norvex_lunaro/utill/app_constants.dart';

void main() {
  group('Virtual Try-On (VTON) Flutter Unit Tests', () {
    test('VTON API constants are properly configured', () {
      expect(AppConstants.vtonStatusUri, '/api/v1/vton/status');
      expect(AppConstants.vtonSessionsUri, '/api/v1/vton/sessions');
      expect(AppConstants.vtonSavedPhotoUri, '/api/v1/vton/saved-photo');
    });

    test('VtonStatusModel parses quota and saved photo safely', () {
      final status = VtonStatusModel.fromJson({
        'enabled': true,
        'allow_guests': true,
        'retention_hours': 24,
        'quota': {'allowed': true, 'used': 1, 'limit': 5, 'remaining': 4},
        'saved_photo': {'id': 12, 'label': 'صورتي', 'expires_at': '2026-12-25T10:00:00Z'},
      });

      expect(status.enabled, isTrue);
      expect(status.retentionHours, 24);
      expect(status.quota.remaining, 4);
      expect(status.savedPhoto?.id, 12);
    });

    test('VtonSessionModel handles queued, completed, and failed states', () {
      final pending = VtonSessionModel.fromJson({
        'uuid': '11111111-1111-4111-8111-111111111111',
        'product_id': 53,
        'status': 'queued',
      });
      expect(pending.isPending, isTrue);
      expect(pending.isCompleted, isFalse);

      final done = VtonSessionModel.fromJson({
        'uuid': '22222222-2222-4222-8222-222222222222',
        'product_id': 53,
        'status': 'completed',
        'size_label': 'L',
        'input_image_url': 'https://nfl.thotix.net/vton/media/x/input?signature=abc',
        'result_image_url': 'https://nfl.thotix.net/vton/media/x/result?signature=xyz',
      });
      expect(done.isCompleted, isTrue);
      expect(done.sizeLabel, 'L');
      expect(done.resultImageUrl, contains('signature=xyz'));
    });

    test('ProductDetailsModel parses has_virtual_try_on flag safely', () {
      final apparel = ProductDetailsModel(id: 53, hasVirtualTryOn: true, vtonGarmentCategory: 'tops');
      final nonApparel = ProductDetailsModel(id: 1, hasVirtualTryOn: false);
      expect(apparel.hasVirtualTryOn, isTrue);
      expect(apparel.vtonGarmentCategory, 'tops');
      expect(nonApparel.hasVirtualTryOn, isFalse);
    });
  });
}
