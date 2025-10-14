import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Service to handle deep links from notifications and external sources
class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  /// Initialize deep link handling
  void initialize() {
    debugPrint('DeepLinkService initialized');
  }

  /// Handle a deep link by navigating to the specified route
  Future<void> handleDeepLink(String? link) async {
    if (link == null || link.isEmpty) {
      debugPrint('DeepLink: No link provided');
      return;
    }

    debugPrint('DeepLink: Handling $link');

    try {
      // Parse the link
      final uri = Uri.parse(link);
      final route = uri.path;
      final queryParams = uri.queryParameters;

      debugPrint('DeepLink: Route=$route, Params=$queryParams');

      // Navigate to the route
      if (route.isNotEmpty) {
        await Get.toNamed(route, arguments: queryParams);
      }
    } catch (e) {
      debugPrint('DeepLink: Error handling link - $e');
    }
  }

  /// Generate a deep link for a route
  String generateDeepLink(String route, {Map<String, String>? params}) {
    final uri = Uri(path: route, queryParameters: params);
    return uri.toString();
  }

  /// Handle notification tap with payload
  Future<void> handleNotificationPayload(String? payload) async {
    if (payload == null) return;
    
    debugPrint('DeepLink: Handling notification payload: $payload');
    
    // The payload could be:
    // 1. A simple route: "/member-dashboard"
    // 2. A route with params: "/diet-plan?id=123"
    // 3. A JSON string with route and data
    
    await handleDeepLink(payload);
  }
}

