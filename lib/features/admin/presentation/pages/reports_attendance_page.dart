import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class AdminReportsAttendancePage extends StatefulWidget {
  const AdminReportsAttendancePage({super.key});

  @override
  State<AdminReportsAttendancePage> createState() => _AdminReportsAttendancePageState();
}

class _AdminReportsAttendancePageState extends State<AdminReportsAttendancePage> {
  final RxList<dynamic> _attendance = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final Rx<DateTime> _startDate = DateTime.now().subtract(const Duration(days: 30)).obs;
  final Rx<DateTime> _endDate = DateTime.now().obs;

  @override
  void initState() {
    super.initState();
    _fetchAttendance();
  }

  Future<void> _fetchAttendance() async {
    _isLoading.value = true;
    try {
      final response = await api.attendanceApi.getAll(
        params: {
          'dateFrom': DateFormat('yyyy-MM-dd').format(_startDate.value),
          'dateTo': DateFormat('yyyy-MM-dd').format(_endDate.value),
        },
      );
      if (response is List) {
        _attendance.value = response;
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          _attendance.value = data != null && data is List ? data : <dynamic>[];
        } catch (e) {
          _attendance.value = <dynamic>[];
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch attendance: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate.value, end: _endDate.value),
    );
    if (picked != null) {
      _startDate.value = picked.start;
      _endDate.value = picked.end;
      _fetchAttendance();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: Obx(() {
          if (_isLoading.value) {
            return Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                strokeWidth: 3,
              ),
            );
          }

          final totalCheckIns = _attendance.length;
          final uniqueMembers = _attendance.map((a) => a['member_id'] ?? a['memberId']).toSet().length;

          return RefreshIndicator(
            onRefresh: _fetchAttendance,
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
                            color: NeonTheme.neonGreen.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.calendar_today_rounded,
                            color: NeonTheme.neonGreen,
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
                                'ATTENDANCE REPORTS',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'View attendance analytics',
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _selectDateRange,
                          icon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                          tooltip: 'Select Date Range',
                        ),
                      ],
                    ),
                  ),
                ),
                // Date Range Display
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                    child: PremiumCard(
                      padding: EdgeInsets.all(20.w),
                      borderRadius: 20.0,
                      accentColor: NeonTheme.neonGreen,
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonGreen.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(Icons.calendar_today_rounded, size: 22.sp, color: NeonTheme.neonGreen),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Text(
                              '${DateFormat('MMM dd, yyyy').format(_startDate.value)} - ${DateFormat('MMM dd, yyyy').format(_endDate.value)}',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Stats
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildStatCard('Total Check-ins', '$totalCheckIns', Icons.login_rounded, NeonTheme.neonBlue),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildStatCard('Unique Members', '$uniqueMembers', Icons.people_rounded, NeonTheme.neonGreen),
                        ),
                      ],
                    ),
                  ),
                ),
                // Section Header
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                    child: Text(
                      'ATTENDANCE RECORDS',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: NeonTheme.textSecondary,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                ),
                // Attendance List
                _attendance.isEmpty
                    ? SliverToBoxAdapter(
                        child: Container(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(40.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonGreen,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.event_busy_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                SizedBox(height: 20.h),
                                Text(
                                  'No attendance records found',
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w700,
                                    color: NeonTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                              child: _buildAttendanceCard(_attendance[index]),
                            );
                          },
                          childCount: _attendance.length,
                        ),
                      ),
                      ],
                    ),
                  );
                }),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return PremiumStatCard(
      title: title,
      value: value,
      icon: icon,
      accentColor: color,
    );
  }

  Widget _buildAttendanceCard(Map<String, dynamic> record) {
    final memberName = record['member_name'] ?? record['name'] ?? 'Unknown';
    final checkIn = record['check_in'] ?? record['checkIn'];
    final checkOut = record['check_out'] ?? record['checkOut'];

    String formatTime(dynamic time) {
      if (time == null) return 'N/A';
      try {
        return DateFormat('MMM dd, yyyy HH:mm').format(DateTime.parse(time.toString()));
      } catch (e) {
        return time.toString();
      }
    }

    final isCheckedOut = checkOut != null;
    final statusColor = isCheckedOut ? NeonTheme.neonGreen : NeonTheme.neonYellow;
    final statusIcon = isCheckedOut ? Icons.check_circle_rounded : Icons.pending_rounded;

    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: memberName.toString(),
        subtitle: checkOut != null
            ? 'Check-in: ${formatTime(checkIn)}\nCheck-out: ${formatTime(checkOut)}'
            : 'Check-in: ${formatTime(checkIn)}',
        trailing: isCheckedOut ? 'Checked Out' : 'In Gym',
        leadingIcon: statusIcon,
        accentColor: statusColor,
        padding: EdgeInsets.all(NeonTheme.spacingLG),
      ),
    );
  }
}
