import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/notification_service.dart';

class NotificationDeeplinkDebugPage extends StatefulWidget {
  const NotificationDeeplinkDebugPage({super.key});

  @override
  State<NotificationDeeplinkDebugPage> createState() => _NotificationDeeplinkDebugPageState();
}

class _NotificationDeeplinkDebugPageState extends State<NotificationDeeplinkDebugPage> {
  // final NotificationService _notificationService = NotificationService();
  String? _lastDeepLink;

  final List<Map<String, dynamic>> _testNotifications = [
    {
      'title': 'Payment Reminder',
      'body': 'Your membership payment is due in 3 days',
      'route': '/billing-invoices',
      'icon': Icons.payment,
      'color': Colors.orange,
    },
    {
      'title': 'New Diet Plan',
      'body': 'Your nutritionist has updated your diet plan',
      'route': '/diet-plan',
      'icon': Icons.restaurant_menu,
      'color': Colors.green,
    },
    {
      'title': 'PT Session Reminder',
      'body': 'Your session with John starts in 1 hour',
      'route': '/training-plan',
      'icon': Icons.fitness_center,
      'color': Colors.red,
    },
    {
      'title': 'Booking Confirmed',
      'body': 'Your massage booking for tomorrow is confirmed',
      'route': '/my-bookings',
      'icon': Icons.spa,
      'color': Colors.purple,
    },
    {
      'title': 'Welcome to TheXL',
      'body': 'Your membership is now active!',
      'route': '/member-dashboard',
      'icon': Icons.celebration,
      'color': Colors.blue,
    },
    {
      'title': 'Freeze Request Approved',
      'body': 'Your membership freeze has been approved',
      'route': '/settings',
      'icon': Icons.check_circle,
      'color': Colors.teal,
    },
  ];

  @override
  void initState() {
    super.initState();
    NotificationService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Deep Link Debug'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: _showHelp,
            tooltip: 'Help',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.w),
        children: [
          // Status Card
          Card(
            color: AppTheme.primary.withValues(alpha: 0.1),
            child: Padding(
              padding: const EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.notifications_active, color: AppTheme.primary, size: 28.sp),
                      SizedBox(width: 12.w),
                      Text(
                        'Deep Link Testing',
                        style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12.h),
                  const Text('Test notification deep links by tapping on any notification below.'),
                  if (_lastDeepLink != null) ...[
                    const SizedBox(height: 12.h),
                    Container(
                      padding: const EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.link, size: 16.sp, color: Colors.green),
                          const SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              'Last triggered: $_lastDeepLink',
                              style: const TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 20.h),

          const Text(
            'Test Notifications',
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12.h),

          // Test Notification Cards
          ..._testNotifications.map((notification) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: (notification['color'] as Color).withValues(alpha: 0.2),
                  child: Icon(notification['icon'] as IconData, color: notification['color'] as Color),
                ),
                title: Text(
                  notification['title'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4.h),
                    Text(notification['body']),
                    const SizedBox(height: 4.h),
                    Text(
                      'Route: ${notification['route']}',
                      style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
                    ),
                  ],
                ),
                trailing: ElevatedButton(
                  onPressed: () => _sendTestNotification(notification),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  ),
                  child: const Text('Send'),
                ),
              ),
            );
          }),

          const SizedBox(height: 20.h),

          // Custom Notification Tester
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Custom Notification',
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12.h),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                    controller: TextEditingController(text: 'Test Notification'),
                  ),
                  const SizedBox(height: 12.h),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Body',
                      border: OutlineInputBorder(),
                    ),
                    controller: TextEditingController(text: 'This is a test'),
                  ),
                  const SizedBox(height: 12.h),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Deep Link Route',
                      border: OutlineInputBorder(),
                      hintText: '/member-dashboard',
                    ),
                    controller: TextEditingController(text: '/member-dashboard'),
                  ),
                  const SizedBox(height: 16.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _sendCustomNotification,
                      icon: const Icon(Icons.send),
                      label: const Text('Send Custom Notification'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.secondary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(14.w),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20.h),

          // Deep Link Routes Reference
          Card(
            child: ExpansionTile(
              leading: const Icon(Icons.route, color: AppTheme.primary),
              title: const Text('Available Deep Link Routes', style: TextStyle(fontWeight: FontWeight.w600)),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRouteItem('/member-dashboard', 'Member Dashboard'),
                      _buildRouteItem('/billing-invoices', 'Billing & Invoices'),
                      _buildRouteItem('/diet-plan', 'Diet Plan'),
                      _buildRouteItem('/training-plan', 'Training Plan'),
                      _buildRouteItem('/my-bookings', 'My Bookings'),
                      _buildRouteItem('/qr-checkin', 'QR Check-in'),
                      _buildRouteItem('/settings', 'Settings'),
                      _buildRouteItem('/help-center', 'Help Center'),
                      _buildRouteItem('/attendance-follow-up', 'Attendance Follow-up'),
                      _buildRouteItem('/enquiry-management', 'Enquiry Management'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20.h),

          // Scheduled Notification Test
          Card(
            child: ListTile(
              leading: const Icon(Icons.schedule, color: AppTheme.primary),
              title: const Text('Schedule Test Notification', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Send a notification in 5 seconds'),
              trailing: ElevatedButton(
                onPressed: _scheduleTestNotification,
                child: const Text('Schedule'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteItem(String route, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.chevron_right, size: 16.sp, color: Colors.grey),
          const SizedBox(width: 8.w),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black87),
                children: [
                  TextSpan(
                    text: route,
                    style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: ' - $description',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _sendTestNotification(Map<String, dynamic> notification) async {
    await NotificationService.showNotification(
      id: DateTime.now().millisecondsSinceEpoch,
      title: notification['title'],
      body: notification['body'],
      payload: notification['route'],
    );

    setState(() => _lastDeepLink = notification['route']);
    
    Get.snackbar(
      'Notification Sent',
      'Tap the notification to test deep link to ${notification['route']}',
      duration: const Duration(seconds: 3),
    );

    // Simulate deep link navigation after a delay
    Future.delayed(const Duration(seconds: 1), () {
      Get.snackbar(
        'Deep Link Triggered',
        'Would navigate to: ${notification['route']}',
        backgroundColor: Colors.green.withValues(alpha: 0.2),
      );
    });
  }

  void _sendCustomNotification() {
    Get.snackbar('Sent', 'Custom notification sent');
  }

  void _scheduleTestNotification() async {
    final scheduledTime = DateTime.now().add(const Duration(seconds: 5));
    await NotificationService.scheduleNotification(
      id: DateTime.now().millisecondsSinceEpoch,
      title: 'Scheduled Test',
      body: 'This notification was scheduled 5 seconds ago',
      scheduledTime: scheduledTime,
      payload: '/member-dashboard',
    );
    
    Get.snackbar(
      'Scheduled',
      'Notification will appear in 5 seconds',
      duration: const Duration(seconds: 3),
    );
  }

  void _showHelp() {
    Get.dialog(
      AlertDialog(
        title: const Text('Deep Link Help'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('How it works:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8.h),
              Text('1. Send a test notification\n2. Tap the notification\n3. App navigates to the specified route'),
              SizedBox(height: 16.h),
              Text('Routes:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8.h),
              Text('Use the route reference below to see all available deep link destinations.'),
              SizedBox(height: 16.h),
              Text('Payload:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8.h),
              Text('The payload field contains the route path. You can also pass additional data like member IDs.'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }
}
