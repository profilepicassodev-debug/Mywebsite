import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class PTManagerLeaveApprovalsPage extends StatefulWidget {
  const PTManagerLeaveApprovalsPage({super.key});

  @override
  State<PTManagerLeaveApprovalsPage> createState() => _PTManagerLeaveApprovalsPageState();
}

class _PTManagerLeaveApprovalsPageState extends State<PTManagerLeaveApprovalsPage> {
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
      print('📡 Fetching leave approvals...');
      final response = await api.ptManagerApi.getLeaveApprovals();
      print('✅ Leave approvals response: ${response.runtimeType}');
      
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
      print('✅ Found ${_pendingLeaves.length} pending leaves');
    } catch (e) {
      print('❌ Error fetching leaves: $e');
      Get.snackbar('Error', 'Failed to fetch leave requests: ${e.toString()}');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _approveLeave(String leaveId, bool approve) async {
    try {
      await api.ptManagerApi.approveLeave(leaveId, {'status': approve ? 'approved' : 'rejected'});
      Get.snackbar('Success', 'Leave ${approve ? 'approved' : 'rejected'} successfully!', 
        backgroundColor: approve ? NeonTheme.neonGreen : NeonTheme.neonRed, 
        colorText: Colors.white);
      _fetchLeaves();
    } catch (e) {
      Get.snackbar('Error', 'Failed to update leave status: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Leave Approvals', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: _fetchLeaves,
            icon: Icon(Icons.refresh_rounded, size: 24.sp, color: Colors.white),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple));
        }

        return RefreshIndicator(
          onRefresh: _fetchLeaves,
          color: NeonTheme.neonPurple,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats Card
                Container(
                  padding: EdgeInsets.all(20.w),
                  margin: EdgeInsets.only(bottom: 20.h),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: NeonTheme.neonYellow.withOpacity(0.2), width: 1),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Pending Approvals',
                        style: TextStyle(fontSize: 14.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        '${_pendingLeaves.length}',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 32.sp,
                          color: NeonTheme.neonYellow,
                        ),
                      ),
                    ],
                  ),
                ),

                // Leave Requests List
                if (_pendingLeaves.isEmpty)
                  Container(
                    padding: EdgeInsets.all(40.w),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.check_circle_rounded, size: 48.sp, color: NeonTheme.neonGreen),
                          SizedBox(height: 16.h),
                          Text(
                            'No pending leave requests',
                            style: TextStyle(fontSize: 16.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _pendingLeaves.length,
                    itemBuilder: (context, index) {
                      final leave = _pendingLeaves[index];
                      return _buildLeaveCard(leave);
                    },
                  ),
              ],
            ),
          ),
        );
      }),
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

    // Get initials for avatar
    final initials = trainerName.isNotEmpty
        ? trainerName.split(' ').map((n) => n.isNotEmpty ? n[0].toUpperCase() : '').take(2).join()
        : '?';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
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
                    Text(
                      trainerName,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: NeonTheme.neonYellow.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8.r),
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
          Container(height: 1, color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 16.sp, color: NeonTheme.neonBlue),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  '${formatDate(startDate)} - ${formatDate(endDate)}',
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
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

