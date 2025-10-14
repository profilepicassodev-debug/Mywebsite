import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class SPIVIService {
  // SPIVI app package names for different platforms
  static const String _androidPackageName = 'com.spivi.spivi';
  static const String _iosBundleId = 'com.spivi.spivi';
  
  // SPIVI app store URLs
  static const String _androidStoreUrl = 'https://play.google.com/store/apps/details?id=com.spivi.spivi';
  static const String _iosStoreUrl = 'https://apps.apple.com/app/spivi/id1234567890'; // Replace with actual ID

  /// Launch SPIVI app using deep linking
  static Future<bool> launchSPIVIApp({
    String? memberId,
    String? sessionId,
    Map<String, String>? additionalParams,
  }) async {
    try {
      // Build deep link URL with parameters
      String deepLinkUrl = 'spivi://open';
      
      if (memberId != null || sessionId != null || additionalParams != null) {
        final List<String> params = [];
        
        if (memberId != null) {
          params.add('memberId=$memberId');
        }
        
        if (sessionId != null) {
          params.add('sessionId=$sessionId');
        }
        
        if (additionalParams != null) {
          additionalParams.forEach((key, value) {
            params.add('$key=$value');
          });
        }
        
        deepLinkUrl += '?${params.join('&')}';
      }

      final Uri uri = Uri.parse(deepLinkUrl);
      
      // Try to launch the SPIVI app
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // If SPIVI app is not installed, redirect to app store
        return await _redirectToAppStore();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error launching SPIVI app: $e');
      }
      return false;
    }
  }

  /// Redirect to app store if SPIVI app is not installed
  static Future<bool> _redirectToAppStore() async {
    try {
      String storeUrl;
      
      // Determine platform and use appropriate store URL
      if (defaultTargetPlatform == TargetPlatform.android) {
        storeUrl = _androidStoreUrl;
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        storeUrl = _iosStoreUrl;
      } else {
        // For web or other platforms, use Android store as default
        storeUrl = _androidStoreUrl;
      }

      final Uri uri = Uri.parse(storeUrl);
      
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Could not launch app store');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error redirecting to app store: $e');
      }
      return false;
    }
  }

  /// Check if SPIVI app is installed
  static Future<bool> isSPIVIInstalled() async {
    try {
      final Uri uri = Uri.parse('spivi://check');
      return await canLaunchUrl(uri);
    } catch (e) {
      return false;
    }
  }

  /// Launch SPIVI with member profile
  static Future<bool> launchWithMemberProfile({
    required String memberId,
    required String memberName,
    String? membershipType,
  }) async {
    return await launchSPIVIApp(
      memberId: memberId,
      additionalParams: {
        'memberName': memberName,
        if (membershipType != null) 'membershipType': membershipType,
        'source': 'thexl_gym',
      },
    );
  }

  /// Launch SPIVI with workout session
  static Future<bool> launchWithWorkoutSession({
    required String memberId,
    required String sessionType,
    String? trainerName,
    int? duration,
  }) async {
    return await launchSPIVIApp(
      memberId: memberId,
      additionalParams: {
        'sessionType': sessionType,
        if (trainerName != null) 'trainerName': trainerName,
        if (duration != null) 'duration': duration.toString(),
        'source': 'thexl_gym',
      },
    );
  }

  /// Launch SPIVI with cycling session
  static Future<bool> launchCyclingSession({
    required String memberId,
    required String memberName,
    String? workoutPlan,
    int? targetDuration,
  }) async {
    return await launchSPIVIApp(
      memberId: memberId,
      additionalParams: {
        'memberName': memberName,
        'sessionType': 'cycling',
        if (workoutPlan != null) 'workoutPlan': workoutPlan,
        if (targetDuration != null) 'targetDuration': targetDuration.toString(),
        'source': 'thexl_gym',
      },
    );
  }

  /// Launch SPIVI with performance tracking
  static Future<bool> launchPerformanceTracking({
    required String memberId,
    required String memberName,
    Map<String, dynamic>? previousStats,
  }) async {
    Map<String, String> params = {
      'memberName': memberName,
      'trackingType': 'performance',
      'source': 'thexl_gym',
    };

    if (previousStats != null) {
      previousStats.forEach((key, value) {
        params['prev_$key'] = value.toString();
      });
    }

    return await launchSPIVIApp(
      memberId: memberId,
      additionalParams: params,
    );
  }

  /// Get SPIVI app information
  static Map<String, String> getSPIVIInfo() {
    return {
      'name': 'SPIVI',
      'description': 'Track your cycling stats, performance, and more!',
      'androidPackage': _androidPackageName,
      'iosBundleId': _iosBundleId,
      'androidStoreUrl': _androidStoreUrl,
      'iosStoreUrl': _iosStoreUrl,
    };
  }

  /// Copy SPIVI app store URL to clipboard
  static Future<void> copyStoreUrl() async {
    String storeUrl;
    
    if (defaultTargetPlatform == TargetPlatform.android) {
      storeUrl = _androidStoreUrl;
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      storeUrl = _iosStoreUrl;
    } else {
      storeUrl = _androidStoreUrl;
    }

    await Clipboard.setData(ClipboardData(text: storeUrl));
  }

  /// Show SPIVI integration dialog
  static Future<bool> showSPIVIIntegrationDialog({
    required String memberName,
    required String memberId,
  }) async {
    // This would typically show a dialog asking if the user wants to open SPIVI
    // For now, we'll directly launch the app
    return await launchWithMemberProfile(
      memberId: memberId,
      memberName: memberName,
    );
  }

  /// Get SPIVI deep link URL for sharing
  static String getSPIVIDeepLinkUrl({
    String? memberId,
    String? sessionId,
    Map<String, String>? additionalParams,
  }) {
    String deepLinkUrl = 'spivi://open';
    
    if (memberId != null || sessionId != null || additionalParams != null) {
      final List<String> params = [];
      
      if (memberId != null) {
        params.add('memberId=$memberId');
      }
      
      if (sessionId != null) {
        params.add('sessionId=$sessionId');
      }
      
      if (additionalParams != null) {
        additionalParams.forEach((key, value) {
          params.add('$key=$value');
        });
      }
      
      deepLinkUrl += '?${params.join('&')}';
    }
    
    return deepLinkUrl;
  }

  /// Validate SPIVI parameters
  static bool validateSPIVIParameters(Map<String, String> params) {
    // Add validation logic for SPIVI parameters
    final requiredParams = ['memberId'];
    
    for (String param in requiredParams) {
      if (!params.containsKey(param) || params[param]!.isEmpty) {
        return false;
      }
    }
    
    return true;
  }

  /// Get SPIVI session statistics (mock implementation)
  static Map<String, dynamic> getMockSessionStats() {
    return {
      'distance': 15.5, // km
      'duration': 45, // minutes
      'calories': 320,
      'averageSpeed': 20.7, // km/h
      'maxSpeed': 35.2, // km/h
      'heartRate': {
        'average': 145,
        'max': 180,
        'zones': {
          'zone1': 15, // minutes
          'zone2': 20,
          'zone3': 10,
        },
      },
      'power': {
        'average': 180, // watts
        'max': 350,
        'normalized': 195,
      },
      'elevation': {
        'gain': 250, // meters
        'loss': 180,
      },
    };
  }
}
