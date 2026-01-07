import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/neon_theme.dart';

class MyWorkoutsPage extends StatefulWidget {
  const MyWorkoutsPage({super.key});

  @override
  State<MyWorkoutsPage> createState() => _MyWorkoutsPageState();
}

class _MyWorkoutsPageState extends State<MyWorkoutsPage> with SingleTickerProviderStateMixin {
  final RxList<dynamic> _workoutCards = <dynamic>[].obs;
  final RxList<dynamic> _trainingPlans = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    _isLoading.value = true;
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      
      if (memberId == null) {
        Get.snackbar('Error', 'Member ID not found');
        return;
      }

      // Fetch workout cards
      try {
        final workoutResponse = await api.frontDeskApi.getWorkoutCards(
          params: {'member_id': memberId},
        );
        List<dynamic> workoutList = [];
        if (workoutResponse is List) {
          workoutList = workoutResponse.map((e) => e as Map<String, dynamic>).toList();
        } else if (workoutResponse is Map) {
          final responseMap = workoutResponse as Map<String, dynamic>;
          final data = responseMap['data'];
          if (data != null && data is List) {
            workoutList = data.map((e) => e as Map<String, dynamic>).toList();
          }
        }
        // Sort by status (active first) and date
        workoutList.sort((a, b) {
          final statusA = (a['status'] ?? '').toString().toLowerCase();
          final statusB = (b['status'] ?? '').toString().toLowerCase();
          if (statusA == 'active' && statusB != 'active') return -1;
          if (statusA != 'active' && statusB == 'active') return 1;
          return 0;
        });
        _workoutCards.value = workoutList;
      } catch (e) {
        print('Error fetching workout cards: $e');
        _workoutCards.value = [];
      }

      // Fetch training plans
      try {
        final trainingResponse = await api.trainerApi.getTrainingPlans(
          params: {'member_id': memberId},
        );
        List<dynamic> trainingList = [];
        if (trainingResponse is List) {
          trainingList = trainingResponse.map((e) => e as Map<String, dynamic>).toList();
        } else if (trainingResponse is Map) {
          final responseMap = trainingResponse as Map<String, dynamic>;
          final data = responseMap['data'];
          if (data != null && data is List) {
            trainingList = data.map((e) => e as Map<String, dynamic>).toList();
          }
        }
        _trainingPlans.value = trainingList;
      } catch (e) {
        print('Error fetching training plans: $e');
        _trainingPlans.value = [];
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch workouts: $e');
    } finally {
      _isLoading.value = false;
    }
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
                      NeonTheme.neonPink.withOpacity(0.3),
                      NeonTheme.neonOrange.withOpacity(0.3),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: NeonTheme.neonPink.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.sports_gymnastics,
                        color: NeonTheme.neonPink,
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
                            'MY WORKOUTS',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Your training programs & cards',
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

