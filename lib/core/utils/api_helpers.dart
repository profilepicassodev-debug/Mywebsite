import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/neon_theme.dart';
import '../services/api_service.dart' as api;

/// Helper class for safe API calls with error handling
class ApiHelpers {
  /// Safely get a list from API response
  static List<Map<String, dynamic>> safeGetList(dynamic response) {
    try {
      if (response == null) return [];
      
      if (response is List) {
        return List<Map<String, dynamic>>.from(response.map((e) => e as Map<String, dynamic>));
      }
      
      if (response is Map) {
        final data = response['data'];
        if (data == null) return [];
        
        if (data is List) {
          return List<Map<String, dynamic>>.from(data.map((e) => e as Map<String, dynamic>));
        }
        
        // Sometimes data is nested further
        if (data is Map && data['data'] is List) {
          return List<Map<String, dynamic>>.from((data['data'] as List).map((e) => e as Map<String, dynamic>));
        }
      }
      
      return [];
    } catch (e) {
      print('❌ Error parsing list response: $e');
      return [];
    }
  }

  /// Safely get a map from API response
  static Map<String, dynamic> safeGetMap(dynamic response) {
    try {
      if (response == null) return {};
      
      if (response is Map) {
        if (response.containsKey('data') && response['data'] is Map) {
          return Map<String, dynamic>.from(response['data']);
        }
        return Map<String, dynamic>.from(response);
      }
      
      return {};
    } catch (e) {
      print('❌ Error parsing map response: $e');
      return {};
    }
  }

  /// Safely execute API call with error handling
  static Future<T?> safeApiCall<T>(
    Future<T> Function() apiCall, {
    T? defaultValue,
    bool showError = true,
    String? errorMessage,
  }) async {
    try {
      return await apiCall();
    } catch (e) {
      final errorMsg = errorMessage ?? 'Failed to load data';
      print('❌ API Error: $e');
      
      if (showError && Get.context != null) {
        Get.snackbar(
          'Error',
          errorMsg,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: NeonTheme.error.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      
      return defaultValue;
    }
  }

  /// Handle API response with fallback
  static dynamic handleResponse(dynamic response, {dynamic fallback}) {
    if (response == null) return fallback;
    return response;
  }
}

