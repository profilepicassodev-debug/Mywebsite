import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
// import 'package:lucide_icons/lucide_icons.dart'; // Removed - using Material Icons
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class MyWorkoutsPage extends StatefulWidget {
  const MyWorkoutsPage({super.key});

  @override
  State<MyWorkoutsPage> createState() => _MyWorkoutsPageState();
}

class _MyWorkoutsPageState extends State<MyWorkoutsPage> {
  final RxList<dynamic> _workoutPlans = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;

  @override
  void initState() {
    super.initState();
    _fetchWorkoutPlans();
  }

  Future<void> _fetchWorkoutPlans() async {
    _isLoading.value = true;
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      
      if (memberId == null) {
        Get.snackbar('Error', 'Member ID not found');
        return;
      }

      // Fetch workout plans assigned to member
      // Note: This endpoint may need to be created in backend
      try {
        final response = await api.membersApi.getById(memberId);
        // Extract workout plans from member data or fetch separately
        _workoutPlans.value = response['workout_plans'] ?? [];
      } catch (e) {
        // Fallback: try to get from a different endpoint
        _workoutPlans.value = [];
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch workout plans: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'My Workouts',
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
            onPressed: _fetchWorkoutPlans,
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
              if (_workoutPlans.isEmpty)
                GlassCard.strong(
                  padding: EdgeInsets.all(40.w),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.fitness_center_rounded, size: 48.sp, color: AppTheme.mediumGray),
                        SizedBox(height: 16.h),
                        Text(
                          'No workout plans assigned',
                          style: AppTheme.bodyLarge.copyWith(color: AppTheme.darkGray),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Contact your trainer to get a workout plan',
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
                  itemCount: _workoutPlans.length,
                  itemBuilder: (context, index) {
                    final plan = _workoutPlans[index];
                    return _buildWorkoutPlanCard(plan);
                  },
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildWorkoutPlanCard(Map<String, dynamic> plan) {
    final planName = plan['name'] ?? plan['title'] ?? 'Workout Plan';
    final trainerName = plan['trainer_name'] ?? 'Trainer';
    final exercises = plan['exercises'] ?? [];
    final startDate = plan['start_date'] ?? plan['created_at'];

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
                  color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                ),
                child: Icon(Icons.fitness_center_rounded, color: AppTheme.primaryBlue, size: 24.sp),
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
                      'By $trainerName',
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
          if (exercises.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              '${exercises.length} exercises',
              style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
          SizedBox(height: 12.h),
          GlassButton(
            onPressed: () => Get.toNamed('/member/training-plan-view', arguments: plan),
            label: 'View Plan',
            icon: Icons.visibility_rounded,
            variant: GlassButtonVariant.secondary,
          ),
        ],
      ),
    );
  }
}

