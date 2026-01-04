import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class AccountantStaffAttendancePage extends StatefulWidget {
  const AccountantStaffAttendancePage({super.key});

  @override
  State<AccountantStaffAttendancePage> createState() => _AccountantStaffAttendancePageState();
}

class _AccountantStaffAttendancePageState extends State<AccountantStaffAttendancePage> {
  List<Map<String, dynamic>> _attendance = [];
  List<Map<String, dynamic>> _filteredAttendance = [];
  bool _loading = true;
  String _searchQuery = '';
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    _fetchAttendance();
  }

  Future<void> _fetchAttendance() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching staff attendance...');
      final response = await api.accountantApi.getStaffAttendance();
      print('✅ Staff attendance response: ${response.runtimeType}');
      
      List<Map<String, dynamic>> attendanceList = [];
      if (response is List) {
        attendanceList = List<Map<String, dynamic>>.from(response.map((e) => e as Map<String, dynamic>));
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data is List) {
          attendanceList = List<Map<String, dynamic>>.from(data.map((e) => e as Map<String, dynamic>));
        }
      }
      
      print('✅ Parsed ${attendanceList.length} attendance records');
      setState(() {
        _attendance = attendanceList;
        _applyFilters();
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching staff attendance: $e');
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
      if (mounted) {
        setState(() {
          _attendance = [];
          _filteredAttendance = [];
          _loading = false;
        });
      }
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredAttendance = _attendance.where((att) {
        if (_searchQuery.isNotEmpty) {
          final staffName = (att['staff_name'] ?? att['name'] ?? att['staff_id'] ?? '').toString().toLowerCase();
          final date = (att['date'] ?? '').toString().toLowerCase();
          final searchLower = _searchQuery.toLowerCase();
          if (!staffName.contains(searchLower) && !date.contains(searchLower)) {
            return false;
          }
        }

        if (_statusFilter != 'all') {
          final status = (att['status'] ?? 'present').toString().toLowerCase();
          if (status != _statusFilter) {
            return false;
          }
        }

        return true;
      }).toList();
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _applyFilters();
  }

  void _onStatusFilterChanged(String? value) {
    setState(() {
      _statusFilter = value ?? 'all';
    });
    _applyFilters();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return NeonTheme.neonGreen;
      case 'absent':
        return NeonTheme.error;
      case 'late':
        return NeonTheme.warning;
      default:
        return NeonTheme.textSecondary;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return Icons.check_circle_rounded;
      case 'absent':
        return Icons.cancel_rounded;
      case 'late':
        return Icons.schedule_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final parsedDate = DateTime.tryParse(dateStr);
      if (parsedDate != null) {
        return DateFormat('MMM dd, yyyy').format(parsedDate);
      }
      return dateStr;
    } catch (e) {
      return dateStr;
    }
  }

  void _viewAttendanceDetails(Map<String, dynamic> attendance) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Attendance Details',
                    style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.white),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              _buildDetailRow('Staff', attendance['staff_name'] ?? attendance['name'] ?? 'N/A'),
              _buildDetailRow('Date', _formatDate(attendance['date'])),
              _buildDetailRow('Status', (attendance['status'] ?? 'present').toString().toUpperCase()),
              if (attendance['check_in'] != null)
                _buildDetailRow('Check In', attendance['check_in']),
              if (attendance['check_out'] != null)
                _buildDetailRow('Check Out', attendance['check_out']),
              if (attendance['hours_worked'] != null)
                _buildDetailRow('Hours Worked', attendance['hours_worked'].toString()),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120.w,
            child: Text(
              '$label:',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14.sp, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Staff Attendance', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchAttendance,
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    children: [
                      TextField(
                        onChanged: _onSearchChanged,
                        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                        decoration: InputDecoration(
                          hintText: 'Search by staff name or date...',
                          hintStyle: TextStyle(color: NeonTheme.textSecondary.withOpacity(0.6)),
                          prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.neonBlue, size: 22.sp),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.95),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                          contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: DropdownButton<String>(
                                value: _statusFilter,
                                isExpanded: true,
                                underline: SizedBox(),
                                icon: Icon(Icons.filter_list_rounded, color: NeonTheme.neonBlue),
                                items: const [
                                  DropdownMenuItem(value: 'all', child: Text('All Status')),
                                  DropdownMenuItem(value: 'present', child: Text('Present')),
                                  DropdownMenuItem(value: 'absent', child: Text('Absent')),
                                  DropdownMenuItem(value: 'late', child: Text('Late')),
                                ],
                                onChanged: _onStatusFilterChanged,
                                style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonBlue.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Text(
                              '${_filteredAttendance.length} records',
                              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: NeonTheme.neonBlue),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _filteredAttendance.isEmpty
                      ? Center(
                          child: Container(
                            padding: EdgeInsets.all(40.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.bgCard,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.person_outline_rounded, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: 16.h),
                                Text(
                                  'No attendance records found',
                                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchAttendance,
                          color: NeonTheme.neonGreen,
                          child: ListView.builder(
                            itemCount: _filteredAttendance.length,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemBuilder: (context, index) {
                              return _buildAttendanceCard(_filteredAttendance[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildAttendanceCard(Map<String, dynamic> attendance) {
    final staffName = attendance['staff_name'] ?? attendance['name'] ?? attendance['staff_id'] ?? 'Unknown';
    final date = _formatDate(attendance['date']);
    final status = (attendance['status'] ?? 'present').toString().toLowerCase();
    final statusColor = _getStatusColor(status);
    final statusIcon = _getStatusIcon(status);

    return GestureDetector(
      onTap: () => _viewAttendanceDetails(attendance),
      child: Container(
        padding: EdgeInsets.all(16.w),
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: statusColor.withOpacity(0.2), width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 56.w,
              height: 56.w,
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(statusIcon, color: statusColor, size: 28.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    staffName.toString(),
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          date,
                          style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (attendance['check_in'] != null) ...[
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(Icons.login_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            'In: ${attendance['check_in']}',
                            style: TextStyle(fontSize: 12.sp, color: NeonTheme.textTertiary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                status.toUpperCase(),
                style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: statusColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