            // Tabs
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                child: Container(
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: NeonTheme.neonGreen.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: NeonTheme.neonGreen,
                    unselectedLabelColor: NeonTheme.textSecondary,
                    labelStyle: NeonTheme.labelMedium.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: NeonTheme.labelMedium.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: const [
                      Tab(text: 'Workout Cards'),
                      Tab(text: 'Training Plans'),
                    ],
                  ),
                ),
              ),
            ),

            // Tab Content
            SliverFillRemaining(
              hasScrollBody: false,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildWorkoutCardsView(),
                  _buildTrainingPlansView(),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildWorkoutCardsView() {
    return RefreshIndicator(
      onRefresh: _fetchData,
      color: NeonTheme.neonGreen,
      backgroundColor: NeonTheme.bgCard,
      child: Obx(() {
        if (_workoutCards.isEmpty) {
          return _buildEmptyState(
            'No Workout Cards',
            'Contact your trainer to get workout cards assigned',
            Icons.sports_gymnastics,
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(20.w),
          itemCount: _workoutCards.length,
          itemBuilder: (context, index) {
            final card = _workoutCards[index];
            return Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: _buildWorkoutCard(card),
            );
          },
        );
      }),
    );
  }

  Widget _buildTrainingPlansView() {
    return RefreshIndicator(
      onRefresh: _fetchData,
      color: NeonTheme.neonGreen,
      backgroundColor: NeonTheme.bgCard,
      child: Obx(() {
        if (_trainingPlans.isEmpty) {
          return _buildEmptyState(
            'No Training Plans',
            'Contact your trainer to get a training plan assigned',
            Icons.directions_run_outlined,
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(20.w),
          itemCount: _trainingPlans.length,
          itemBuilder: (context, index) {
            final plan = _trainingPlans[index];
            return Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: _buildTrainingPlanCard(plan),
            );
          },
        );
      }),
    );
  }

  Widget _buildWorkoutCard(dynamic card) {
    final cardName = card['card_name'] ?? card['name'] ?? 'Workout Card';
    final status = (card['status'] ?? 'active').toString().toLowerCase();
    final issueDate = card['issue_date'] ?? card['created_at'];
    final expiryDate = card['expiry_date'] ?? card['expiry'];
    final sessionsUsed = (card['sessions_used'] ?? 0) as num;
    final totalSessions = (card['total_sessions'] ?? 0) as num;
    final progress = totalSessions > 0 ? (sessionsUsed.toDouble() / totalSessions.toDouble()) : 0.0;
    
    Color statusColor = NeonTheme.neonGreen;
    String statusText = 'ACTIVE';
    if (status == 'expired' || status == 'completed') {
      statusColor = NeonTheme.textTertiary;
      statusText = 'EXPIRED';
    } else if (status == 'pending') {
      statusColor = NeonTheme.neonYellow;
      statusText = 'PENDING';
    }

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.memberWorkoutCardDetail, arguments: card),
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: NeonTheme.modernCard(
          accentColor: statusColor,
          borderRadius: 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cardName,
                        style: NeonTheme.headlineSmall.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(100.r),
                              border: Border.all(color: statusColor.withOpacity(0.5)),
                            ),
                            child: Text(
                              statusText,
                              style: NeonTheme.labelSmall.copyWith(
                                fontSize: 10.sp,
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 60.w,
                  height: 60.w,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [statusColor, statusColor.withOpacity(0.7)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.sports_gymnastics,
                    color: Colors.white,
                    size: 28.sp,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 20.h),
            
            // Progress Bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: NeonTheme.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        color: NeonTheme.textSecondary,
                      ),
                    ),
                    Text(
                      '${sessionsUsed.toInt()} / ${totalSessions.toInt()} sessions',
                      style: NeonTheme.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100.r),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8.h,
                    backgroundColor: NeonTheme.bgCardLight,
                    valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '${(progress * 100).toStringAsFixed(0)}% Complete',
                  style: NeonTheme.labelSmall.copyWith(
                    fontSize: 10.sp,
                    color: NeonTheme.textSecondary,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 20.h),
            
            // Dates
            Row(
              children: [
                Expanded(
                  child: _buildDateInfo(
                    'Issue Date',
                    issueDate != null ? _formatDate(issueDate.toString()) : 'N/A',
                    Icons.calendar_today_rounded,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildDateInfo(
                    'Expiry Date',
                    expiryDate != null ? _formatDate(expiryDate.toString()) : 'N/A',
                    Icons.event_rounded,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 16.h),
            
            // Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Get.toNamed(AppRoutes.memberWorkoutCardDetail, arguments: card),
                icon: Icon(Icons.visibility_rounded, size: 18.sp),
                label: Text(
                  'View Details',
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: statusColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrainingPlanCard(dynamic plan) {
    final planName = plan['name'] ?? plan['title'] ?? 'Training Plan';
    final description = plan['description'] ?? 'Professional training plan';
    final difficulty = plan['difficulty'] ?? 'Intermediate';
    final duration = plan['duration_weeks'] ?? plan['duration'] ?? 0;
    final exercises = plan['exercises'] ?? plan['exercise_count'] ?? 0;

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.memberTrainingPlan, arguments: plan),
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: NeonTheme.modernCard(
          accentColor: NeonTheme.neonPurple,
          borderRadius: 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [NeonTheme.neonPurple, NeonTheme.neonPurple.withOpacity(0.7)],
                    ),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.directions_run_rounded,
                    color: Colors.white,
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
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4.h),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonPurple.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Text(
                          difficulty.toUpperCase(),
                          style: NeonTheme.labelSmall.copyWith(
                            fontSize: 9.sp,
                            color: NeonTheme.neonPurple,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 16.h),
            
            // Description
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
            
            SizedBox(height: 20.h),
            
            // Stats
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    Icons.calendar_today_rounded,
                    '$duration weeks',
                    'Duration',
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildStatItem(
                    Icons.sports_gymnastics,
                    '$exercises',
                    'Exercises',
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 16.h),
            
            // Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Get.toNamed(AppRoutes.memberTrainingPlan, arguments: plan),
                icon: Icon(Icons.play_arrow_rounded, size: 18.sp),
                label: Text(
                  'Start Training',
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: NeonTheme.neonPurple,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateInfo(String label, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCardLight,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14.sp, color: NeonTheme.textSecondary),
              SizedBox(width: 6.w),
              Text(
                label,
                style: NeonTheme.labelSmall.copyWith(
                  fontSize: 10.sp,
                  color: NeonTheme.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            value,
            style: NeonTheme.bodyMedium.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCardLight,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20.sp, color: NeonTheme.neonPurple),
          SizedBox(height: 8.h),
          Text(
            value,
            style: NeonTheme.titleMedium.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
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
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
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
              child: Icon(icon, size: 64.sp, color: NeonTheme.textTertiary),
            ),
            SizedBox(height: 24.h),
            Text(
              title,
              style: NeonTheme.headlineSmall.copyWith(
                fontSize: 20.sp,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              subtitle,
              style: NeonTheme.bodyMedium.copyWith(
                fontSize: 14.sp,
                color: NeonTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }
}
