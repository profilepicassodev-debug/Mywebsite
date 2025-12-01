import 'dart:async';
import 'package:get/get.dart';
import '../services/api_service.dart';
import 'dart:convert';

/// Service to handle automated workflows
class AutomationService {
  final ApiService _apiService = ApiService();
  Timer? _referralCallTimer;
  Timer? _serviceCallTimer;
  Timer? _followUpTimer;
  Timer? _birthdayWishTimer;
  Timer? _expiryAlertTimer;

  /// Start referral call automation (30-minute check)
  Future<void> startReferralCallAutomation() async {
    _referralCallTimer?.cancel();
    _referralCallTimer = Timer.periodic(Duration(minutes: 30), (timer) async {
      try {
        final response = await _apiService.post('/automation/referral-calls/check');
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          if (data['calls_made'] != null && data['calls_made'] > 0) {
            Get.snackbar(
              'Automation',
              '${data['calls_made']} referral calls processed',
              duration: Duration(seconds: 3),
            );
          }
        }
      } catch (e) {
        // Silent fail for automation
      }
    });
  }

  /// Start service call automation (monthly check)
  Future<void> startServiceCallAutomation() async {
    _serviceCallTimer?.cancel();
    _serviceCallTimer = Timer.periodic(Duration(days: 1), (timer) async {
      try {
        final response = await _apiService.post('/automation/service-calls/monthly');
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          if (data['calls_scheduled'] != null && data['calls_scheduled'] > 0) {
            Get.snackbar(
              'Automation',
              '${data['calls_scheduled']} monthly service calls scheduled',
              duration: Duration(seconds: 3),
            );
          }
        }
      } catch (e) {
        // Silent fail for automation
      }
    });
  }

  /// Start follow-up call automation (daily check)
  Future<void> startFollowUpCallAutomation() async {
    _followUpTimer?.cancel();
    _followUpTimer = Timer.periodic(Duration(hours: 1), (timer) async {
      try {
        // Check for 3-day absence follow-ups
        final absentResponse = await _apiService.post('/automation/follow-ups/absent-3days');
        if (absentResponse.statusCode == 200) {
          final absentData = json.decode(absentResponse.body);
          if (absentData['follow_ups_created'] != null && absentData['follow_ups_created'] > 0) {
            Get.snackbar(
              'Automation',
              '${absentData['follow_ups_created']} 3-day absence follow-ups created',
              duration: Duration(seconds: 3),
            );
          }
        }

        // Check for 45-day follow-ups
        final day45Response = await _apiService.post('/automation/follow-ups/45days');
        if (day45Response.statusCode == 200) {
          final day45Data = json.decode(day45Response.body);
          if (day45Data['follow_ups_created'] != null && day45Data['follow_ups_created'] > 0) {
            Get.snackbar(
              'Automation',
              '${day45Data['follow_ups_created']} 45-day follow-ups created',
              duration: Duration(seconds: 3),
            );
          }
        }

        // Check for twice-weekly nutrition follow-ups
        final nutritionResponse = await _apiService.post('/automation/follow-ups/nutrition-twice-weekly');
        if (nutritionResponse.statusCode == 200) {
          final nutritionData = json.decode(nutritionResponse.body);
          if (nutritionData['follow_ups_created'] != null && nutritionData['follow_ups_created'] > 0) {
            // Silent notification for frequent updates
          }
        }
      } catch (e) {
        // Silent fail for automation
      }
    });
  }

  /// Start birthday/anniversary wish automation (daily check)
  Future<void> startBirthdayWishAutomation() async {
    _birthdayWishTimer?.cancel();
    _birthdayWishTimer = Timer.periodic(Duration(hours: 6), (timer) async {
      try {
        final response = await _apiService.post('/automation/birthday-wishes/send');
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          if (data['wishes_sent'] != null && data['wishes_sent'] > 0) {
            Get.snackbar(
              'Automation',
              '${data['wishes_sent']} birthday/anniversary wishes sent',
              duration: Duration(seconds: 3),
            );
          }
        }
      } catch (e) {
        // Silent fail for automation
      }
    });
  }

  /// Start expiry alert automation (daily check)
  Future<void> startExpiryAlertAutomation() async {
    _expiryAlertTimer?.cancel();
    _expiryAlertTimer = Timer.periodic(Duration(hours: 12), (timer) async {
      try {
        final response = await _apiService.post('/automation/expiry-alerts/check');
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          if (data['alerts_sent'] != null && data['alerts_sent'] > 0) {
            Get.snackbar(
              'Automation',
              '${data['alerts_sent']} expiry alerts sent',
              duration: Duration(seconds: 3),
            );
          }
        }
      } catch (e) {
        // Silent fail for automation
      }
    });
  }

  /// Start all automations
  Future<void> startAllAutomations() async {
    await startReferralCallAutomation();
    await startServiceCallAutomation();
    await startFollowUpCallAutomation();
    await startBirthdayWishAutomation();
    await startExpiryAlertAutomation();
  }

  /// Stop all automations
  void stopAllAutomations() {
    _referralCallTimer?.cancel();
    _serviceCallTimer?.cancel();
    _followUpTimer?.cancel();
    _birthdayWishTimer?.cancel();
    _expiryAlertTimer?.cancel();
  }

  /// Dispose all timers
  void dispose() {
    stopAllAutomations();
  }
}

