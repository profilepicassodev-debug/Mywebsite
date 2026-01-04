import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Mark Meals Served',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : RefreshIndicator(
              onRefresh: _fetchMeals,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: _meals.isEmpty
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
                              'No meals found',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.all(16.w),
                      itemCount: _meals.length,
                      separatorBuilder: (_, __) => SizedBox(height: 12.h),
                      itemBuilder: (_, int i) {
                        final Map<String, dynamic> r = _meals[i];
                        final served = r['served'] ?? false;
                        return Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: NeonTheme.modernCard(
                            accentColor: served ? NeonTheme.neonGreen : NeonTheme.neonYellow,
                          ),
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            secondary: Container(
                              width: 40.w,
                              height: 40.w,
                              decoration: NeonTheme.iconContainer(served ? NeonTheme.neonGreen : NeonTheme.neonYellow),
                              child: Icon(
                                served ? Icons.check_circle_rounded : Icons.pending_rounded,
                                color: served ? NeonTheme.neonGreen : NeonTheme.neonYellow,
                                size: 24.sp,
                              ),
                            ),
                            title: Text(
                              r['member']?.toString() ?? 'Unknown Member',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            subtitle: Text(
                              r['meal']?.toString() ?? 'N/A',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                            value: served,
                            activeColor: NeonTheme.neonGreen,
                            onChanged: (bool v) => _updateMealStatus(i, v),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
