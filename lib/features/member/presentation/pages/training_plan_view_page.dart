import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';

class TrainingPlanViewPage extends StatefulWidget {
  const TrainingPlanViewPage({super.key});

  @override
  State<TrainingPlanViewPage> createState() => _TrainingPlanViewPageState();
}

class _TrainingPlanViewPageState extends State<TrainingPlanViewPage> {
  final RxMap<String, dynamic> _plan = <String, dynamic>{}.obs;
  final RxBool _isLoading = true.obs;
  String? _planId;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args != null) {
      if (args is Map) {
        _plan.value = Map<String, dynamic>.from(args);
        _planId = args['id']?.toString();
      } else if (args is String) {
        _planId = args;
      }
    }
    if (_planId != null) {
      _fetchPlan();
    } else {
      _isLoading.value = false;
    }
  }

  Future<void> _fetchPlan() async {
    if (_planId == null) return;
    _isLoading.value = true;
    try {
      final response = await api.trainerApi.getTrainingPlans(
        params: {'id': _planId!},
      );
      List<dynamic> plansList = [];
      if (response is List) {
        plansList = (response as List).map((e) => e as Map<String, dynamic>).toList();
      } else if (response is Map) {
        final data = (response as Map<String, dynamic>)['data'];
        if (data != null && data is List) {
          plansList = (data as List).map((e) => e as Map<String, dynamic>).toList();
        }
      }
      if (plansList.isNotEmpty) {
        _plan.value = plansList.first;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch training plan: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: NeonTheme.bgCard,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: NeonTheme.textPrimary, size: 20.sp),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'TRAINING PLAN',
          style: NeonTheme.titleLarge.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: NeonTheme.neonGreen),
          );
        }

        final planName = _plan['name'] ?? _plan['title'] ?? 'Training Plan';
        final trainerName = _plan['trainer_name'] ?? 'Trainer';
        final exercises = _plan['exercises'] ?? [];
        final description = _plan['description'] ?? '';
        final startDate = _plan['start_date'] ?? _plan['created_at'];

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Plan Header
            SliverAppBar(
              expandedHeight: 200.h,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/man-exercising-with-kettlebell-full-shot.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(color: NeonTheme.bgCard);
                      },
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.7),
                            Colors.black.withOpacity(0.9),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(24.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(12.w),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Icon(Icons.assignment_rounded, color: Colors.white, size: 24.sp),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text(
                                  planName,
                                  style: NeonTheme.headlineMedium.copyWith(
                                    fontSize: 22.sp,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'By $trainerName',
                            style: NeonTheme.bodyMedium.copyWith(
                              fontSize: 14.sp,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Description
                    if (description.isNotEmpty) ...[
                      Text(
                        'About This Plan',
                        style: NeonTheme.headlineSmall.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Container(
                        padding: EdgeInsets.all(20.w),
                        decoration: NeonTheme.modernCard(),
                        child: Text(
                          description,
                          style: NeonTheme.bodyMedium.copyWith(
                            fontSize: 14.sp,
                            color: NeonTheme.textSecondary,
                            height: 1.6,
                          ),
                        ),
                      ),
                      SizedBox(height: 24.h),
                    ],

                    // Exercises
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Exercises',
                          style: NeonTheme.headlineSmall.copyWith(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        Text(
                          '${exercises.length} exercises',
                          style: NeonTheme.bodyMedium.copyWith(
                            fontSize: 14.sp,
                            color: NeonTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
            ),

            // Exercises List
            Obx(() {
              if (exercises.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index >= exercises.length) return null;
                    return Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                      child: _buildExerciseCard(exercises[index], index + 1),
                    );
                  },
                  childCount: exercises.length,
                ),
              );
            }),
          ],
        );
      }),
    );
  }

  Widget _buildExerciseCard(dynamic exercise, int index) {
    final name = exercise['name'] ?? exercise['exercise_name'] ?? 'Exercise';
    final sets = exercise['sets'] ?? exercise['num_sets'] ?? 0;
    final reps = exercise['reps'] ?? exercise['num_reps'] ?? 0;
    final weight = exercise['weight'] ?? exercise['weight_kg'];
    final day = exercise['day'] ?? exercise['day_of_week'] ?? '';
    final notes = exercise['notes'] ?? exercise['description'] ?? '';

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: NeonTheme.modernCard(
        borderRadius: 16,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: NeonTheme.neonGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Center(
              child: Text(
                '$index',
                style: NeonTheme.titleMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  color: NeonTheme.neonGreen,
                ),
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: NeonTheme.titleMedium.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 12.w,
                  runSpacing: 8.h,
                  children: [
                    if (sets > 0)
                      _buildExerciseDetail('$sets sets', Icons.repeat_rounded, NeonTheme.neonBlue),
                    if (reps > 0)
                      _buildExerciseDetail('$reps reps', Icons.fitness_center_rounded, NeonTheme.neonGreen),
                    if (weight != null && weight > 0)
                      _buildExerciseDetail('${weight}kg', Icons.monitor_weight_rounded, NeonTheme.neonOrange),
                  ],
                ),
                if (day.isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                      SizedBox(width: 6.w),
                      Text(
                        day,
                        style: NeonTheme.bodySmall.copyWith(
                          fontSize: 12.sp,
                          color: NeonTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
                if (notes.isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Text(
                    notes,
                    style: NeonTheme.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: NeonTheme.textTertiary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseDetail(String text, IconData icon, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.sp, color: color),
        SizedBox(width: 4.w),
        Text(
          text,
          style: NeonTheme.bodySmall.copyWith(
            fontSize: 12.sp,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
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
              child: Icon(Icons.fitness_center_outlined, size: 64.sp, color: NeonTheme.textTertiary),
            ),
            SizedBox(height: 24.h),
            Text(
              'No exercises in this plan',
              style: NeonTheme.headlineSmall.copyWith(
                fontSize: 20.sp,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
