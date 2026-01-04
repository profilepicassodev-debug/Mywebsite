import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class FrontDeskAttendancePage extends StatefulWidget {
  const FrontDeskAttendancePage({super.key});

  @override
  State<FrontDeskAttendancePage> createState() => _FrontDeskAttendancePageState();
}

class _FrontDeskAttendancePageState extends State<FrontDeskAttendancePage> {
  final RxList<dynamic> _attendance = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final Rx<DateTime> _selectedDate = DateTime.now().obs;

  @override
  void initState() {
    super.initState();
    _fetchAttendance();
  }

  Future<void> _fetchAttendance() async {
    _isLoading.value = true;
    try {
      print('📡 Fetching attendance for ${DateFormat('yyyy-MM-dd').format(_selectedDate.value)}...');
      final response = await api.frontDeskApi.getAttendance(
        params: {
          'date': DateFormat('yyyy-MM-dd').format(_selectedDate.value),
        },
      );
      print('✅ Attendance response: ${response.runtimeType}');
      
      if (response is List) {
        _attendance.value = response;
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          _attendance.value = data != null && data is List ? data : <dynamic>[];
        } catch (e) {
          print('❌ Error parsing attendance: $e');
          _attendance.value = <dynamic>[];
        }
      }
      print('✅ Parsed ${_attendance.length} attendance records');
    } catch (e) {
      print('❌ Error fetching attendance: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch attendance. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      _attendance.value = <dynamic>[];
    } finally {
      _isLoading.value = false;
    }
  }

  String formatTime(dynamic time) {
    if (time == null) return 'N/A';
    try {
      return DateFormat('HH:mm').format(DateTime.parse(time.toString()));
    } catch (e) {
      return time.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Attendance (eSSL)', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _selectedDate.value,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: ColorScheme.dark(
                        primary: NeonTheme.neonBlue,
                        surface: NeonTheme.bgCard,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (date != null) {
                _selectedDate.value = date;
                _fetchAttendance();
              }
            },
            icon: Icon(Icons.calendar_today_rounded, size: 24.sp, color: Colors.white),
            tooltip: 'Select Date',
          ),
          IconButton(
            onPressed: _fetchAttendance,
            icon: Icon(Icons.refresh_rounded, size: 24.sp, color: Colors.white),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue));
        }

        return RefreshIndicator(
          onRefresh: _fetchAttendance,
          color: NeonTheme.neonBlue,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date Display Card
                Container(
                  padding: EdgeInsets.all(16.w),
                  margin: EdgeInsets.only(bottom: 16.h),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: NeonTheme.bgCardLight, width: 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonBlue.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Icon(Icons.calendar_today_rounded, size: 20.sp, color: NeonTheme.neonBlue),
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        DateFormat('MMM dd, yyyy').format(_selectedDate.value),
                        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                      Spacer(),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          '${_attendance.length} check-ins',
                          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: NeonTheme.neonGreen),
                        ),
                      ),
                    ],
                  ),
                ),

                // Attendance List
                if (_attendance.isEmpty)
                  Container(
                    padding: EdgeInsets.all(40.w),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.people_outline_rounded, size: 64.sp, color: NeonTheme.textSecondary),
                          SizedBox(height: 16.h),
                          Text(
                            'No attendance records found',
                            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...(_attendance.map((record) => _buildAttendanceCard(record as Map<String, dynamic>)).toList()),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildAttendanceCard(Map<String, dynamic> record) {
    final memberName = record['member_name'] ?? record['name'] ?? 'Unknown';
    final checkIn = record['check_in'] ?? record['checkIn'];
    final checkOut = record['check_out'] ?? record['checkOut'];
    final isCheckedOut = checkOut != null;

    // Get initials for avatar
    final initials = memberName.isNotEmpty
        ? memberName.split(' ').map((n) => n.isNotEmpty ? n[0].toUpperCase() : '').take(2).join()
        : '?';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: isCheckedOut ? NeonTheme.neonGreen.withOpacity(0.2) : NeonTheme.neonOrange.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: isCheckedOut ? NeonTheme.neonGreen.withOpacity(0.15) : NeonTheme.neonOrange.withOpacity(0.15),
              borderRadius: BorderRadius.circular(28.r),
              border: Border.all(
                color: isCheckedOut ? NeonTheme.neonGreen.withOpacity(0.3) : NeonTheme.neonOrange.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.fingerprint_rounded,
                color: isCheckedOut ? NeonTheme.neonGreen : NeonTheme.neonOrange,
                size: 24.sp,
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  memberName,
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Icon(Icons.login_rounded, size: 14.sp, color: NeonTheme.neonGreen),
                    SizedBox(width: 4.w),
                    Text(
                      'In: ${formatTime(checkIn)}',
                      style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                    ),
                  ],
                ),
                if (checkOut != null) ...[
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Icon(Icons.logout_rounded, size: 14.sp, color: NeonTheme.neonOrange),
                      SizedBox(width: 4.w),
                      Text(
                        'Out: ${formatTime(checkOut)}',
                        style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: isCheckedOut ? NeonTheme.neonGreen.withOpacity(0.15) : NeonTheme.neonOrange.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              isCheckedOut ? 'OUT' : 'IN',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: isCheckedOut ? NeonTheme.neonGreen : NeonTheme.neonOrange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
