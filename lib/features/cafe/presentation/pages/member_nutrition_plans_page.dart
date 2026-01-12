import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class MemberNutritionPlansPage extends StatefulWidget {
  const MemberNutritionPlansPage({super.key});

  @override
  State<MemberNutritionPlansPage> createState() => _MemberNutritionPlansPageState();
}

class _MemberNutritionPlansPageState extends State<MemberNutritionPlansPage> {
  List<Map<String, dynamic>> _plans = [];
  List<Map<String, dynamic>> _filteredPlans = [];
  List<Map<String, dynamic>> _members = [];
  List<Map<String, dynamic>> _availablePlans = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  bool _showAssignModal = false;
  String? _selectedMemberId;
  String? _selectedPlanId;
  bool _assigning = false;

  @override
  void initState() {
    super.initState();
    _fetchPlans();
    _searchController.addListener(() {
      _onSearchChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchPlans() async {
    setState(() => _loading = true);
    try {
      final [plansResponse, membersResponse, nutritionPlansResponse] = await Future.wait([
        api.cafeApi.getMemberNutritionPlans().catchError((e) => []),
        api.membersApi.getAll(params: {'limit': '10000', 'page': '1'}).catchError((e) => []),
        api.nutritionistApi.getNutritionPlans().catchError((e) => []),
      ]);

      List<Map<String, dynamic>> plansList = [];
      if (plansResponse is List) {
        plansList = (plansResponse as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (plansResponse is Map) {
        final data = plansResponse['data'];
        if (data != null && data is List) {
          plansList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }

      List<Map<String, dynamic>> membersList = [];
      if (membersResponse is List) {
        membersList = (membersResponse as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (membersResponse is Map) {
        final data = membersResponse['data'];
        if (data != null && data is List) {
          membersList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }

      List<Map<String, dynamic>> nutritionPlansList = [];
      if (nutritionPlansResponse is List) {
        nutritionPlansList = (nutritionPlansResponse as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (nutritionPlansResponse is Map) {
        final data = nutritionPlansResponse['data'];
        if (data != null && data is List) {
          nutritionPlansList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }

      setState(() {
        _plans = plansList;
        _filteredPlans = plansList;
        _members = membersList;
        _availablePlans = nutritionPlansList;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch plans: ${e.toString()}');
      setState(() {
        _plans = [];
        _filteredPlans = [];
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _assignPlan() async {
    if (_selectedMemberId == null || _selectedPlanId == null) {
      Get.snackbar('Error', 'Please select both member and plan');
      return;
    }

    try {
      setState(() => _assigning = true);
      await api.cafeApi.assignNutritionPlan({
        'member_id': _selectedMemberId,
        'plan_id': _selectedPlanId,
      });
      Get.snackbar('Success', 'Nutrition plan assigned successfully', backgroundColor: NeonTheme.neonGreen, colorText: Colors.black);
      setState(() {
        _showAssignModal = false;
        _selectedMemberId = null;
        _selectedPlanId = null;
      });
      _fetchPlans();
    } catch (e) {
      Get.snackbar('Error', 'Failed to assign plan: ${e.toString()}');
    } finally {
      setState(() => _assigning = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredPlans = _plans;
      } else {
        _filteredPlans = _plans.where((plan) {
          final memberName = (plan['member_name'] ?? '').toString().toLowerCase();
          final planName = (plan['plan_name'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return memberName.contains(searchLower) || planName.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(color: NeonTheme.neonGreen),
              )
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
                                    'MEMBER NUTRITION PLANS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'View nutrition plans',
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
                    // Search Section
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.bgCard,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: NeonTheme.bgCardLight),
                          ),
                          child: TextField(
                            controller: _searchController,
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search plans...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonPurple, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Plans List
                    _filteredPlans.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonPurple,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.restaurant_menu_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No nutrition plans found',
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
                                final plan = _filteredPlans[index];
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: PremiumListCard(
                                    title: plan['plan_name'] ?? 'Unknown Plan',
                                    subtitle: 'Member: ${plan['member_name'] ?? 'N/A'}',
                                    leadingIcon: Icons.restaurant_menu_rounded,
                                    accentColor: NeonTheme.neonPurple,
                                    padding: EdgeInsets.all(20.w),
                                  ),
                                );
                              },
                              childCount: _filteredPlans.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAssignPlanDialog,
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text('Assign Plan', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
    );
  }

  void _showAssignPlanDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text('Assign Nutrition Plan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18.sp)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedMemberId,
                decoration: InputDecoration(
                  labelText: 'Member *',
                  labelStyle: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                  filled: true,
                  fillColor: NeonTheme.bgCardLight,
                ),
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
                items: _members.map((member) {
                  final memberId = (member['id'] ?? member['_id']).toString();
                  final memberName = '${member['first_name'] ?? ''} ${member['last_name'] ?? ''}'.trim();
                  return DropdownMenuItem<String>(
                    value: memberId,
                    child: Text(memberName, style: TextStyle(color: Colors.white)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedMemberId = value;
                  });
                },
              ),
              SizedBox(height: 16.h),
              DropdownButtonFormField<String>(
                value: _selectedPlanId,
                decoration: InputDecoration(
                  labelText: 'Nutrition Plan *',
                  labelStyle: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                  filled: true,
                  fillColor: NeonTheme.bgCardLight,
                ),
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
                items: _availablePlans.map((plan) {
                  final planId = (plan['id'] ?? plan['_id']).toString();
                  final planName = plan['name'] ?? plan['plan_name'] ?? 'Nutrition Plan';
                  return DropdownMenuItem<String>(
                    value: planId,
                    child: Text(planName, style: TextStyle(color: Colors.white)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPlanId = value;
                  });
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _showAssignModal = false;
                _selectedMemberId = null;
                _selectedPlanId = null;
              });
            },
            child: Text('Cancel', style: TextStyle(color: NeonTheme.textSecondary, fontSize: 14.sp)),
          ),
          ElevatedButton(
            onPressed: _assigning || _selectedMemberId == null || _selectedPlanId == null
                ? null
                : () {
                    Navigator.pop(context);
                    _assignPlan();
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: NeonTheme.neonGreen,
              foregroundColor: Colors.black,
            ),
            child: Text(_assigning ? 'Assigning...' : 'Assign', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(Map<String, dynamic> plan) {
    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonPurple),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: NeonTheme.iconContainer(NeonTheme.neonPurple),
            child: Icon(Icons.restaurant_menu_rounded, color: NeonTheme.neonPurple, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Member: ${plan['member_name'] ?? 'N/A'}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Plan: ${plan['plan_name'] ?? 'N/A'}',
                  style: TextStyle(
                    color: NeonTheme.textSecondary,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
