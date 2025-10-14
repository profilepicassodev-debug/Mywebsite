import 'package:flutter_test/flutter_test.dart';
import 'package:thexl_gym/core/providers/audit_trail_provider.dart';

void main() {
  group('AuditTrailProvider Tests', () {
    late AuditTrailProvider provider;

    setUp(() {
      provider = AuditTrailProvider();
    });

    test('logs audit event correctly', () {
      provider.logEvent(
        userId: 'user_001',
        userName: 'Test User',
        entity: 'Member',
        action: 'Create',
        details: 'Created new member',
      );

      expect(provider.events.length, 1);
      expect(provider.events.first.entity, 'Member');
      expect(provider.events.first.action, 'Create');
    });

    test('filters events by entity', () {
      provider.logEvent(
        userId: 'user_001',
        userName: 'Test User',
        entity: 'Member',
        action: 'Create',
        details: 'Created member',
      );
      provider.logEvent(
        userId: 'user_002',
        userName: 'Test User 2',
        entity: 'Payment',
        action: 'Collect',
        details: 'Collected payment',
      );

      final filtered = provider.filter(entity: 'Member');
      expect(filtered.length, 1);
      expect(filtered.first.entity, 'Member');
    });

    test('filters events by action', () {
      provider.logEvent(
        userId: 'user_001',
        userName: 'Test User',
        entity: 'Member',
        action: 'Create',
        details: 'Created member',
      );
      provider.logEvent(
        userId: 'user_002',
        userName: 'Test User 2',
        entity: 'Member',
        action: 'Update',
        details: 'Updated member',
      );

      final filtered = provider.filter(action: 'Create');
      expect(filtered.length, 1);
      expect(filtered.first.action, 'Create');
    });

    test('initializes mock data', () {
      provider.initializeMockData();
      expect(provider.events.isNotEmpty, true);
    });
  });
}

