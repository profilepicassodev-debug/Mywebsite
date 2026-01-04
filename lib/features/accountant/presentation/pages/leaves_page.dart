import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import 'package:intl/intl.dart';

class LeavesPage extends StatefulWidget {
  const LeavesPage({super.key});

  @override
  State<LeavesPage> createState() => _LeavesPageState();
}

class _LeavesPageState extends State<LeavesPage> {
  List<Map<String, dynamic>> _leaves = [];
  List<Map<String, dynamic>> _filteredLeaves = [];
  bool _loading = true;
  String _searchQuery = '';
  String _statusFilter = 'approved'; // Default to approved as per backend

  @override
  void initState() {
    super.initState();
    _fetchLeaves();
  }

  Future<void> _fetchLeaves() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching leaves...');
      final response = await api.accountantApi.getLeaves(params: {'status': _statusFilter});
      print('✅ Leaves response: ${response.runtimeType}, length: ${response is List ? response.length : 'N/A'}');
      
      List<Map<String, dynamic>> leavesList = [];
      if (response is List) {
        leavesList = List<Map<String, dynamic>>.from(response.map((e) => e as Map<String, dynamic>));
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data is List) {
          leavesList = List<Map<String, dynamic>>.from(data.map((e) => e as Map<String, dynamic>));
        }
      }
      
      print('✅ Parsed ${leavesList.length} leaves');
      setState(() {
        _leaves = leavesList;
        _applyFilters();
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching leaves: $e');
      Get.snackbar('Error', 'Failed to fetch leaves: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    setState(() {
      if (_searchQuery.isEmpty) {
        _filteredLeaves = _leaves;
      } else {
        _filteredLeaves = _leaves.where((leave) {
          final trainer = leave['trainer'] ?? {};
          final staffName = (trainer['name'] ?? leave['staff_name'] ?? leave['trainer_id'] ?? '').toString().toLowerCase();
          final startDate = (leave['start_date'] ?? '').toString().toLowerCase();
          final endDate = (leave['end_date'] ?? '').toString().toLowerCase();
          final reason = (leave['reason'] ?? '').toString().toLowerCase();
          final status = (leave['status'] ?? '').toString().toLowerCase();
          final searchLower = _searchQuery.toLowerCase();
          return staffName.contains(searchLower) || startDate.contains(searchLower) || endDate.contains(searchLower) || reason.contains(searchLower) || status.contains(searchLower);
        }).toList();
      }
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
      _statusFilter = value ?? 'approved';
    });
    _fetchLeaves();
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

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
        return NeonTheme.neonGreen;
      case 'rejected':
        return NeonTheme.error;
      case 'pending':
        return NeonTheme.warning;
      default:
        return NeonTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Leave Applications', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchLeaves,
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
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
                          hintText: 'Search leaves...',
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
                      Container(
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
                            DropdownMenuItem(value: 'approved', child: Text('Approved')),
                            DropdownMenuItem(value: 'pending', child: Text('Pending')),
                            DropdownMenuItem(value: 'rejected', child: Text('Rejected')),
                          ],
                          onChanged: _onStatusFilterChanged,
                          style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _filteredLeaves.isEmpty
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
                                Icon(Icons.calendar_today_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: 16.h),
                                Text(
                                  'No leave applications found',
                                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchLeaves,
                          color: NeonTheme.neonBlue,
                          child: ListView.builder(
                            itemCount: _filteredLeaves.length,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemBuilder: (context, index) {
                              return _buildLeaveCard(_filteredLeaves[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildLeaveCard(Map<String, dynamic> leave) {
    final trainer = leave['trainer'] ?? {};
    final staffName = trainer['name'] ?? leave['staff_name'] ?? leave['trainer_id'] ?? 'Unknown';
    final status = leave['status'] ?? 'pending';
    final statusColor = _getStatusColor(status);
    
    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: statusColor.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(Icons.calendar_today_rounded, color: statusColor, size: 28.sp),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Text(
                  staffName.toString(),
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: statusColor),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Divider(color: NeonTheme.bgCardLight, height: 1),
          SizedBox(height: 16.h),
          Row(
            children: [
              Icon(Icons.date_range_rounded, size: 16.sp, color: NeonTheme.textSecondary),
              SizedBox(width: 8.w),
              Text(
                '${_formatDate(leave['start_date'])} - ${_formatDate(leave['end_date'])}',
                style: TextStyle(fontSize: 14.sp, color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          if (leave['reason'] != null && leave['reason'].toString().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.description_rounded, size: 16.sp, color: NeonTheme.textSecondary),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'Reason: ${leave['reason']}',
                    style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
