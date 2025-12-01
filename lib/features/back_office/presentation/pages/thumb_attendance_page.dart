import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import 'dart:convert';

class ThumbAttendancePage extends StatefulWidget {
  const ThumbAttendancePage({super.key});

  @override
  State<ThumbAttendancePage> createState() => _ThumbAttendancePageState();
}

class _ThumbAttendancePageState extends State<ThumbAttendancePage> {
  final ApiService _apiService = ApiService();
  List<dynamic> _attendanceRecords = [];
  bool _isLoading = false;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetchAttendance();
  }

  Future<void> _fetchAttendance() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.get('/back_office/thumb_attendance');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _attendanceRecords = data is List ? data : (data['data'] ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch attendance');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _markAttendance(String memberId) async {
    try {
      final response = await _apiService.post(
        '/back_office/thumb_attendance',
        {
          'member_id': memberId,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Attendance marked successfully');
        _fetchAttendance();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to mark attendance');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Thumb Attendance',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.pureBlack),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_today, color: AppTheme.primaryBlue),
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (date != null) {
                setState(() => _selectedDate = date);
                _fetchAttendance();
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : RefreshIndicator(
              onRefresh: _fetchAttendance,
              color: AppTheme.primaryBlue,
              child: _attendanceRecords.isEmpty
                  ? Center(
                      child: GlassCard.strong(
                        padding: EdgeInsets.all(40.w),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.fingerprint_outlined, size: 64.sp, color: AppTheme.mediumGray),
                            SizedBox(height: 16.h),
                            Text(
                              'No attendance records found',
                              style: AppTheme.titleMedium.copyWith(
                                color: AppTheme.darkGray,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(16.w),
                      itemCount: _attendanceRecords.length,
                      itemBuilder: (context, index) {
                        return _buildAttendanceCard(_attendanceRecords[index]);
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => GlassCard.strong(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.fingerprint, size: 80.sp, color: AppTheme.primaryBlue),
                  SizedBox(height: 16.h),
                  Text(
                    'Place finger on scanner...',
                    style: AppTheme.titleMedium.copyWith(
                      color: AppTheme.darkGray,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  GlassButton.secondary(
                    label: 'Cancel',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          );
        },
        backgroundColor: AppTheme.primaryBlue,
        icon: Icon(Icons.fingerprint, color: AppTheme.pureWhite),
        label: Text(
          'Scan',
          style: AppTheme.titleMedium.copyWith(
            color: AppTheme.pureWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceCard(Map<String, dynamic> record) {
    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.success.withValues(alpha: 0.3),
                  AppTheme.success.withValues(alpha: 0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.fingerprint, color: AppTheme.success, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record['member_name'] ?? 'Unknown',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Time: ${record['timestamp'] ?? ''}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Member ID: ${record['member_id'] ?? ''}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          GlassBadge(
            label: 'Present',
            variant: BadgeVariant.success,
          ),
        ],
      ),
    );
  }
}
