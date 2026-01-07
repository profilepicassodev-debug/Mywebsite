import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class MyDietPlansPage extends StatefulWidget {
  const MyDietPlansPage({super.key});

  @override
  State<MyDietPlansPage> createState() => _MyDietPlansPageState();
}

class _MyDietPlansPageState extends State<MyDietPlansPage> {
  final RxList<dynamic> _dietPlans = <dynamic>[].obs;
  final RxMap<String, dynamic> _selectedPlan = <String, dynamic>{}.obs;
  final RxBool _isLoading = true.obs;
  final RxString _selectedDay = 'today'.obs;

  @override
  void initState() {
    super.initState();
    _fetchDietPlans();
  }

  Future<void> _fetchDietPlans() async {
    _isLoading.value = true;
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      
      if (memberId == null) {
        Get.snackbar('Error', 'Member ID not found');
        return;
      }

      final response = await api.nutritionistApi.getNutritionPlans();
      List<dynamic> allPlans = [];
      if (response is List) {
        allPlans = response.map((e) => e as Map<String, dynamic>).toList();
      } else if (response is Map) {
        final responseMap = response as Map<String, dynamic>;
        final data = responseMap['data'];
        if (data != null && data is List) {
          allPlans = data.map((e) => e as Map<String, dynamic>).toList();
        }
      }
      
      // Filter by member_id if not already filtered by API
      final memberPlans = allPlans.where((plan) {
        final planMemberId = plan['member_id']?.toString();
        return planMemberId == memberId.toString();
      }).toList();
      
      _dietPlans.value = memberPlans;
      
      // Select first plan by default
      if (memberPlans.isNotEmpty) {
        _selectedPlan.value = memberPlans.first;
      }
    } catch (e) {
      _dietPlans.value = [];
      Get.snackbar('Error', 'Failed to fetch diet plans: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  List<Map<String, dynamic>> get _todayMeals {
    final plan = Map<String, dynamic>.from(_selectedPlan);
    if (plan.isEmpty) return [];
    
    // Get meals for today from plan
    final meals = plan['meals'] ?? plan['daily_meals'] ?? [];
    if (meals is List) {
      return meals.map((e) => e as Map<String, dynamic>).toList();
    }
    
    // Fallback: create sample meals
    return [
      {
        'type': 'Breakfast',
        'time': '08:00 AM',
        'name': 'Oatmeal with fruits',
        'calories': 350,
        'protein': 12,
        'carbs': 55,
        'fat': 8,
      },
      {
        'type': 'Lunch',
        'time': '01:00 PM',
        'name': 'Grilled chicken with vegetables',
        'calories': 450,
        'protein': 35,
        'carbs': 30,
        'fat': 15,
      },
      {
        'type': 'Snack',
        'time': '04:00 PM',
        'name': 'Protein shake',
        'calories': 200,
        'protein': 25,
        'carbs': 10,
        'fat': 5,
      },
      {
        'type': 'Dinner',
        'time': '07:00 PM',
        'name': 'Salmon with quinoa',
        'calories': 500,
        'protein': 40,
        'carbs': 45,
        'fat': 18,
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: NeonTheme.neonGreen),
          );
        }

        if (_dietPlans.isEmpty) {
          return _buildEmptyState();
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Aesthetic Header - Full Width
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      NeonTheme.neonGreen.withOpacity(0.3),
                      NeonTheme.neonBlue.withOpacity(0.3),
                    ],
                  ),
                ),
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
                            'MY DIET PLANS',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Your personalized nutrition guide',
                            style: NeonTheme.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                      onPressed: _fetchDietPlans,
                    ),
                  ],
                ),
              ),
            ),

            // Diet Plan Summary Card
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                child: Obx(() {
                  final plan = Map<String, dynamic>.from(_selectedPlan);
                  if (plan.isEmpty) return const SizedBox.shrink();
                  
                  final planName = plan['name'] ?? plan['title'] ?? 'Diet Plan';
                  final description = plan['description'] ?? 'Balanced nutrition plan';
                  final calories = plan['daily_calories'] ?? plan['calories'] ?? 1500;
                  final protein = plan['daily_protein'] ?? plan['protein'] ?? 120;
                  final carbs = plan['daily_carbs'] ?? plan['carbs'] ?? 150;
                  
                  return PremiumCard(
                    padding: EdgeInsets.zero,
                    accentColor: NeonTheme.neonGreen,
                    borderRadius: 20,
                    child: Container(
                      padding: EdgeInsets.all(24.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            NeonTheme.neonGreen.withOpacity(0.2),
                            NeonTheme.neonBlue.withOpacity(0.2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                        Row(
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
                                size: 24.sp,
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    planName,
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w800,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    description,
                                    style: NeonTheme.bodyMedium.copyWith(
                                      fontSize: 13.sp,
                                      color: NeonTheme.textSecondary,
                                      height: 1.4,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 24.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildNutritionStat('$calories', 'Calories', Icons.local_fire_department_rounded, NeonTheme.neonOrange),
                            _buildNutritionStat('${protein}g', 'Protein', Icons.fitness_center_rounded, NeonTheme.neonPink),
                            _buildNutritionStat('${carbs}g', 'Carbs', Icons.grain_rounded, NeonTheme.neonYellow),
                          ],
                        ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),

            // Today's Meals Section
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Today's Meals",
                          style: NeonTheme.headlineSmall.copyWith(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: NeonTheme.bgCard,
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                          child: Text(
                            DateFormat('dd MMM').format(DateTime.now()),
                            style: NeonTheme.labelMedium.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
            ),

            // Meal Cards
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final meals = _todayMeals;
                  if (index >= meals.length) return null;
                  
                  final meal = meals[index];
                  return Padding(
                    padding: EdgeInsets.fromLTRB(20.w, index == 0 ? 20.h : 0, 20.w, 16.h),
                    child: _buildMealCard(meal),
                  );
                },
                childCount: _todayMeals.length,
              ),
            ),

            // Plan Selection (if multiple plans)
            if (_dietPlans.length > 1)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Other Plans',
                        style: NeonTheme.headlineSmall.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      ..._dietPlans.where((p) {
                        final selected = Map<String, dynamic>.from(_selectedPlan);
                        return p['id'] != selected['id'] && p != selected;
                      }).map((plan) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: _buildPlanCard(plan),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }

  Widget _buildNutritionStat(String value, String label, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20.sp),
        ),
        SizedBox(height: 8.h),
        Text(
          value,
          style: NeonTheme.headlineSmall.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: color,
            height: 1.2,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: NeonTheme.bodySmall.copyWith(
            fontSize: 11.sp,
            color: NeonTheme.textSecondary,
            height: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildMealCard(Map<String, dynamic> meal) {
    final type = meal['type'] ?? 'Meal';
    final time = meal['time'] ?? '12:00 PM';
    final name = meal['name'] ?? meal['meal_name'] ?? 'Meal';
    final calories = (meal['calories'] ?? 0) as num;
    final protein = (meal['protein'] ?? 0) as num;
    final carbs = (meal['carbs'] ?? 0) as num;
    final fat = (meal['fat'] ?? 0) as num;

    Color mealColor = NeonTheme.neonGreen;
    IconData mealIcon = Icons.restaurant_rounded;
    
    if (type.toLowerCase().contains('breakfast')) {
      mealColor = NeonTheme.neonYellow;
      mealIcon = Icons.wb_sunny_rounded;
    } else if (type.toLowerCase().contains('lunch')) {
      mealColor = NeonTheme.neonOrange;
      mealIcon = Icons.lunch_dining_rounded;
    } else if (type.toLowerCase().contains('dinner')) {
      mealColor = NeonTheme.neonPurple;
      mealIcon = Icons.dinner_dining_rounded;
    } else if (type.toLowerCase().contains('snack')) {
      mealColor = NeonTheme.neonBlue;
      mealIcon = Icons.cookie_rounded;
    }

    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      accentColor: mealColor,
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: mealColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(mealIcon, color: mealColor, size: 24.sp),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type,
                      style: NeonTheme.titleMedium.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: mealColor,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      time,
                      style: NeonTheme.bodySmall.copyWith(
                        fontSize: 12.sp,
                        color: NeonTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [mealColor, mealColor.withOpacity(0.8)],
                  ),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_fire_department_rounded, 
                      color: Colors.white, size: 14.sp),
                    SizedBox(width: 4.w),
                    Text(
                      '$calories',
                      style: NeonTheme.labelSmall.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16.h),
          
          // Meal Name
          Text(
            name,
            style: NeonTheme.headlineSmall.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          
          SizedBox(height: 16.h),
          
          // Macros
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMacroItem('Protein', '${protein}g', NeonTheme.neonPink),
              _buildMacroItem('Carbs', '${carbs}g', NeonTheme.neonYellow),
              _buildMacroItem('Fat', '${fat}g', NeonTheme.neonOrange),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: NeonTheme.titleMedium.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w800,
            color: color,
            height: 1.2,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: NeonTheme.labelSmall.copyWith(
            fontSize: 10.sp,
            color: NeonTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildPlanCard(dynamic plan) {
    final planName = plan['name'] ?? plan['title'] ?? 'Diet Plan';
    final calories = plan['daily_calories'] ?? plan['calories'] ?? 0;
    
    return GestureDetector(
      onTap: () => _selectedPlan.value = plan,
      child: PremiumCard(
        padding: EdgeInsets.all(16.w),
        borderRadius: 16,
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
                size: 24.sp,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    planName,
                    style: NeonTheme.titleMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '$calories calories/day',
                    style: NeonTheme.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: NeonTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: NeonTheme.textSecondary,
              size: 24.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // Aesthetic Header - Full Width
        SliverToBoxAdapter(
          child: Container(
            padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  NeonTheme.neonGreen.withOpacity(0.3),
                  NeonTheme.neonBlue.withOpacity(0.3),
                ],
              ),
            ),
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
                        'MY DIET PLANS',
                        style: NeonTheme.headlineSmall.copyWith(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w900,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Your personalized nutrition guide',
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
        // Empty State Content
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.all(40.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(24.w),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.restaurant_menu_outlined,
                    size: 64.sp,
                    color: NeonTheme.textTertiary,
                  ),
                ),
                SizedBox(height: 24.h),
                Text(
                  'No Diet Plans',
                  style: NeonTheme.headlineSmall.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  'Contact your nutritionist to get a diet plan assigned',
                  style: NeonTheme.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    color: NeonTheme.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
