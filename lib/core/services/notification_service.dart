import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'deeplink_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  /// Initialize the notification service
  static Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone
    tz.initializeTimeZones();

    // Android initialization settings
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  /// Handle notification tap
  static void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap based on payload
    final String? payload = response.payload;
    if (payload != null) {
      // Navigate to specific screen based on payload
      debugPrint('Notification tapped with payload: $payload');
      
      // Import deep link service and handle navigation
      try {
        final deepLinkService = DeepLinkService();
        deepLinkService.handleNotificationPayload(payload);
      } catch (e) {
        debugPrint('Error handling notification tap: $e');
      }
    }
  }

  /// Show immediate notification
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_initialized) await initialize();

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'thexl_gym_channel',
      'TheXL Gym Notifications',
      channelDescription: 'Notifications for TheXL Gym app',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      id,
      title,
      body,
      details,
      payload: payload,
    );
  }

  /// Schedule a notification
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    if (!_initialized) await initialize();

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'thexl_gym_scheduled',
      'TheXL Gym Scheduled',
      channelDescription: 'Scheduled notifications for TheXL Gym app',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      details,
      payload: payload,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Schedule recurring notification
  static Future<void> scheduleRecurringNotification({
    required int id,
    required String title,
    required String body,
    required TimeOfDay time,
    required List<int> daysOfWeek, // 1 = Monday, 7 = Sunday
    String? payload,
  }) async {
    if (!_initialized) await initialize();

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'thexl_gym_recurring',
      'TheXL Gym Recurring',
      channelDescription: 'Recurring notifications for TheXL Gym app',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    for (int dayOfWeek in daysOfWeek) {
      final tz.TZDateTime scheduledDate = _nextInstanceOfTime(time, dayOfWeek);
      await _notifications.zonedSchedule(
        id + dayOfWeek, // Unique ID for each day
        title,
        body,
        scheduledDate,
        details,
        payload: payload,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  /// Cancel a specific notification
  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Get pending notifications
  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  // Helper method to get next instance of time for a specific day of week
  static tz.TZDateTime _nextInstanceOfTime(TimeOfDay time, int dayOfWeek) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    // Find the next occurrence of the specified day of week
    while (scheduledDate.weekday != dayOfWeek || scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  // Predefined notification methods for common use cases

  /// Send welcome notification to new member
  static Future<void> sendWelcomeNotification({
    required String memberName,
    required String membershipType,
  }) async {
    await showNotification(
      id: 1,
      title: '🎉 Welcome to TheXL Gym!',
      body: 'Hi $memberName! Your $membershipType membership is now active.',
      payload: 'welcome',
    );
  }

  /// Send membership expiry reminder
  static Future<void> sendExpiryReminder({
    required String memberName,
    required int daysLeft,
  }) async {
    String urgency = daysLeft <= 1 ? '🚨 URGENT' : daysLeft <= 3 ? '⚠️ REMINDER' : '📅 REMINDER';
    
    await showNotification(
      id: 2,
      title: '$urgency: Membership Expiring Soon',
      body: 'Hi $memberName! Your membership expires in $daysLeft days. Renew now!',
      payload: 'expiry_reminder',
    );
  }

  /// Send diet plan notification
  static Future<void> sendDietPlanNotification({
    required String memberName,
    required String nutritionistName,
  }) async {
    await showNotification(
      id: 3,
      title: '🍎 Your Diet Plan is Ready!',
      body: 'Hi $memberName! $nutritionistName has created your personalized diet plan.',
      payload: 'diet_plan',
    );
  }

  /// Send workout reminder
  static Future<void> sendWorkoutReminder({
    required String memberName,
    required String workoutType,
    required String trainerName,
    required String time,
  }) async {
    await showNotification(
      id: 4,
      title: '💪 Workout Reminder',
      body: 'Hi $memberName! Your $workoutType session with $trainerName is at $time.',
      payload: 'workout_reminder',
    );
  }

  /// Send follow-up notification for absent members
  static Future<void> sendFollowUpNotification({
    required String memberName,
    required int daysAbsent,
  }) async {
    await showNotification(
      id: 5,
      title: '👋 We Miss You!',
      body: 'Hi $memberName! You haven\'t been to the gym for $daysAbsent days. Come back!',
      payload: 'follow_up',
    );
  }

  /// Send referral reward notification
  static Future<void> sendReferralRewardNotification({
    required String memberName,
    required String rewardType,
  }) async {
    await showNotification(
      id: 6,
      title: '🎉 Referral Reward Earned!',
      body: 'Hi $memberName! You\'ve earned a $rewardType for your referral.',
      payload: 'referral_reward',
    );
  }

  /// Schedule daily diet follow-up reminder
  static Future<void> scheduleDietFollowUpReminder({
    required String memberName,
  }) async {
    await scheduleRecurringNotification(
      id: 100,
      title: '🍽️ Diet Plan Check-in',
      body: 'Hi $memberName! Did you follow your diet plan today? Tap to update your progress.',
      time: const TimeOfDay(hour: 19, minute: 0), // 7 PM
      daysOfWeek: [1, 2, 3, 4, 5, 6, 7], // Every day
      payload: 'diet_follow_up',
    );
  }

  /// Schedule weekly progress reminder
  static Future<void> scheduleWeeklyProgressReminder({
    required String memberName,
  }) async {
    await scheduleRecurringNotification(
      id: 200,
      title: '📊 Weekly Progress Check',
      body: 'Hi $memberName! Time to check your weekly progress and set new goals.',
      time: const TimeOfDay(hour: 9, minute: 0), // 9 AM
      daysOfWeek: [1], // Every Monday
      payload: 'weekly_progress',
    );
  }

  /// Schedule membership renewal reminders
  static Future<void> scheduleRenewalReminders({
    required String memberName,
    required DateTime expiryDate,
  }) async {
    final now = DateTime.now();
    final daysUntilExpiry = expiryDate.difference(now).inDays;

    // Schedule reminders at 3 months, 1 month, 15 days, 3 days, and 1 day before expiry
    final reminderDays = [90, 30, 15, 3, 1];
    
    for (int days in reminderDays) {
      if (daysUntilExpiry >= days) {
        final reminderDate = expiryDate.subtract(Duration(days: days));
        await scheduleNotification(
          id: 300 + days,
          title: '🔄 Membership Renewal Reminder',
          body: 'Hi $memberName! Your membership expires in $days days. Renew now!',
          scheduledTime: reminderDate,
          payload: 'renewal_reminder',
        );
      }
    }
  }
}
