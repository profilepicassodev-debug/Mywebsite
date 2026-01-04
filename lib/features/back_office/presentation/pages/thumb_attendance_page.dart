import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class ThumbAttendancePage extends StatefulWidget {
  const ThumbAttendancePage({super.key});

  @override
  State<ThumbAttendancePage> createState() => _ThumbAttendancePageState();
}

class _ThumbAttendancePageState extends State<ThumbAttendancePage> {
  List<Map<String, dynamic>> _attendanceRecords = [];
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
      final response = await api.backOfficeApi.getThumbAttendance(params: {
        'date': '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
      });
      List<Map<String, dynamic>> recordsList = [];
      if (response is List) {
        recordsList = (response as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data != null && data is List) {
          recordsList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _attendanceRecords = recordsList;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch attendance');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _markAttendance(String memberId) async {
    try {
      final apiService = api.ApiService();
      final response = await apiService.post(
        '/back-office/thumb-attendance',
        body: {
          'member_id': memberId,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      final result = apiService.handleResponse(response);
      if (result['success'] != false) {
        Get.snackbar('Success', 'Attendance marked successfully', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
        _fetchAttendance();
      } else {
        Get.snackbar('Error', 'Failed to mark attendance');
      }
    } catch (e) {
      print('❌ Error marking attendance: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to mark attendance. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Thumb Attendance',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonGreen),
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
              child: CircularProgressIndicator(color: NeonTheme.neonGreen),
            )
          : RefreshIndicator(
              onRefresh: _fetchAttendance,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: _attendanceRecords.isEmpty
                  ? Center(
                      child: Container(
                        padding: EdgeInsets.all(40.w),
                        decoration: NeonTheme.modernCard(),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.fingerprint_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: 16.h),
                            Text(
                              'No attendance records found',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: NeonTheme.textSecondary,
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
            builder: (context) => AlertDialog(
              backgroundColor: NeonTheme.bgCard,
              title: Text(
                'Fingerprint Scanner',
                style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(20.w),
                    decoration: NeonTheme.iconContainer(NeonTheme.neonGreen),
                    child: Icon(Icons.fingerprint_rounded, size: 80.sp, color: NeonTheme.neonGreen),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Place finger on scanner...',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel', style: TextStyle(color: NeonTheme.textSecondary)),
                ),
              ],
            ),
          );
        },
        backgroundColor: NeonTheme.neonGreen,
        foregroundColor: Colors.black,
        icon: Icon(Icons.fingerprint_rounded),
        label: Text('Scan', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildAttendanceCard(Map<String, dynamic> record) {
    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonGreen),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: NeonTheme.iconContainer(NeonTheme.neonGreen),
            child: Icon(Icons.fingerprint_rounded, color: NeonTheme.neonGreen, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record['member_name'] ?? 'Unknown',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Time: ${record['timestamp'] ?? record['time'] ?? ''}',
                  style: TextStyle(
                    color: NeonTheme.textSecondary,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Member ID: ${record['member_id'] ?? ''}',
                  style: TextStyle(
                    color: NeonTheme.textSecondary,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Chip(
            label: Text('Present', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold)),
            backgroundColor: NeonTheme.neonGreen.withOpacity(0.2),
            labelStyle: TextStyle(color: NeonTheme.neonGreen),
            side: BorderSide(color: NeonTheme.neonGreen.withOpacity(0.5)),
          ),
        ],
      ),
    );
  }
}

