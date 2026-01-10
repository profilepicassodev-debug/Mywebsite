import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class CafeMealServedPage extends StatefulWidget {
  const CafeMealServedPage({super.key});

  @override
  State<CafeMealServedPage> createState() => _CafeMealServedPageState();
}

class _CafeMealServedPageState extends State<CafeMealServedPage> {
  List<Map<String, dynamic>> _meals = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchMeals();
  }

  Future<void> _fetchMeals() async {
    setState(() => _loading = true);
    try {
      final apiService = api.ApiService();
      final response = await apiService.get('/cafe/meals-served');
      final data = apiService.handleResponse(response);
      List<Map<String, dynamic>> mealsList = [];
      if (data is Map<String, dynamic>) {
        final mealsData = data['data'];
        if (mealsData is List) {
          mealsList = (mealsData as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      } else if (data is List) {
        mealsList = (data as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      }
      setState(() {
        _meals = mealsList;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch meals');
      setState(() => _loading = false);
    }
  }

  Future<void> _updateMealStatus(int index, bool served) async {
    try {
      final meal = _meals[index];
      final apiService = api.ApiService();
      final response = await apiService.patch(
        '/cafe/meals-served/${meal['id']}',
        body: {'served': served},
      );
      final result = apiService.handleResponse(response);
      if (result['success'] != false) {
        setState(() {
          _meals[index]['served'] = served;
        });
        Get.snackbar('Success', served ? 'Meal marked as served' : 'Meal marked as pending', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to update meal status');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchMeals,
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
                                color: NeonTheme.neonGreen.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.restaurant_menu_rounded,
                                color: NeonTheme.neonGreen,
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
                                    'MARK MEALS SERVED',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Update meal status',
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
                    // Meals List
                    _meals.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonGreen,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.restaurant_menu_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No meals found',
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
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildMealCard(_meals[index], index),
                                );
                              },
                              childCount: _meals.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildMealCard(Map<String, dynamic> meal, int index) {
    final isServed = meal['served'] ?? false;
    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 20.0,
      accentColor: isServed ? NeonTheme.neonGreen : NeonTheme.neonYellow,
      enableGlow: true,
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        secondary: Container(
          width: 40.w,
          height: 40.w,
          decoration: BoxDecoration(
            color: (isServed ? NeonTheme.neonGreen : NeonTheme.neonYellow).withOpacity(0.2),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(
            isServed ? Icons.check_circle_rounded : Icons.pending_rounded,
            color: isServed ? NeonTheme.neonGreen : NeonTheme.neonYellow,
            size: 24.sp,
          ),
        ),
        title: Text(
          meal['member']?.toString() ?? meal['member_name'] ?? 'Unknown Member',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        subtitle: Text(
          meal['meal']?.toString() ?? meal['meal_type'] ?? 'N/A',
          style: TextStyle(
            fontSize: 14.sp,
            color: NeonTheme.textSecondary,
          ),
        ),
        value: isServed,
        activeColor: NeonTheme.neonGreen,
        onChanged: (bool v) => _updateMealStatus(index, v),
      ),
    );
  }
}
