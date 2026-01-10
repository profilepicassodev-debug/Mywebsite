import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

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
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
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
                                color: NeonTheme.neonBlue.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.check_circle,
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
                                    'STAFF ATTENDANCE',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Track staff attendance records',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonBlue.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.5)),
                              ),
                              child: Text(
                                '${_filteredAttendance.length}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                  color: NeonTheme.neonBlue,
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonBlue),
                              onPressed: _fetchAttendance,
                              tooltip: 'Refresh',
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Search and Filter Section
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.bgCard,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: NeonTheme.bgCardLight),
                          ),
                          child: TextField(
                            onChanged: _onSearchChanged,
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search by staff name or date...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.neonBlue, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: NeonTheme.bgCardLight),
                          ),
                          child: DropdownButton<String>(
                            value: _statusFilter,
                            isExpanded: true,
                            underline: const SizedBox(),
                            icon: Icon(Icons.filter_list_rounded, color: NeonTheme.neonBlue),
                            dropdownColor: Colors.white,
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
                    ),
                    // Attendance List
                    _filteredAttendance.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonBlue,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.person_outline_rounded, size: 80.sp, color: NeonTheme.textTertiary),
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
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildAttendanceCard(_filteredAttendance[index]),
                                );
                              },
                              childCount: _filteredAttendance.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildAttendanceCard(Map<String, dynamic> attendance) {
    final staffName = attendance['staff_name'] ?? attendance['name'] ?? attendance['staff_id'] ?? 'Unknown';
    final date = _formatDate(attendance['date']);
    final status = (attendance['status'] ?? 'present').toString().toLowerCase();
    final statusColor = _getStatusColor(status);
    final statusIcon = _getStatusIcon(status);
    final checkIn = attendance['check_in']?.toString();
    final subtitle = date + (checkIn != null ? ' • Check-in: $checkIn' : '');

    return PremiumListCard(
      title: staffName.toString(),
      subtitle: subtitle,
      trailing: status.toUpperCase(),
      leadingIcon: statusIcon,
      accentColor: statusColor,
      padding: EdgeInsets.all(20.w),
      onTap: () => _viewAttendanceDetails(attendance),
    );
  }
}
