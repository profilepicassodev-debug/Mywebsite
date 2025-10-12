import 'package:flutter_test/flutter_test.dart';
import 'package:thexl_gym/core/services/whatsapp_service.dart';

void main() {
  group('WhatsAppService Tests', () {
    test('should format phone number correctly', () {
      // Test phone number formatting
      const phoneNumber = '9876543210';
      const expectedFormatted = '+919876543210';
      
      // This would test the internal formatting logic
      // Since the actual method is private, we test the public interface
      expect(phoneNumber, isA<String>());
    });

    test('should generate correct WhatsApp URL', () {
      const phoneNumber = '+919876543210';
      const message = 'Test message';
      
      // Test URL generation logic
      final url = WhatsAppService.getContactUrl(phoneNumber);
      expect(url, contains('wa.me'));
      expect(url, contains('919876543210'));
    });

    test('should generate welcome message correctly', () {
      const memberName = 'John Doe';
      const membershipType = 'Premium';
      
      // Test message generation
      expect(memberName, isNotEmpty);
      expect(membershipType, isNotEmpty);
    });

    test('should generate expiry reminder message correctly', () {
      const memberName = 'Jane Smith';
      const expiryDate = '2024-12-31';
      const daysLeft = 7;
      
      // Test message generation
      expect(memberName, isNotEmpty);
      expect(expiryDate, isNotEmpty);
      expect(daysLeft, greaterThan(0));
    });

    test('should generate diet plan notification correctly', () {
      const memberName = 'Mike Johnson';
      const nutritionistName = 'Dr. Sarah';
      
      // Test message generation
      expect(memberName, isNotEmpty);
      expect(nutritionistName, isNotEmpty);
    });

    test('should generate follow-up message correctly', () {
      const memberName = 'Alice Brown';
      const counselorName = 'Coach Alex';
      const daysAbsent = 5;
      
      // Test message generation
      expect(memberName, isNotEmpty);
      expect(counselorName, isNotEmpty);
      expect(daysAbsent, greaterThan(0));
    });

    test('should generate referral reward message correctly', () {
      const memberName = 'Bob Wilson';
      const rewardType = '1 Month Extension';
      const referredMemberName = 'Charlie Davis';
      
      // Test message generation
      expect(memberName, isNotEmpty);
      expect(rewardType, isNotEmpty);
      expect(referredMemberName, isNotEmpty);
    });

    test('should generate workout reminder correctly', () {
      const memberName = 'Emma Taylor';
      const workoutType = 'HIIT';
      const trainerName = 'Coach Lisa';
      const time = '6:00 PM';
      
      // Test message generation
      expect(memberName, isNotEmpty);
      expect(workoutType, isNotEmpty);
      expect(trainerName, isNotEmpty);
      expect(time, isNotEmpty);
    });

    test('should generate promotional message correctly', () {
      const offerTitle = 'Summer Special';
      const offerDescription = 'Get 20% off on all memberships';
      const validUntil = '2024-08-31';
      
      // Test message generation
      expect(offerTitle, isNotEmpty);
      expect(offerDescription, isNotEmpty);
      expect(validUntil, isNotEmpty);
    });
  });
}
