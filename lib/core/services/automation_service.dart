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
        // Backend: POST /front_desk/automation/check_referral_calls
        final response = await _apiService.post('/front_desk/automation/check_referral_calls');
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
        // No backend endpoint for this automation at the moment.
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
        // No backend endpoint for these automations at the moment.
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
        // No backend endpoint for this automation at the moment.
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
        // No backend endpoint for this automation at the moment.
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

