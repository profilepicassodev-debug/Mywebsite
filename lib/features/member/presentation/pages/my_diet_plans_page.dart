import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
// Removed lucide_icons - using Material Icons instead
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class MyDietPlansPage extends StatefulWidget {
  const MyDietPlansPage({super.key});

  @override
  State<MyDietPlansPage> createState() => _MyDietPlansPageState();
}

class _MyDietPlansPageState extends State<MyDietPlansPage> {
  final RxList<dynamic> _dietPlans = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;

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

      // Fetch diet plans assigned to member
      try {
        final response = await api.nutritionistApi.getNutritionPlans();
        // Filter plans assigned to this member
        List<dynamic> allPlans = [];
        if (response is List) {
          allPlans = response;
        } else {
          try {
            final mapResponse = response as Map;
            final data = mapResponse['data'];
            if (data != null && data is List) {
              allPlans = data as List;
            }
          } catch (e) {
            allPlans = [];
          }
        }
        _dietPlans.value = allPlans.where((plan) => plan['member_id'] == memberId).toList();
      } catch (e) {
        _dietPlans.value = [];
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch diet plans: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'My Diet Plans',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: [
          IconButton(
            onPressed: _fetchDietPlans,
            icon: Icon(Icons.refresh_rounded, size: 24.sp),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_dietPlans.isEmpty)
                GlassCard.strong(
                  padding: EdgeInsets.all(40.w),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.restaurant_menu_rounded, size: 48.sp, color: AppTheme.mediumGray),
                        SizedBox(height: 16.h),
                        Text(
                          'No diet plans assigned',
                          style: AppTheme.bodyLarge.copyWith(color: AppTheme.darkGray),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Contact your nutritionist to get a diet plan',
                          style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _dietPlans.length,
                  itemBuilder: (context, index) {
                    final plan = _dietPlans[index];
                    return _buildDietPlanCard(plan);
                  },
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildDietPlanCard(Map<String, dynamic> plan) {
    final planName = plan['name'] ?? plan['title'] ?? 'Diet Plan';
    final nutritionistName = plan['nutritionist_name'] ?? 'Nutritionist';
    final startDate = plan['start_date'] ?? plan['created_at'];
    final meals = plan['meals'] ?? [];

    return GlassCard.strong(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50.w,
                height: 50.w,
                decoration: BoxDecoration(
                  color: AppTheme.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                ),
                child: Icon(Icons.restaurant_menu_rounded, color: AppTheme.success, size: 24.sp),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      planName,
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    Text(
                      'By $nutritionistName',
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (startDate != null) ...[
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded, size: 16.sp, color: AppTheme.mediumGray),
                SizedBox(width: 8.w),
                Text(
                  'Started: ${DateFormat('MMM dd, yyyy').format(DateTime.parse(startDate.toString()))}',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray),
                ),
              ],
            ),
          ],
          if (meals.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              '${meals.length} meals per day',
              style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
          SizedBox(height: 12.h),
          GlassButton(
            onPressed: () {
              Get.snackbar('Info', 'View detailed diet plan coming soon');
            },
            label: 'View Plan',
            icon: Icons.visibility_rounded,
            variant: GlassButtonVariant.secondary,
          ),
        ],
      ),
    );
  }
}

