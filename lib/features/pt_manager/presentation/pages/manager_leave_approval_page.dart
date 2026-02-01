import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class ManagerLeaveApprovalPage extends StatefulWidget {
  const ManagerLeaveApprovalPage({super.key});

  @override
  State<ManagerLeaveApprovalPage> createState() => _ManagerLeaveApprovalPageState();
}

class _ManagerLeaveApprovalPageState extends State<ManagerLeaveApprovalPage> {
  List<Map<String, dynamic>> _leaves = [];
  List<Map<String, dynamic>> _filteredLeaves = [];
  bool _loading = true;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchLeaves();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchLeaves() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching manager leave approvals...');
      // Backend: GET /pt_manager/leave_applications/pending
      final response = await api.ApiService().get('/pt_manager/leave_applications/pending');
      final data = api.ApiService().handleResponse(response);
      print('✅ Manager leave approvals response: ${data.runtimeType}');
      
      List<Map<String, dynamic>> leavesList = [];
      if (data is List) {
        leavesList = List<Map<String, dynamic>>.from(data);
      } else if (data is Map) {
        final listData = data['data'];
        if (listData is List) {
          leavesList = List<Map<String, dynamic>>.from(listData);
        }
      }
      
      print('✅ Found ${leavesList.length} leaves');
      setState(() {
        _leaves = leavesList;
        _filteredLeaves = leavesList;
      });
    } catch (e) {
      print('❌ Error fetching leaves: $e');
      Get.snackbar('Error', 'Failed to fetch leave applications: ${e.toString()}');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredLeaves = _leaves;
      } else {
        _filteredLeaves = _leaves.where((leave) {
          final trainerName = (leave['trainer_name'] ?? '').toString().toLowerCase();
          final startDate = (leave['start_date'] ?? '').toString().toLowerCase();
          final endDate = (leave['end_date'] ?? '').toString().toLowerCase();
          final reason = (leave['reason'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return trainerName.contains(searchLower) || startDate.contains(searchLower) || endDate.contains(searchLower) || reason.contains(searchLower);
        }).toList();
      }
    });
  }

  Future<void> _approveLeave(Map<String, dynamic> leave) async {
    final reasonController = TextEditingController();
    final result = await Get.dialog<bool>(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: NeonTheme.bgCard,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: NeonTheme.bgCardLight, width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Final Approval', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
              SizedBox(height: 16.h),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: TextFormField(
                  controller: reasonController,
                  maxLines: 3,
                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                  decoration: InputDecoration(
                    labelText: 'Approval Reason (Optional)',
                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                    prefixIcon: Icon(Icons.note_rounded, color: NeonTheme.textSecondary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.95),
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(result: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.neonGreen,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                      ),
                      child: Text('Approve', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(result: false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.bgCardLight,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                      ),
                      child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (result == true) {
      try {
        final leaveId = (leave['id'] ?? leave['_id'] ?? '').toString();
        await api.ApiService().patch(
          // Backend: PATCH /pt_manager/leave_applications/{leave_id}/approve
          '/pt_manager/leave_applications/$leaveId/approve',
          body: {
            'approved': true,
            'remarks': reasonController.text,
          },
        );
        Get.snackbar('Success', 'Leave finally approved by Manager!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
        _fetchLeaves();
      } catch (e) {
        Get.snackbar('Error', 'Failed to approve leave: ${e.toString()}');
      }
    }
    reasonController.dispose();
  }

  Future<void> _rejectLeave(Map<String, dynamic> leave) async {
    final reasonController = TextEditingController();
    final result = await Get.dialog<bool>(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: NeonTheme.bgCard,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: NeonTheme.bgCardLight, width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Reject Leave', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
              SizedBox(height: 16.h),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: TextFormField(
                  controller: reasonController,
                  maxLines: 3,
                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                  decoration: InputDecoration(
                    labelText: 'Rejection Reason *',
                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                    prefixIcon: Icon(Icons.cancel_rounded, color: NeonTheme.textSecondary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.95),
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (reasonController.text.isEmpty) {
                          Get.snackbar('Error', 'Please enter rejection reason');
                          return;
                        }
                        Get.back(result: true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.neonRed,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                      ),
                      child: Text('Reject', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(result: false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.bgCardLight,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                      ),
                      child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (result == true) {
      try {
        final leaveId = (leave['id'] ?? leave['_id'] ?? '').toString();
        await api.ApiService().patch(
          // Backend: PATCH /pt_manager/leave_applications/{leave_id}/reject
          '/pt_manager/leave_applications/$leaveId/reject',
          body: {
            'reason': reasonController.text,
          },
        );
        Get.snackbar('Success', 'Leave rejected by Manager!', backgroundColor: NeonTheme.neonRed, colorText: Colors.white);
        _fetchLeaves();
      } catch (e) {
        Get.snackbar('Error', 'Failed to reject leave: ${e.toString()}');
      }
    }
    reasonController.dispose();
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      return DateFormat('MMM dd, yyyy').format(DateTime.parse(date.toString()));
    } catch (e) {
      return date.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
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
                        color: NeonTheme.neonPink.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.event_available_rounded,
                        color: NeonTheme.neonPink,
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
                            'MANAGER LEAVE APPROVAL',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Approve or reject leave requests',
                            style: NeonTheme.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Content will go here - keeping existing body content
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.all(20.w),
                child: Text(
                  'Leave approval content',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Old AppBar code removed - replaced with new header above
// AppBar(
        elevation: 0,
        title: Text('Manager Leave Approval', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchLeaves,
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple))
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: TextFormField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                      decoration: InputDecoration(
                        hintText: 'Search leave applications...',
                        hintStyle: TextStyle(color: NeonTheme.textSecondary),
                        prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.95),
                      ),
                    ),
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
                                  'No leave applications pending manager approval',
                                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchLeaves,
                          color: NeonTheme.neonPurple,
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
    final trainerName = leave['trainer_name'] ?? 'Unknown';
    final startDate = _formatDate(leave['start_date']);
    final endDate = _formatDate(leave['end_date']);
    final reason = leave['reason'] ?? 'No reason provided';
    final supervisorReason = leave['floor_supervisor_approval_reason'];

    // Get initials for avatar
    final initials = trainerName.isNotEmpty
        ? trainerName.split(' ').map((n) => n.isNotEmpty ? n[0].toUpperCase() : '').take(2).join()
        : '?';

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: NeonTheme.neonYellow.withOpacity(0.2), width: 1),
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
                  color: NeonTheme.neonYellow.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(28.r),
                  border: Border.all(color: NeonTheme.neonYellow.withOpacity(0.3), width: 2),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: NeonTheme.neonYellow,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trainerName, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16.sp, color: Colors.white)),
                    SizedBox(height: 4.h),
                    Text('$startDate to $endDate', style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
                    SizedBox(height: 2.h),
                    Text('Reason: $reason', style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Container(height: 1, color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(Icons.check_circle_rounded, color: NeonTheme.neonGreen, size: 16.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'Approved by Floor Supervisor',
                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.neonGreen, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (supervisorReason != null) ...[
            SizedBox(height: 8.h),
            Text(
              'Supervisor Reason: $supervisorReason',
              style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary),
            ),
          ],
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton(
                onPressed: () => _rejectLeave(leave),
                style: ElevatedButton.styleFrom(
                  backgroundColor: NeonTheme.bgCardLight,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                ),
                child: Text('Reject', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
              ),
              SizedBox(width: 12.w),
              ElevatedButton(
                onPressed: () => _approveLeave(leave),
                style: ElevatedButton.styleFrom(
                  backgroundColor: NeonTheme.neonGreen,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                ),
                child: Text('Final Approve', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
