import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/error/exceptions.dart';
import '../models/notification_model.dart';

class NotificationRepositoryImpl {
  final ApiClient apiClient;

  NotificationRepositoryImpl({required this.apiClient});

  /// Get notifications list
  Future<List<NotificationModel>> getNotifications({
    bool unreadOnly = false,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final response = await apiClient.get(
        '/notifications/v2/list',
        queryParameters: {
          'unread_only': unreadOnly,
          'limit': limit,
          'offset': offset,
        },
      );

      if (response.data['ok'] == true) {
        final notifications = (response.data['notifications'] as List)
            .map((json) => NotificationModel.fromJson(json))
            .toList();
        return notifications;
      } else {
        throw ServerException('Failed to fetch notifications');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get unread notification count
  Future<NotificationCount> getUnreadCount() async {
    try {
      final response = await apiClient.get('/notifications/v2/unread-count');

      if (response.data['ok'] == true) {
        return NotificationCount(
          unreadCount: response.data['unread_count'] ?? 0,
          criticalCount: response.data['critical_count'] ?? 0,
          highCount: response.data['high_count'] ?? 0,
        );
      } else {
        throw ServerException('Failed to fetch unread count');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      final response = await apiClient.patch(
        '/notifications/v2/$notificationId/read',
      );

      if (response.data['ok'] != true) {
        throw ServerException('Failed to mark notification as read');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Dismiss notification
  Future<void> dismissNotification(String notificationId) async {
    try {
      final response = await apiClient.patch(
        '/notifications/v2/$notificationId/dismiss',
      );

      if (response.data['ok'] != true) {
        throw ServerException('Failed to dismiss notification');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      final response = await apiClient.post('/notifications/v2/mark-all-read');

      if (response.data['ok'] != true) {
        throw ServerException('Failed to mark all as read');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      final response = await apiClient.delete(
        '/notifications/v2/$notificationId',
      );

      if (response.data['ok'] != true) {
        throw ServerException('Failed to delete notification');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get notification preferences
  Future<Map<String, dynamic>> getPreferences({String? notificationTypeCode}) async {
    try {
      final response = await apiClient.get(
        '/notifications/v2/preferences',
        queryParameters: notificationTypeCode != null
            ? {'notification_type_code': notificationTypeCode}
            : null,
      );

      if (response.data['ok'] == true) {
        return response.data['preferences'];
      } else {
        throw ServerException('Failed to fetch preferences');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Update notification preferences
  Future<void> updatePreferences({
    required String notificationTypeCode,
    required bool enabled,
    List<String>? channels,
    String? frequency,
  }) async {
    try {
      final response = await apiClient.post(
        '/notifications/v2/preferences',
        data: {
          'notification_type_code': notificationTypeCode,
          'enabled': enabled,
          if (channels != null) 'channels': channels,
          if (frequency != null) 'frequency': frequency,
        },
      );

      if (response.data['ok'] != true) {
        throw ServerException('Failed to update preferences');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    }
  }

  /// Get notification types (for preferences)
  Future<List<Map<String, dynamic>>> getNotificationTypes() async {
    try {
      // This would need a backend endpoint, for now return empty
      // TODO: Add endpoint to get all notification types
      return [];
    } catch (e) {
      throw ServerException('Failed to fetch notification types');
    }
  }
}
