import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';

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
  final RxInt _longestStreak = 0.obs;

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
        attendanceList = response.map((e) => e as Map<String, dynamic>).toList();
      } else if (response is Map) {
        final responseMap = response as Map<String, dynamic>;
        final data = responseMap['data'];
        if (data != null && data is List) {
          attendanceList = data.map((e) => e as Map<String, dynamic>).toList();
        }
      }
      _attendance.value = attendanceList;
      
      // Calculate stats
      _totalCheckIns.value = attendanceList.length;
      
      final now = DateTime.now();
      final thisMonth = attendanceList.where((a) {
        final date = a['check_in_time'] ?? a['check_in'] ?? a['created_at'];
        if (date == null) return false;
        try {
          final checkInDate = DateTime.parse(date.toString());
          return checkInDate.year == now.year && checkInDate.month == now.month;
        } catch (e) {
          return false;
        }
      }).length;
      _thisMonthCheckIns.value = thisMonth;
      
      // Calculate streaks
      _calculateStreaks(attendanceList);
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch attendance: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  void _calculateStreaks(List<dynamic> attendanceList) {
    if (attendanceList.isEmpty) {
      _currentStreak.value = 0;
      _longestStreak.value = 0;
      return;
    }

    // Sort by date descending
    final sorted = attendanceList.map((a) {
      final date = a['check_in_time'] ?? a['check_in'] ?? a['created_at'];
      return date != null ? DateTime.parse(date.toString()) : null;
    }).where((d) => d != null).toList()..sort((a, b) => b!.compareTo(a!));

    // Current streak
    int currentStreak = 0;
    DateTime? lastDate;
    for (var date in sorted) {
      if (date == null) continue;
      final dateOnly = DateTime(date.year, date.month, date.day);
      
      if (lastDate == null) {
        final today = DateTime.now();
        final todayOnly = DateTime(today.year, today.month, today.day);
        if (dateOnly == todayOnly || dateOnly == todayOnly.subtract(const Duration(days: 1))) {
          lastDate = dateOnly;
          currentStreak = 1;
        } else {
          break;
        }
      } else {
        final daysDiff = lastDate.difference(dateOnly).inDays;
        if (daysDiff == 1) {
          currentStreak++;
          lastDate = dateOnly;
        } else if (daysDiff > 1) {
          break;
        }
      }
    }
    _currentStreak.value = currentStreak;

    // Longest streak
    int longestStreak = 1;
    int tempStreak = 1;
    for (int i = 1; i < sorted.length; i++) {
      if (sorted[i] == null || sorted[i-1] == null) continue;
      final date1 = DateTime(sorted[i]!.year, sorted[i]!.month, sorted[i]!.day);
      final date2 = DateTime(sorted[i-1]!.year, sorted[i-1]!.month, sorted[i-1]!.day);
      final daysDiff = date2.difference(date1).inDays;
      if (daysDiff == 1) {
        tempStreak++;
        longestStreak = tempStreak > longestStreak ? tempStreak : longestStreak;
      } else {
        tempStreak = 1;
      }
    }
    _longestStreak.value = longestStreak;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: NeonTheme.neonGreen),
          );
        }

        return RefreshIndicator(
          onRefresh: _fetchAttendance,
          color: NeonTheme.neonGreen,
          backgroundColor: NeonTheme.bgCard,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Aesthetic Header - Full Width
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        NeonTheme.neonBlue.withOpacity(0.3),
                        NeonTheme.neonGreen.withOpacity(0.3),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonBlue.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.login_rounded,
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
                              'MY ATTENDANCE',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Track your gym visits & streaks',
                              style: NeonTheme.bodySmall.copyWith(
                                fontSize: 12.sp,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _fetchAttendance,
                        icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Stats Cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('Total Check-ins', '${_totalCheckIns.value}', Icons.login_rounded, NeonTheme.neonBlue)),
                          SizedBox(width: 12.w),
                          Expanded(child: _buildStatCard('This Month', '${_thisMonthCheckIns.value}', Icons.calendar_today_rounded, NeonTheme.neonGreen)),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('Current Streak', '${_currentStreak.value}', Icons.local_fire_department_rounded, NeonTheme.neonOrange)),
                          SizedBox(width: 12.w),
                          Expanded(child: _buildStatCard('Longest Streak', '${_longestStreak.value}', Icons.emoji_events_rounded, NeonTheme.neonYellow)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Streak Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                  child: Container(
                    padding: EdgeInsets.all(24.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [NeonTheme.neonOrange.withOpacity(0.8), NeonTheme.neonYellow.withOpacity(0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: NeonTheme.neonOrange.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 32.sp),
                        ),
                        SizedBox(width: 20.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Current Streak',
                                style: NeonTheme.bodyMedium.copyWith(
                                  fontSize: 14.sp,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                '${_currentStreak.value} days',
                                style: NeonTheme.headlineMedium.copyWith(
                                  fontSize: 28.sp,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Longest: ${_longestStreak.value} days',
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Attendance History
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Attendance History',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                          ),
                          if (_attendance.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                Get.snackbar('Info', 'Calendar view coming soon');
                              },
                              child: Text(
                                'View Calendar',
                                style: NeonTheme.labelMedium.copyWith(
                                  fontSize: 14.sp,
                                  color: NeonTheme.neonGreen,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                    ],
                  ),
                ),
              ),

              // Attendance List
              Obx(() {
                if (_attendance.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index >= _attendance.length) return null;
                      return Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: _buildAttendanceCard(_attendance[index]),
                      );
                    },
                    childCount: _attendance.length > 20 ? 20 : _attendance.length,
                  ),
                );
              }),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: NeonTheme.modernCard(
        accentColor: color,
        borderRadius: 16,
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            value,
            style: NeonTheme.headlineMedium.copyWith(
              fontSize: 24.sp,
              fontWeight: FontWeight.w900,
              color: color,
              height: 1.2,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            title,
            style: NeonTheme.bodySmall.copyWith(
              fontSize: 12.sp,
              color: NeonTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceCard(dynamic record) {
    final checkIn = record['check_in_time'] ?? record['check_in'] ?? record['created_at'];
    final checkOut = record['check_out_time'] ?? record['check_out'];
    
    final checkInDate = checkIn != null ? _parseDate(checkIn.toString()) : null;
    final checkOutDate = checkOut != null ? _parseDate(checkOut.toString()) : null;
    final duration = checkInDate != null && checkOutDate != null
        ? checkOutDate.difference(checkInDate)
        : null;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: NeonTheme.modernCard(
        borderRadius: 16,
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: NeonTheme.neonGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.fingerprint_rounded, color: NeonTheme.neonGreen, size: 24.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatDateTime(checkIn?.toString() ?? ''),
                  style: NeonTheme.titleMedium.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                if (checkOut != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    'Out: ${_formatDateTime(checkOut.toString())}',
                    style: NeonTheme.bodySmall.copyWith(
                      fontSize: 13.sp,
                      color: NeonTheme.textSecondary,
                    ),
                  ),
                  if (duration != null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      'Duration: ${duration.inHours}h ${duration.inMinutes % 60}m',
                      style: NeonTheme.bodySmall.copyWith(
                        fontSize: 12.sp,
                        color: NeonTheme.textTertiary,
                      ),
                    ),
                  ],
                ] else ...[
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: NeonTheme.neonYellow.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      'Checked In',
                      style: NeonTheme.labelSmall.copyWith(
                        fontSize: 11.sp,
                        color: NeonTheme.neonYellow,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: checkOut != null 
                  ? NeonTheme.neonGreen.withOpacity(0.2)
                  : NeonTheme.neonYellow.withOpacity(0.2),
              borderRadius: BorderRadius.circular(100.r),
            ),
            child: Text(
              checkOut != null ? 'OUT' : 'IN',
              style: NeonTheme.labelSmall.copyWith(
                fontSize: 11.sp,
                fontWeight: FontWeight.w800,
                color: checkOut != null ? NeonTheme.neonGreen : NeonTheme.neonYellow,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: NeonTheme.bgCard,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.calendar_today_outlined, size: 64.sp, color: NeonTheme.textTertiary),
            ),
            SizedBox(height: 24.h),
            Text(
              'No attendance records found',
              style: NeonTheme.headlineSmall.copyWith(
                fontSize: 20.sp,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'Start checking in to track your attendance',
              style: NeonTheme.bodyMedium.copyWith(
                fontSize: 14.sp,
                color: NeonTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  DateTime? _parseDate(String dateString) {
    if (dateString.isEmpty) return null;
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  String _formatDateTime(String dateString) {
    if (dateString.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMM dd, yyyy • HH:mm').format(date);
    } catch (e) {
      return dateString;
    }
  }
}
