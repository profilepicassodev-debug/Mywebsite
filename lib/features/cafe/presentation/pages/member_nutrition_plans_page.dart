import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class MemberNutritionPlansPage extends StatefulWidget {
  const MemberNutritionPlansPage({super.key});

  @override
  State<MemberNutritionPlansPage> createState() => _MemberNutritionPlansPageState();
}

class _MemberNutritionPlansPageState extends State<MemberNutritionPlansPage> {
  List<Map<String, dynamic>> _plans = [];
  List<Map<String, dynamic>> _filteredPlans = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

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
      final apiService = api.ApiService();
      final response = await apiService.get('/cafe/member-nutrition-plans');
      final data = apiService.handleResponse(response);
      List<Map<String, dynamic>> plansList = [];
      if (data is Map<String, dynamic>) {
        final plansData = data['data'];
        if (plansData is List) {
          plansList = (plansData as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      } else if (data is List) {
        plansList = (data as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      }
        setState(() {
          _plans = plansList;
          _filteredPlans = plansList;
        });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch plans');
    } finally {
      setState(() => _loading = false);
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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Member Nutrition Plans',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(color: NeonTheme.neonGreen),
            )
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                    hintText: 'Search plans...',
                        hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                        prefixIcon: Icon(Icons.search_rounded, color: Colors.black, size: 22.sp),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _filteredPlans.isEmpty
                      ? Center(
                          child: Container(
                            padding: EdgeInsets.all(40.w),
                            decoration: NeonTheme.modernCard(),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.restaurant_menu_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: 16.h),
                                Text(
                                  'No plans found',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    color: NeonTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchPlans,
                          color: NeonTheme.neonGreen,
                          backgroundColor: NeonTheme.bgCard,
                          child: ListView.builder(
                            itemCount: _filteredPlans.length,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemBuilder: (context, index) {
                              return _buildPlanCard(_filteredPlans[index]);
                            },
                          ),
                        ),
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
