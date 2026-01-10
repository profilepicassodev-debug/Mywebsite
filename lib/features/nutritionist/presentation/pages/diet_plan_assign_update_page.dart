import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_card.dart';

class DietPlanAssignUpdatePage extends StatefulWidget {
  const DietPlanAssignUpdatePage({super.key});

  @override
  State<DietPlanAssignUpdatePage> createState() => _DietPlanAssignUpdatePageState();
}

class _DietPlanAssignUpdatePageState extends State<DietPlanAssignUpdatePage> {
  List<Map<String, dynamic>> _members = [];
  List<Map<String, dynamic>> _plans = [];
  String? _selectedMemberId;
  String? _selectedPlanId;
  bool _loading = false;
  bool _fetching = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _fetching = true);
    try {
      final [membersRes, plansRes] = await Future.wait([
        api.membersApi.getAll(params: {'limit': '10000', 'page': '1'}).catchError((e) => []),
        api.nutritionistApi.getNutritionPlans().catchError((e) => []),
      ]);

      List<Map<String, dynamic>> membersList = [];
      if (membersRes is List) {
        membersList = (membersRes as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      }

      List<Map<String, dynamic>> plansList = [];
      if (plansRes is List) {
        plansList = (plansRes as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      }

      setState(() {
        _members = membersList;
        _plans = plansList;
        _fetching = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch data');
      setState(() => _fetching = false);
    }
  }

  Future<void> _assign() async {
    if (_selectedMemberId == null || _selectedPlanId == null) {
      Get.snackbar('Error', 'Please select both member and plan');
      return;
    }

    setState(() => _loading = true);
    try {
      final response = await api.dietApi.create({
        'member_id': _selectedMemberId,
        'plan_id': _selectedPlanId,
        'assigned_at': DateTime.now().toIso8601String(),
      });

      Get.snackbar('Success', 'Plan assigned/updated successfully');
      setState(() {
        _selectedMemberId = null;
        _selectedPlanId = null;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to assign plan');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _fetching
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : CustomScrollView(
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
                              color: NeonTheme.neonPurple.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(
                              Icons.restaurant_menu_rounded,
                              color: NeonTheme.neonPurple,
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
                                  'ASSIGN/UPDATE DIET PLAN',
                                  style: NeonTheme.headlineSmall.copyWith(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w900,
                                    height: 1.2,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  'Assign diet plans to members',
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
                  // Form Section
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                      child: PremiumCard(
                        padding: EdgeInsets.all(20.w),
                        borderRadius: 20.0,
                        accentColor: NeonTheme.neonPurple,
                        enableGlow: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Select Member',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: DropdownButtonFormField<String>(
                                value: _selectedMemberId,
                                isExpanded: true,
                                style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                decoration: InputDecoration(
                                  hintText: 'Select member',
                                  hintStyle: TextStyle(color: Colors.black54),
                                  prefixIcon: Icon(Icons.person_rounded, color: Colors.black),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                                ),
                                dropdownColor: Colors.white,
                                items: _members.map((member) {
                                  return DropdownMenuItem<String>(
                                    value: member['id']?.toString(),
                                    child: Text(
                                      '${member['name'] ?? 'Unknown'} (${member['id'] ?? 'N/A'})',
                                      style: TextStyle(color: Colors.black),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) => setState(() => _selectedMemberId = value),
                              ),
                            ),
                            SizedBox(height: 24.h),
                            Text(
                              'Select Plan',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: DropdownButtonFormField<String>(
                                value: _selectedPlanId,
                                isExpanded: true,
                                style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                decoration: InputDecoration(
                                  hintText: 'Select plan version',
                                  hintStyle: TextStyle(color: Colors.black54),
                                  prefixIcon: Icon(Icons.restaurant_menu_rounded, color: Colors.black),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                                ),
                                dropdownColor: Colors.white,
                                items: _plans.map((plan) {
                                  final name = plan['name'] ?? 'Unknown Plan';
                                  final version = plan['version'] ?? '';
                                  final date = plan['created_at'] != null
                                      ? DateTime.tryParse(plan['created_at'].toString())
                                      : null;
                                  final dateStr = date != null
                                      ? ' - ${date.day}/${date.month}/${date.year}'
                                      : '';
                                  return DropdownMenuItem<String>(
                                    value: plan['id']?.toString(),
                                    child: Text(
                                      '$name${version.isNotEmpty ? ' v$version' : ''}$dateStr',
                                      style: TextStyle(color: Colors.black),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) => setState(() => _selectedPlanId = value),
                              ),
                            ),
                            SizedBox(height: 32.h),
                            ElevatedButton(
                            onPressed: _loading ? null : _assign,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: NeonTheme.neonGreen,
                              foregroundColor: Colors.black,
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              minimumSize: Size(double.infinity, 50.h),
                            ),
                            child: _loading
                                ? SizedBox(
                                    height: 20.h,
                                    width: 20.w,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                                    ),
                                  )
                                : Text(
                                    'Assign/Update',
                                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
