import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class MPINService {
  static const String _mpinKey = 'mpin_setup_completed';
  static const String _mpinHashKey = 'mpin_hash'; // For local verification only

  /// Check if MPIN is set up for the current user
  static Future<bool> isMPINSetup() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_mpinKey) ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Check MPIN status from server
  static Future<Map<String, dynamic>?> checkMPINStatus(String accessToken) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.apiUrl}/auth/mpin/status'),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Setup MPIN on server
  static Future<bool> setupMPIN(String mpin, String accessToken) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.apiUrl}/auth/mpin/setup'),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
        body: json.encode({'mpin': mpin}),
      );

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_mpinKey, true);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Verify MPIN and get new tokens
  static Future<Map<String, dynamic>?> verifyMPIN(String mpin, String accessToken) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.apiUrl}/auth/mpin/verify'),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
        body: json.encode({'mpin': mpin}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Change MPIN
  static Future<bool> changeMPIN(String oldMPIN, String newMPIN, String accessToken) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.apiUrl}/auth/mpin/change'),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'old_mpin': oldMPIN,
          'new_mpin': newMPIN,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Clear MPIN setup status (on logout)
  static Future<void> clearMPINStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_mpinKey);
      await prefs.remove(_mpinHashKey);
    } catch (e) {
      // Ignore errors
    }
  }
}

