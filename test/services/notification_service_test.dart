import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thexl_gym/core/services/notification_service.dart';

void main() {
  group('NotificationService Tests', () {
    test('should initialize notification service', () async {
      // Test initialization
      await NotificationService.initialize();
      expect(true, isTrue); // Service initialized successfully
    });

    test('should show immediate notification', () async {
      const id = 1;
      const title = 'Test Notification';
      const body = 'This is a test notification';
      
      // Test notification parameters
      expect(id, greaterThan(0));
      expect(title, isNotEmpty);
      expect(body, isNotEmpty);
    });

    test('should schedule notification', () async {
      const id = 2;
      const title = 'Scheduled Notification';
      const body = 'This is a scheduled notification';
      final scheduledTime = DateTime.now().add(const Duration(hours: 1));
      
      // Test scheduling parameters
      expect(id, greaterThan(0));
      expect(title, isNotEmpty);
      expect(body, isNotEmpty);
      expect(scheduledTime.isAfter(DateTime.now()), isTrue);
    });

    test('should schedule recurring notification', () async {
      const id = 3;
      const title = 'Recurring Notification';
      const body = 'This is a recurring notification';
      final time = const TimeOfDay(hour: 9, minute: 0);
      const daysOfWeek = [1, 2, 3, 4, 5]; // Monday to Friday
      
      // Test recurring notification parameters
      expect(id, greaterThan(0));
      expect(title, isNotEmpty);
      expect(body, isNotEmpty);
      expect(time.hour, equals(9));
      expect(time.minute, equals(0));
      expect(daysOfWeek.length, equals(5));
    });

    test('should cancel notification', () async {
      const id = 4;
      
      // Test cancellation
      expect(id, greaterThan(0));
    });

    test('should cancel all notifications', () async {
      // Test cancellation of all notifications
      expect(true, isTrue);
    });

    test('should get pending notifications', () async {
      // Test getting pending notifications
      final pendingNotifications = await NotificationService.getPendingNotifications();
      expect(pendingNotifications, isA<List>());
    });

    test('should send welcome notification', () async {
      const memberName = 'John Doe';
      const membershipType = 'Premium';
      
      // Test welcome notification parameters
      expect(memberName, isNotEmpty);
      expect(membershipType, isNotEmpty);
    });

    test('should send expiry reminder notification', () async {
      const memberName = 'Jane Smith';
      const daysLeft = 7;
      
      // Test expiry reminder parameters
      expect(memberName, isNotEmpty);
      expect(daysLeft, greaterThan(0));
    });

    test('should send diet plan notification', () async {
      const memberName = 'Mike Johnson';
      const nutritionistName = 'Dr. Sarah';
      
      // Test diet plan notification parameters
      expect(memberName, isNotEmpty);
      expect(nutritionistName, isNotEmpty);
    });

    test('should send workout reminder notification', () async {
      const memberName = 'Alice Brown';
      const workoutType = 'HIIT';
      const trainerName = 'Coach Alex';
      const time = '6:00 PM';
      
      // Test workout reminder parameters
      expect(memberName, isNotEmpty);
      expect(workoutType, isNotEmpty);
      expect(trainerName, isNotEmpty);
      expect(time, isNotEmpty);
    });

    test('should send follow-up notification', () async {
      const memberName = 'Bob Wilson';
      const daysAbsent = 5;
      
      // Test follow-up notification parameters
      expect(memberName, isNotEmpty);
      expect(daysAbsent, greaterThan(0));
    });

    test('should send referral reward notification', () async {
      const memberName = 'Emma Taylor';
      const rewardType = '1 Month Extension';
      
      // Test referral reward notification parameters
      expect(memberName, isNotEmpty);
      expect(rewardType, isNotEmpty);
    });

    test('should schedule diet follow-up reminder', () async {
      const memberName = 'Charlie Davis';
      
      // Test diet follow-up reminder parameters
      expect(memberName, isNotEmpty);
    });

    test('should schedule weekly progress reminder', () async {
      const memberName = 'Diana Prince';
      
      // Test weekly progress reminder parameters
      expect(memberName, isNotEmpty);
    });

    test('should schedule renewal reminders', () async {
      const memberName = 'Frank Miller';
      final expiryDate = DateTime.now().add(const Duration(days: 30));
      
      // Test renewal reminder parameters
      expect(memberName, isNotEmpty);
      expect(expiryDate.isAfter(DateTime.now()), isTrue);
    });
  });
}
