import 'package:flutter_test/flutter_test.dart';
import 'package:thexl_gym/core/services/deeplink_service.dart';

void main() {
  group('DeepLinkService Tests', () {
    late DeepLinkService deepLinkService;

    setUp(() {
      deepLinkService = DeepLinkService();
    });

    test('generates correct deep link', () {
      final link = deepLinkService.generateDeepLink('/member-dashboard');
      expect(link, '/member-dashboard');
    });

    test('generates deep link with parameters', () {
      final link = deepLinkService.generateDeepLink(
        '/diet-plan',
        params: {'id': '123'},
      );
      expect(link, contains('/diet-plan'));
      expect(link, contains('id=123'));
    });

    test('handles null payload gracefully', () {
      expect(
        () async => await deepLinkService.handleNotificationPayload(null),
        returnsNormally,
      );
    });

    test('handles empty payload gracefully', () {
      expect(
        () async => await deepLinkService.handleNotificationPayload(''),
        returnsNormally,
      );
    });
  });
}

