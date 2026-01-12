import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class PlanNotificationsPage extends StatefulWidget {
  const PlanNotificationsPage({super.key});

  @override
  State<PlanNotificationsPage> createState() => _PlanNotificationsPageState();
}

class _PlanNotificationsPageState extends State<PlanNotificationsPage> {
  final apiService = api.ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _notifications = [];
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    setState(() => _loading = true);
    try {
      final response = await apiService.get('/nutrition/plan-notifications');
      final data = apiService.handleResponse(response);
      List<Map<String, dynamic>> notificationsList = [];
      if (data is Map<String, dynamic>) {
        final notificationsData = data['data'];
        if (notificationsData is List) {
          notificationsList = (notificationsData as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _notifications = notificationsList;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch notifications');
      setState(() => _loading = false);
    }
  }

  Future<void> _sendNotification() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final response = await apiService.post(
        '/nutrition/plan-notifications',
        body: {
          'member_id': _memberIdController.text,
          'message': _messageController.text,
        },
      );

      final result = apiService.handleResponse(response);
      if (result['success'] != false) {
        Get.snackbar('Success', 'Notification sent');
        setState(() {
          _showForm = false;
          _memberIdController.clear();
          _messageController.clear();
        });
        _fetchNotifications();
      } else {
        Get.snackbar('Error', 'Failed to send notification');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to send notification');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Close Form' : 'New Notification',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchNotifications,
                color: NeonTheme.neonGreen,
                backgroundColor: NeonTheme.bgCard,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Aesthetic Header - Full Width (Member Design System Style)
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonBlue.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.notifications_rounded,
                                color: NeonTheme.neonBlue,
                                size: 28.sp,
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'PLAN NOTIFICATIONS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage plan notifications',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Form Section
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonBlue,
                            enableGlow: true,
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Send Notification',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  TextFormField(
                                    controller: _memberIdController,
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    decoration: InputDecoration(
                                      labelText: 'Member ID *',
                                      hintText: 'Enter member ID',
                                      prefixIcon: Icon(Icons.person_rounded, size: 20.sp),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter member ID';
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 16.h),
                                  TextFormField(
                                    controller: _messageController,
                                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                    maxLines: 4,
                                    decoration: InputDecoration(
                                      labelText: 'Message *',
                                      hintText: 'Enter notification message',
                                      prefixIcon: Icon(Icons.message_rounded, size: 20.sp),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter message';
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 20.h),
                                  ElevatedButton(
                                    onPressed: _sendNotification,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: NeonTheme.neonGreen,
                                      foregroundColor: Colors.black,
                                      padding: EdgeInsets.symmetric(vertical: 16.h),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    child: Text('Send', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    // Notifications List
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final notification = _notifications[index];
                          return Padding(
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                            child: PremiumListCard(
                              title: notification['member_name'] ?? 'Unknown',
                              subtitle: notification['message'] ?? notification['created_at'] ?? 'N/A',
                              leadingIcon: Icons.notifications_rounded,
                              accentColor: NeonTheme.neonBlue,
                              padding: EdgeInsets.all(20.w),
                            ),
                          );
                        },
                        childCount: _notifications.length,
                      ),
                    ),
                    // Bottom padding for FAB
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    final status = notification['status'] ?? 'sent';
    final statusColor = status == 'sent' ? NeonTheme.neonGreen : NeonTheme.neonYellow;
    
    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: NeonTheme.modernCard(accentColor: statusColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: NeonTheme.iconContainer(NeonTheme.neonBlue),
                child: Icon(Icons.notifications_rounded, color: NeonTheme.neonBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification['member_name'] ?? 'Unknown Member',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'ID: ${notification['member_id'] ?? 'N/A'}',
                      style: TextStyle(
                        color: NeonTheme.textSecondary,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(status.toUpperCase(), style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold)),
                backgroundColor: statusColor.withOpacity(0.2),
                labelStyle: TextStyle(color: statusColor),
                side: BorderSide(color: statusColor.withOpacity(0.5)),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Text(
            notification['message'] ?? '',
            style: TextStyle(
              fontSize: 14.sp,
              color: NeonTheme.textSecondary,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'Sent: ${notification['sent_at'] != null ? DateFormat('dd MMM yyyy HH:mm').format(DateTime.parse(notification['sent_at'])) : 'N/A'}',
            style: TextStyle(
              color: NeonTheme.textSecondary,
              fontSize: 11.sp,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _memberIdController.dispose();
    _messageController.dispose();
    super.dispose();
  }
}

