import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class WhatsAppService {
  static const String _whatsappUrl = 'https://wa.me/';
  static const String _whatsappBusinessUrl = 'https://api.whatsapp.com/send';

  /// Send a WhatsApp message to a specific phone number
  static Future<bool> sendMessage({
    required String phoneNumber,
    required String message,
    bool useBusinessApi = false,
  }) async {
    try {
      // Clean phone number (remove spaces, dashes, etc.)
      String cleanPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      
      // Ensure phone number starts with country code
      if (!cleanPhoneNumber.startsWith('+')) {
        cleanPhoneNumber = '+91$cleanPhoneNumber'; // Default to India
      }

      String url;
      if (useBusinessApi) {
        // WhatsApp Business API URL
        url = '$_whatsappBusinessUrl?phone=${cleanPhoneNumber.substring(1)}&text=${Uri.encodeComponent(message)}';
      } else {
        // Regular WhatsApp URL
        url = '$_whatsappUrl${cleanPhoneNumber.substring(1)}?text=${Uri.encodeComponent(message)}';
      }

      final Uri uri = Uri.parse(url);
      
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Could not launch WhatsApp');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error sending WhatsApp message: $e');
      }
      return false;
    }
  }

  /// Send a welcome message to a new member
  static Future<bool> sendWelcomeMessage({
    required String memberName,
    required String phoneNumber,
    required String membershipType,
  }) async {
    final message = '''
🎉 Welcome to TheXL Gym, $memberName!

Your $membershipType membership has been activated successfully.

🏋️‍♂️ Your fitness journey starts now!
📱 Download our app: [App Store Link]
🌐 Visit our website: www.thexlgym.com

Need help? Reply to this message or call us at +91-XXXX-XXXX-XX

#TheXLGym #FitnessIsLife
    '''.trim();

    return await sendMessage(
      phoneNumber: phoneNumber,
      message: message,
    );
  }

  /// Send membership expiry reminder
  static Future<bool> sendExpiryReminder({
    required String memberName,
    required String phoneNumber,
    required String expiryDate,
    required int daysLeft,
  }) async {
    String urgencyText = '';
    if (daysLeft <= 1) {
      urgencyText = '🚨 URGENT: ';
    } else if (daysLeft <= 3) {
      urgencyText = '⚠️ REMINDER: ';
    } else if (daysLeft <= 15) {
      urgencyText = '📅 REMINDER: ';
    }

    final message = '''
$urgencyText Hi $memberName!

Your TheXL Gym membership expires on $expiryDate ($daysLeft days left).

🔄 Renew now to continue your fitness journey without interruption!

💳 Renew online: [Renewal Link]
📞 Call us: +91-XXXX-XXXX-XX
🏢 Visit our gym for assistance

Don't let your progress stop! 💪

#TheXLGym #RenewNow
    '''.trim();

    return await sendMessage(
      phoneNumber: phoneNumber,
      message: message,
    );
  }

  /// Send diet plan notification
  static Future<bool> sendDietPlanNotification({
    required String memberName,
    required String phoneNumber,
    required String nutritionistName,
  }) async {
    final message = '''
🍎 Hi $memberName!

Your personalized diet plan has been created by $nutritionistName.

📱 View your plan in TheXL Gym app
🍽️ Follow the meal schedule for best results
💬 Questions? Contact your nutritionist

Start your healthy eating journey today! 🌟

#TheXLGym #HealthyEating
    '''.trim();

    return await sendMessage(
      phoneNumber: phoneNumber,
      message: message,
    );
  }

  /// Send follow-up message for absent members
  static Future<bool> sendFollowUpMessage({
    required String memberName,
    required String phoneNumber,
    required String counselorName,
    required int daysAbsent,
  }) async {
    final message = '''
👋 Hi $memberName!

We noticed you haven't been to TheXL Gym for $daysAbsent days.

We miss you! 💪 Your fitness journey is important to us.

🏋️‍♂️ Ready to get back on track?
📞 Call $counselorName: +91-XXXX-XXXX-XX
💬 Reply to this message

Let's achieve your goals together! 🌟

#TheXLGym #ComeBackStronger
    '''.trim();

    return await sendMessage(
      phoneNumber: phoneNumber,
      message: message,
    );
  }

  /// Send referral reward notification
  static Future<bool> sendReferralReward({
    required String memberName,
    required String phoneNumber,
    required String rewardType,
    required String referredMemberName,
  }) async {
    final message = '''
🎉 Congratulations $memberName!

You've earned a $rewardType for referring $referredMemberName to TheXL Gym!

🏆 Your reward is ready for collection
📱 Check your app for details
🏢 Visit our gym to claim your reward

Thank you for spreading the fitness love! ❤️

#TheXLGym #ReferralReward
    '''.trim();

    return await sendMessage(
      phoneNumber: phoneNumber,
      message: message,
    );
  }

  /// Send workout reminder
  static Future<bool> sendWorkoutReminder({
    required String memberName,
    required String phoneNumber,
    required String workoutType,
    required String trainerName,
    required String time,
  }) async {
    final message = '''
💪 Hi $memberName!

Reminder: Your $workoutType session with $trainerName is at $time today.

🏋️‍♂️ Don't forget to bring:
- Water bottle
- Towel
- Positive attitude!

See you at TheXL Gym! 🌟

#TheXLGym #WorkoutTime
    '''.trim();

    return await sendMessage(
      phoneNumber: phoneNumber,
      message: message,
    );
  }

  /// Send promotional message
  static Future<bool> sendPromotionalMessage({
    required String phoneNumber,
    required String offerTitle,
    required String offerDescription,
    required String validUntil,
  }) async {
    final message = '''
🔥 EXCLUSIVE OFFER for TheXL Gym Members!

$offerTitle

$offerDescription

⏰ Valid until: $validUntil
📱 Book now: [Booking Link]
📞 Call: +91-XXXX-XXXX-XX

Don't miss out on this amazing deal! 💪

#TheXLGym #SpecialOffer
    '''.trim();

    return await sendMessage(
      phoneNumber: phoneNumber,
      message: message,
    );
  }

  /// Check if WhatsApp is installed
  static Future<bool> isWhatsAppInstalled() async {
    try {
      final Uri uri = Uri.parse(_whatsappUrl);
      return await canLaunchUrl(uri);
    } catch (e) {
      return false;
    }
  }

  /// Get WhatsApp contact URL
  static String getContactUrl(String phoneNumber) {
    String cleanPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    if (!cleanPhoneNumber.startsWith('+')) {
      cleanPhoneNumber = '+91$cleanPhoneNumber';
    }
    return '$_whatsappUrl${cleanPhoneNumber.substring(1)}';
  }

  /// Copy phone number to clipboard
  static Future<void> copyPhoneNumber(String phoneNumber) async {
    await Clipboard.setData(ClipboardData(text: phoneNumber));
  }
}
