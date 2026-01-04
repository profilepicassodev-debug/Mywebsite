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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: Text(
          'ATTENDANCE REPORTS',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontSize: 18.sp,
            letterSpacing: 2.0,
          ),
        ),
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _selectDateRange,
            icon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonGreen, size: 24.sp),
            tooltip: 'Select Date Range',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchAttendance,
        color: NeonTheme.neonGreen,
        backgroundColor: NeonTheme.bgCard,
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

          return SingleChildScrollView(
            padding: EdgeInsets.all(NeonTheme.spacingXL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date Range Display
                Container(
                  padding: EdgeInsets.all(NeonTheme.spacingLG),
                  margin: EdgeInsets.only(bottom: NeonTheme.spacingXL),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(NeonTheme.spacingMD),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(Icons.calendar_today_rounded, size: 22.sp, color: NeonTheme.neonGreen),
                      ),
                      SizedBox(width: NeonTheme.spacingMD),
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

                // Stats
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard('Total Check-ins', '$totalCheckIns', Icons.login_rounded, NeonTheme.neonBlue),
                    ),
                    SizedBox(width: NeonTheme.spacingMD),
                    Expanded(
                      child: _buildStatCard('Unique Members', '$uniqueMembers', Icons.people_rounded, NeonTheme.neonGreen),
                    ),
                  ],
                ),
                SizedBox(height: NeonTheme.spacingXL),

                Text(
                  'ATTENDANCE RECORDS',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                    color: NeonTheme.textSecondary,
                    letterSpacing: 2.0,
                  ),
                ),
                SizedBox(height: 16.h),

                // Attendance List
                if (_attendance.isEmpty)
                  Container(
                    padding: EdgeInsets.all(NeonTheme.spacing4XL),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.event_busy_rounded, size: 64.sp, color: NeonTheme.textTertiary),
                          SizedBox(height: NeonTheme.spacingLG),
                          Text(
                            'No attendance records found',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: NeonTheme.textSecondary,
                            ),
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
                      return _buildAttendanceCard(_attendance[index]);
                    },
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
