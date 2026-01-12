import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class TrainersDutyAssignPage extends StatefulWidget {
  const TrainersDutyAssignPage({super.key});

  @override
  State<TrainersDutyAssignPage> createState() => _TrainersDutyAssignPageState();
}

class _TrainersDutyAssignPageState extends State<TrainersDutyAssignPage> {
  final RxList<dynamic> _pendingLeaves = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;

  @override
  void initState() {
    super.initState();
    _fetchLeaves();
  }

  Future<void> _fetchLeaves() async {
    _isLoading.value = true;
    try {
      print('📡 Fetching trainer leave applications...');
      final response = await api.floorSupervisorApi.getLeaveApplications(params: {'status': 'pending'});
      print('✅ Leave applications response: ${response.runtimeType}');
      
      if (response is List) {
        _pendingLeaves.value = response;
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          _pendingLeaves.value = data != null && data is List ? data : <dynamic>[];
        } catch (e) {
          _pendingLeaves.value = <dynamic>[];
        }
      }
      print('✅ Found ${_pendingLeaves.length} pending leave applications');
    } catch (e) {
      print('❌ Error fetching leaves: $e');
      Get.snackbar('Error', 'Failed to fetch leave requests: ${e.toString()}');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _approveLeave(String leaveId, bool approve) async {
    try {
      await api.floorSupervisorApi.updateLeaveStatus(leaveId, {'status': approve ? 'approved' : 'rejected'});
      Get.snackbar(
        'Success',
        'Leave ${approve ? 'approved' : 'rejected'} successfully!',
        backgroundColor: approve ? NeonTheme.neonGreen : NeonTheme.neonRed,
        colorText: Colors.white,
      );
      _fetchLeaves();
    } catch (e) {
      Get.snackbar('Error', 'Failed to update leave status: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: NeonTheme.bgPrimary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24.sp),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Trainers Duty Assign',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (_isLoading.value) {
            return Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue));
          }

          return RefreshIndicator(
            onRefresh: _fetchLeaves,
            color: NeonTheme.neonBlue,
            backgroundColor: NeonTheme.bgCard,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Header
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
                            Icons.assignment_ind_rounded,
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
                                'TRAINERS DUTY ASSIGN',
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
                        IconButton(
                          onPressed: _fetchLeaves,
                          icon: Icon(Icons.refresh_rounded, size: 24.sp, color: NeonTheme.neonBlue),
                          tooltip: 'Refresh',
                        ),
                      ],
                    ),
                  ),
                ),
                // Stats Card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                    child: PremiumStatCard(
                      title: 'Pending Approvals',
                      value: '${_pendingLeaves.length}',
                      icon: Icons.pending_actions_rounded,
                      accentColor: NeonTheme.neonYellow,
                    ),
                  ),
                ),
                // Leave Requests List
                Obx(() => _pendingLeaves.isEmpty
                    ? SliverFillRemaining(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(40.w),
                            child: PremiumCard(
                              padding: EdgeInsets.all(40.w),
                              borderRadius: 20.0,
                              accentColor: NeonTheme.neonGreen,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check_circle_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                  SizedBox(height: 20.h),
                                  Text(
                                    'No pending leave requests',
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
                            final leave = _pendingLeaves[index];
                            return Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                              child: _buildLeaveCard(leave),
                            );
                          },
                          childCount: _pendingLeaves.length,
                        ),
                      )),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLeaveCard(Map<String, dynamic> leave) {
    final trainer = leave['trainer'] ?? {};
    final trainerName = trainer['name'] ?? leave['trainer_name'] ?? 'Unknown';
    final startDate = leave['start_date'] ?? '';
    final endDate = leave['end_date'] ?? '';
    final reason = leave['reason'] ?? 'No reason provided';
    final leaveType = (leave['leave_type'] ?? 'annual').toString().toUpperCase();
    final leaveId = (leave['id'] ?? leave['_id'] ?? '').toString();

    String formatDate(dynamic date) {
      if (date == null) return 'N/A';
      try {
        return DateFormat('MMM dd, yyyy').format(DateTime.parse(date.toString()));
      } catch (e) {
        return date.toString();
      }
    }

    final dateRange = '${formatDate(startDate)} - ${formatDate(endDate)}';

    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 20.0,
      accentColor: NeonTheme.neonYellow,
      enableGlow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trainerName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: NeonTheme.neonYellow.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(color: NeonTheme.neonYellow.withOpacity(0.5)),
                      ),
                      child: Text(
                        leaveType,
                        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: NeonTheme.neonYellow),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Divider(color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 16.sp, color: NeonTheme.neonBlue),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  dateRange,
                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'Reason:',
            style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 4.h),
          Text(
            reason,
            style: TextStyle(fontSize: 14.sp, color: Colors.white),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _approveLeave(leaveId, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: NeonTheme.neonGreen,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_rounded, size: 18.sp),
                      SizedBox(width: 6.w),
                      Text('Approve', style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _approveLeave(leaveId, false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: NeonTheme.bgCardLight,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.close_rounded, size: 18.sp),
                      SizedBox(width: 6.w),
                      Text('Reject', style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
