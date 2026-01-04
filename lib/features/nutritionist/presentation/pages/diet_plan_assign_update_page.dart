import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Assign/Update Diet Plan',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: _fetching
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : RefreshIndicator(
              onRefresh: _fetchData,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Member',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 12.h),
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
                            'Plan Version',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 12.h),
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
