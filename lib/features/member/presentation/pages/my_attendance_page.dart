import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
// Removed lucide_icons - using Material Icons instead
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class MyAttendancePage extends StatefulWidget {
  const MyAttendancePage({super.key});

  @override
  State<MyAttendancePage> createState() => _MyAttendancePageState();
}

class _MyAttendancePageState extends State<MyAttendancePage> {
  final RxList<dynamic> _attendance = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final RxInt _totalCheckIns = 0.obs;
  final RxInt _thisMonthCheckIns = 0.obs;
  final RxInt _currentStreak = 0.obs;

  @override
  void initState() {
    super.initState();
    _fetchAttendance();
  }

  Future<void> _fetchAttendance() async {
    _isLoading.value = true;
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      
      if (memberId == null) {
        Get.snackbar('Error', 'Member ID not found');
        return;
      }

      final response = await api.attendanceApi.getAll(
        params: {'member_id': memberId},
      );
      
      List<dynamic> attendanceList = [];
      if (response is List) {
        attendanceList = response;
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            attendanceList = data as List;
          }
        } catch (e) {
          attendanceList = [];
        }
      }
      _attendance.value = attendanceList;
      
      // Calculate stats
      _totalCheckIns.value = attendanceList.length;
      
      final now = DateTime.now();
      final thisMonth = attendanceList.where((a) {
        final date = a['check_in'] ?? a['created_at'];
        if (date == null) return false;
        try {
          final checkInDate = DateTime.parse(date.toString());
          return checkInDate.year == now.year && checkInDate.month == now.month;
        } catch (e) {
          return false;
        }
      }).length;
      _thisMonthCheckIns.value = thisMonth;
      
      // Calculate current streak
      int streak = 0;
      DateTime? lastDate;
      for (var record in attendanceList.reversed) {
        final date = record['check_in'] ?? record['created_at'];
        if (date == null) continue;
        try {
          final checkInDate = DateTime.parse(date.toString());
          final checkInDateOnly = DateTime(checkInDate.year, checkInDate.month, checkInDate.day);
          
          if (lastDate == null) {
            lastDate = checkInDateOnly;
            streak = 1;
          } else {
            final daysDiff = lastDate.difference(checkInDateOnly).inDays;
            if (daysDiff == 1) {
              streak++;
              lastDate = checkInDateOnly;
            } else if (daysDiff > 1) {
              break;
            }
          }
        } catch (e) {
          continue;
        }
      }
      _currentStreak.value = streak;
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch attendance: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'My Attendance',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: [
          IconButton(
            onPressed: _fetchAttendance,
            icon: Icon(Icons.refresh, size: 24.sp),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats Cards
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Total Check-ins',
                      value: '${_totalCheckIns.value}',
                      icon: Icons.login,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: StatCard(
                      title: 'This Month',
                      value: '${_thisMonthCheckIns.value}',
                      icon: Icons.calendar_today,
                      color: AppTheme.success,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              GlassCard.strong(
                padding: EdgeInsets.all(20.w),
                child: Row(
                  children: [
                    Icon(Icons.local_fire_department, size: 32.sp, color: AppTheme.warning),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current Streak',
                            style: AppTheme.bodyMedium.copyWith(color: AppTheme.darkGray),
                          ),
                          Text(
                            '${_currentStreak.value} days',
                            style: AppTheme.headlineSmall.copyWith(
                              fontWeight: FontWeight.w900,
                              fontSize: 24.sp,
                              color: AppTheme.warning,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),

              // Attendance History
              Text(
                'Attendance History',
                style: AppTheme.titleLarge.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 20.sp,
                ),
              ),
              SizedBox(height: 16.h),

              if (_attendance.isEmpty)
                GlassCard.strong(
                  padding: EdgeInsets.all(40.w),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.calendar_today_rounded, size: 48.sp, color: AppTheme.mediumGray),
                        SizedBox(height: 16.h),
                        Text(
                          'No attendance records found',
                          style: AppTheme.bodyLarge.copyWith(color: AppTheme.darkGray),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _attendance.length,
                  itemBuilder: (context, index) {
                    final record = _attendance[index];
                    return _buildAttendanceCard(record);
                  },
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildAttendanceCard(Map<String, dynamic> record) {
    final checkIn = record['check_in'] ?? record['created_at'];
    final checkOut = record['check_out'];
    
    String formatTime(dynamic time) {
      if (time == null) return 'N/A';
      try {
        return DateFormat('MMM dd, yyyy • HH:mm').format(DateTime.parse(time.toString()));
      } catch (e) {
        return time.toString();
      }
    }

    final checkInDate = checkIn != null ? DateTime.parse(checkIn.toString()) : null;
    final checkOutDate = checkOut != null ? DateTime.parse(checkOut.toString()) : null;
    final duration = checkInDate != null && checkOutDate != null
        ? checkOutDate.difference(checkInDate).inHours
        : null;

    return GlassCard.strong(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: AppTheme.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Icon(Icons.fingerprint, color: AppTheme.success, size: 24.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatTime(checkIn),
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                if (checkOut != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    'Out: ${formatTime(checkOut)}',
                    style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray),
                  ),
                  if (duration != null)
                    Text(
                      'Duration: ${duration}h',
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                    ),
                ] else
                  Text(
                    'Checked in',
                    style: AppTheme.bodySmall.copyWith(color: AppTheme.warning),
                  ),
              ],
            ),
          ),
          GlassBadge(
            label: checkOut != null ? 'OUT' : 'IN',
            variant: checkOut != null ? BadgeVariant.success : BadgeVariant.warning,
          ),
        ],
      ),
    );
  }
}

