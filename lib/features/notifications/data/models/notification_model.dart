import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

@freezed
class NotificationModel with _$NotificationModel {
  const NotificationModel._();

  const factory NotificationModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required String title,
    required String message,
    @JsonKey(name: 'notification_type_code') required String notificationTypeCode,
    required String priority,
    @JsonKey(name: 'action_url') String? actionUrl,
    @JsonKey(name: 'action_label') String? actionLabel,
    Map<String, dynamic>? metadata,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'read_at') DateTime? readAt,
    @JsonKey(name: 'dismissed_at') DateTime? dismissedAt,
    @JsonKey(name: 'expires_at') DateTime? expiresAt,
    @JsonKey(name: 'sent_via') List<String>? sentVia,
    @JsonKey(name: 'delivery_status') Map<String, dynamic>? deliveryStatus,
    @JsonKey(name: 'notification_types') NotificationTypeInfo? typeInfo,
  }) = _NotificationModel;

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);

  // Computed properties
  bool get isRead => readAt != null;
  bool get isDismissed => dismissedAt != null;
  bool get isUnread => !isRead && !isDismissed;
  bool get isExpired => expiresAt != null && expiresAt!.isBefore(DateTime.now());
  bool get isCritical => priority == 'critical';
  bool get isHigh => priority == 'high';
  
  String get priorityLabel {
    switch (priority) {
      case 'critical':
        return 'Critical';
      case 'high':
        return 'High';
      case 'medium':
        return 'Medium';
      case 'low':
        return 'Low';
      default:
        return 'Normal';
    }
  }
  
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inDays > 7) {
      return '${(difference.inDays / 7).floor()}w ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}

@freezed
class NotificationTypeInfo with _$NotificationTypeInfo {
  const factory NotificationTypeInfo({
    required String name,
    String? icon,
    String? color,
  }) = _NotificationTypeInfo;

  factory NotificationTypeInfo.fromJson(Map<String, dynamic> json) =>
      _$NotificationTypeInfoFromJson(json);
}

@freezed
class NotificationPreferences with _$NotificationPreferences {
  const factory NotificationPreferences({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'notification_type_code') required String notificationTypeCode,
    required bool enabled,
    required List<String> channels,
    required String frequency,
    @JsonKey(name: 'quiet_hours_start') String? quietHoursStart,
    @JsonKey(name: 'quiet_hours_end') String? quietHoursEnd,
  }) = _NotificationPreferences;

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) =>
      _$NotificationPreferencesFromJson(json);
}

@freezed
class NotificationCount with _$NotificationCount {
  const factory NotificationCount({
    @JsonKey(name: 'unread_count') required int unreadCount,
    @JsonKey(name: 'critical_count') required int criticalCount,
    @JsonKey(name: 'high_count') required int highCount,
  }) = _NotificationCount;

  factory NotificationCount.fromJson(Map<String, dynamic> json) =>
      _$NotificationCountFromJson(json);
}
