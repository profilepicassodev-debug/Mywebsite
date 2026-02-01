import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';

class ManagerApprovalPage extends StatefulWidget {
  const ManagerApprovalPage({super.key});

  @override
  State<ManagerApprovalPage> createState() => _ManagerApprovalPageState();
}

class _ManagerApprovalPageState extends State<ManagerApprovalPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  List<Map<String, dynamic>> _pendingPlans = [];
  String _filter = 'pending'; // pending, approved, rejected

  @override
  void initState() {
    super.initState();
    _fetchPlans();
  }

  Future<void> _fetchPlans() async {
    setState(() => _loading = true);
    try {
      // Backend: GET /nutrition/plans/pending-approval
      final response = await _apiService.get('/nutrition/plans/pending-approval');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _pendingPlans = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch plans');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _handleApproval(String planId, String action) async {
    try {
      final response = await _apiService.post(
        // Backend: POST /nutrition/plan/{plan_id}/approve
        '/nutrition/plan/$planId/approve',
        body: {'action': action},
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Plan ${action == 'approve' ? 'approved' : 'rejected'}');
        _fetchPlans();
      } else {
        Get.snackbar('Error', 'Failed to ${action} plan');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to ${action} plan');
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredPlans = _pendingPlans.where((plan) {
      if (_filter == 'pending') return plan['status'] == 'pending_approval';
      if (_filter == 'approved') return plan['status'] == 'approved';
      if (_filter == 'rejected') return plan['status'] == 'rejected';
      return true;
    }).toList();

    final pendingCount = _pendingPlans.where((p) => p['status'] == 'pending_approval').length;
    final approvedCount = _pendingPlans.where((p) => p['status'] == 'approved').length;

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchPlans,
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
                                color: NeonTheme.neonYellow.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.verified_rounded,
                                color: NeonTheme.neonYellow,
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
                                    'MANAGER APPROVAL',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Approve nutrition plans',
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
                    // Stats
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: PremiumStatCard(
                                title: 'Pending',
                                value: '$pendingCount',
                                icon: Icons.pending_rounded,
                                accentColor: NeonTheme.neonYellow,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: PremiumStatCard(
                                title: 'Approved',
                                value: '$approvedCount',
                                icon: Icons.check_circle_rounded,
                                accentColor: NeonTheme.neonGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Filter Tabs
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _filter = 'pending'),
                                child: Container(
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: _filter == 'pending'
                                        ? NeonTheme.neonYellow.withOpacity(0.2)
                                        : NeonTheme.bgCard,
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: _filter == 'pending'
                                          ? NeonTheme.neonYellow
                                          : NeonTheme.bgCardLight,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '${_pendingPlans.where((p) => p['status'] == 'pending_approval').length}',
                                        style: TextStyle(
                                          fontSize: 24.sp,
                                          fontWeight: FontWeight.w900,
                                          color: _filter == 'pending'
                                              ? NeonTheme.neonYellow
                                              : Colors.white,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        'Pending',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w700,
                                          color: _filter == 'pending'
                                              ? NeonTheme.neonYellow
                                              : NeonTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _filter = 'approved'),
                                child: Container(
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: _filter == 'approved'
                                        ? NeonTheme.neonGreen.withOpacity(0.2)
                                        : NeonTheme.bgCard,
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: _filter == 'approved'
                                          ? NeonTheme.neonGreen
                                          : NeonTheme.bgCardLight,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '${_pendingPlans.where((p) => p['status'] == 'approved').length}',
                                        style: TextStyle(
                                          fontSize: 24.sp,
                                          fontWeight: FontWeight.w900,
                                          color: _filter == 'approved'
                                              ? NeonTheme.neonGreen
                                              : Colors.white,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        'Approved',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w700,
                                          color: _filter == 'approved'
                                              ? NeonTheme.neonGreen
                                              : NeonTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _filter = 'rejected'),
                                child: Container(
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: _filter == 'rejected'
                                        ? NeonTheme.neonRed.withOpacity(0.2)
                                        : NeonTheme.bgCard,
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: _filter == 'rejected'
                                          ? NeonTheme.neonRed
                                          : NeonTheme.bgCardLight,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '${_pendingPlans.where((p) => p['status'] == 'rejected').length}',
                                        style: TextStyle(
                                          fontSize: 24.sp,
                                          fontWeight: FontWeight.w900,
                                          color: _filter == 'rejected'
                                              ? NeonTheme.neonRed
                                              : Colors.white,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        'Rejected',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w700,
                                          color: _filter == 'rejected'
                                              ? NeonTheme.neonRed
                                              : NeonTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Plans List Section
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Text(
                          'NUTRITION PLANS',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Plans List
                    filteredPlans.isEmpty
                        ? SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                              child: PremiumCard(
                                padding: EdgeInsets.all(40.w),
                                borderRadius: 20.0,
                                accentColor: NeonTheme.neonYellow,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.description_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                    SizedBox(height: 20.h),
                                    Text(
                                      'No plans',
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
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildPlanCard(filteredPlans[index]),
                                );
                              },
                              childCount: filteredPlans.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPlanCard(Map<String, dynamic> plan) {
    final status = plan['status'] ?? 'pending';
    final statusColor = status == 'approved'
        ? NeonTheme.neonGreen
        : status == 'rejected'
            ? NeonTheme.neonRed
            : NeonTheme.neonYellow;
    final subtitle = 'Member: ${plan['member_name'] ?? 'Unknown'} • Plan: ${plan['plan_name'] ?? 'N/A'}';

    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 20.0,
      accentColor: statusColor,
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
                      plan['plan_name'] ?? 'Nutrition Plan',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      subtitle,
                      style: TextStyle(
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
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: statusColor.withOpacity(0.5)),
                ),
                child: Text(
                  status.toUpperCase().replaceAll('_', ' '),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          if (status == 'pending_approval') ...[
            SizedBox(height: 16.h),
            Divider(color: NeonTheme.bgCardLight),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handleApproval(plan['id'].toString(), 'approve'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NeonTheme.neonGreen,
                      foregroundColor: Colors.black,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    child: Text('Approve', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handleApproval(plan['id'].toString(), 'reject'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NeonTheme.neonRed,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    child: Text('Reject', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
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

