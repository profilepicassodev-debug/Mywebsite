import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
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
      final response = await _apiService.get('/nutritionist/plan-approvals');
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
        '/nutritionist/plan-approvals/$planId',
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

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Manager Approval',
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
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildFilterTab('pending', 'Pending', _pendingPlans.where((p) => p['status'] == 'pending_approval').length),
                      SizedBox(width: 8.w),
                      _buildFilterTab('approved', 'Approved', _pendingPlans.where((p) => p['status'] == 'approved').length),
                      SizedBox(width: 8.w),
                      _buildFilterTab('rejected', 'Rejected', _pendingPlans.where((p) => p['status'] == 'rejected').length),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'Nutrition Plans',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (filteredPlans.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.description_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No plans',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...filteredPlans.map((plan) => _buildPlanCard(plan)),
                ],
              ),
            ),
    );
  }

  Widget _buildFilterTab(String filter, String label, int count) {
    final isSelected = _filter == filter;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _filter = filter),
        child: GlassCard(
          padding: EdgeInsets.all(16.w),
          child: Column(
            children: [
              Text(
                '$count',
                style: AppTheme.headlineSmall.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 24.sp,
                  color: isSelected ? AppTheme.primaryBlue : AppTheme.darkGray,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                label,
                style: AppTheme.labelMedium.copyWith(
                  color: isSelected ? AppTheme.primaryBlue : AppTheme.mediumGray,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard(Map<String, dynamic> plan) {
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
                child: Icon(Icons.description, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan['member_name'] ?? 'Unknown Member',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Created by: ${plan['created_by'] ?? 'N/A'}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GlassBadge(
                label: plan['status'] ?? 'pending',
                variant: plan['status'] == 'approved'
                    ? BadgeVariant.success
                    : plan['status'] == 'rejected'
                        ? BadgeVariant.error
                        : BadgeVariant.warning,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          if (plan['status'] == 'pending_approval') ...[
            Row(
              children: [
                Expanded(
                  child: GlassButton.primary(
                    label: 'Approve',
                    icon: Icons.check_circle,
                    onPressed: () => _handleApproval(plan['id']?.toString() ?? plan['_id']?.toString() ?? '', 'approve'),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: GlassButton.secondary(
                    label: 'Reject',
                    icon: Icons.cancel,
                    onPressed: () => _handleApproval(plan['id']?.toString() ?? plan['_id']?.toString() ?? '', 'reject'),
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

