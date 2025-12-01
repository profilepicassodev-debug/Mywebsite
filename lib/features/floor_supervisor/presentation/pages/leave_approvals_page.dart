import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';

class LeaveApprovalsPage extends StatefulWidget {
  const LeaveApprovalsPage({super.key});

  @override
  State<LeaveApprovalsPage> createState() => _LeaveApprovalsPageState();
}

class _LeaveApprovalsPageState extends State<LeaveApprovalsPage> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _leaves = [];
  List<Map<String, dynamic>> _filteredLeaves = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchLeaves();
  }

  Future<void> _fetchLeaves() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/trainer/leave_applications', queryParams: {'status': 'pending'});
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final leavesList = List<Map<String, dynamic>>.from(data is List ? data : (data['data'] ?? []));
        setState(() {
          _leaves = leavesList;
          _filteredLeaves = leavesList;
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch leave applications');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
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
        child: GlassCard.strong(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Approve Leave',
                style: AppTheme.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 16.h),
              GlassTextField(
                label: 'Approval Reason (Optional)',
                controller: reasonController,
                hintText: 'Enter reason for approval',
                prefixIcon: Icons.note,
                maxLines: 3,
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: GlassButton.primary(
                      label: 'Approve',
                      onPressed: () => Get.back(result: true),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: GlassButton.secondary(
                      label: 'Cancel',
                      onPressed: () => Get.back(result: false),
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
        final leaveId = leave['id']?.toString() ?? leave['_id']?.toString() ?? '';
        final response = await _apiService.post(
          '/trainer/leave_applications/$leaveId/approve',
          body: {
            'approval_level': 'floor_supervisor',
            'approval_reason': reasonController.text,
          },
        );
        if (response.statusCode == 200) {
          Get.snackbar('Success', 'Leave approved by Floor Supervisor. Awaiting Manager approval.');
          _fetchLeaves();
        }
      } catch (e) {
        Get.snackbar('Error', 'Failed to approve leave');
      }
    }
    reasonController.dispose();
  }

  Future<void> _rejectLeave(Map<String, dynamic> leave) async {
    final reasonController = TextEditingController();
    final result = await Get.dialog<bool>(
      Dialog(
        child: GlassCard.strong(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reject Leave',
                style: AppTheme.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 16.h),
              GlassTextField(
                label: 'Rejection Reason *',
                controller: reasonController,
                hintText: 'Enter reason for rejection',
                prefixIcon: Icons.cancel,
                maxLines: 3,
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: GlassButton.primary(
                      label: 'Reject',
                      onPressed: () {
                        if (reasonController.text.isEmpty) {
                          Get.snackbar('Error', 'Please enter rejection reason');
                          return;
                        }
                        Get.back(result: true);
                      },
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: GlassButton.secondary(
                      label: 'Cancel',
                      onPressed: () => Get.back(result: false),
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
        final leaveId = leave['id']?.toString() ?? leave['_id']?.toString() ?? '';
        final response = await _apiService.post(
          '/trainer/leave_applications/$leaveId/reject',
          body: {
            'rejection_reason': reasonController.text,
            'rejected_by': 'floor_supervisor',
          },
        );
        if (response.statusCode == 200) {
          Get.snackbar('Success', 'Leave rejected');
          _fetchLeaves();
        }
      } catch (e) {
        Get.snackbar('Error', 'Failed to reject leave');
      }
    }
    reasonController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Leave Approvals',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.pureBlack),
          onPressed: () => Get.back(),
        ),
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: GlassTextField(
                    controller: TextEditingController(text: _searchQuery),
                    hintText: 'Search leave applications...',
                    prefixIcon: Icons.search,
                    onChanged: _onSearchChanged,
                  ),
                ),
                Expanded(
                  child: _filteredLeaves.isEmpty
                      ? Center(
                          child: GlassCard.strong(
                            padding: EdgeInsets.all(40.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.calendar_today_outlined, size: 64.sp, color: AppTheme.mediumGray),
                                SizedBox(height: 16.h),
                                Text(
                                  'No leave applications found',
                                  style: AppTheme.titleMedium.copyWith(
                                    color: AppTheme.darkGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchLeaves,
                          color: AppTheme.primaryBlue,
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
    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryBlue.withValues(alpha: 0.3),
                      AppTheme.primaryBlue.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.calendar_today, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      leave['trainer_name'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${leave['start_date'] ?? ''} to ${leave['end_date'] ?? ''}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Reason: ${leave['reason'] ?? ''}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          if (leave['floor_supervisor_approved'] == true) ...[
            Divider(),
            SizedBox(height: 8.h),
            Row(
              children: [
                Icon(Icons.check_circle, color: AppTheme.success, size: 16.sp),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'Approved by Floor Supervisor',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (leave['floor_supervisor_approval_reason'] != null) ...[
              SizedBox(height: 4.h),
              Text(
                'Reason: ${leave['floor_supervisor_approval_reason']}',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.darkGray,
                  fontSize: 11.sp,
                ),
              ),
            ],
            SizedBox(height: 8.h),
            Text(
              'Awaiting Manager Approval',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GlassButton.secondary(
                  label: 'Reject',
                  onPressed: () => _rejectLeave(leave),
                ),
                SizedBox(width: 8.w),
                GlassButton.primary(
                  label: 'Approve',
                  onPressed: () => _approveLeave(leave),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
