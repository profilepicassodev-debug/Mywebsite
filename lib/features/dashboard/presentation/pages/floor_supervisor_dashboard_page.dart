import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/utils/realtime_refresh_mixin.dart';

class FloorSupervisorDashboardPage extends StatefulWidget {
  const FloorSupervisorDashboardPage({super.key});

  @override
  State<FloorSupervisorDashboardPage> createState() => _FloorSupervisorDashboardPageState();
}

class _FloorSupervisorDashboardPageState extends State<FloorSupervisorDashboardPage> 
    with SingleTickerProviderStateMixin, RealtimeRefreshMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  
  // Stats
  bool _loading = true;
  int _totalTrainers = 0;
  int _pendingLeaves = 0;
  int _approvedLeaves = 0;
  int _totalTargets = 0;
  int _totalWorkoutCards = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
    startAutoRefresh();
  }
  
  @override
  Future<void> fetchData() async {
    return _fetchStats();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _fetchStats() async {
    if (!mounted) return;
    setState(() => _loading = true);
    
    try {
      final results = await Future.wait([
        api.floorSupervisorApi.getTrainers().catchError((e) {
          print('⚠️ Trainers API error: $e');
          return <dynamic>[];
        }),
        api.floorSupervisorApi.getLeaveApplications(params: {'status': 'pending'}).catchError((e) {
          print('⚠️ Pending leaves API error: $e');
          return <dynamic>[];
        }),
        api.floorSupervisorApi.getLeaveApplications(params: {'status': 'approved'}).catchError((e) {
          print('⚠️ Approved leaves API error: $e');
          return <dynamic>[];
        }),
        api.floorSupervisorApi.getPTTargets().catchError((e) {
          print('⚠️ PT targets API error: $e');
          return <dynamic>[];
        }),
        api.floorSupervisorApi.getWorkoutCards().catchError((e) {
          print('⚠️ Workout cards API error: $e');
          return <dynamic>[];
        }),
      ]);
      
      final trainersList = results[0] is List ? results[0] as List : [];
      final pendingLeavesList = results[1] is List ? results[1] as List : [];
      final approvedLeavesList = results[2] is List ? results[2] as List : [];
      final targetsList = results[3] is List ? results[3] as List : [];
      final workoutCardsList = results[4] is List ? results[4] as List : [];
      
      setState(() {
        _totalTrainers = trainersList.length;
        _pendingLeaves = pendingLeavesList.length;
        _approvedLeaves = approvedLeavesList.length;
        _totalTargets = targetsList.length;
        _totalWorkoutCards = workoutCardsList.length;
        _loading = false;
      });
    } catch (e, stackTrace) {
      print('❌ Error fetching floor supervisor stats: $e');
      print('Stack trace: $stackTrace');
      if (mounted) {
        Get.snackbar(
          'Error',
          'Failed to load dashboard data. Please check your connection and try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.error.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      }
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return PremiumStatCard(
      title: title,
      value: value,
      icon: icon,
      accentColor: color,
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: PremiumCard(
        padding: EdgeInsets.all(16.w),
        borderRadius: 16.0,
        accentColor: color,
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: color, size: 24.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: color, size: 18.sp),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        titleSpacing: 0,
        leadingWidth: 80.w,
        leading: Padding(
          padding: EdgeInsets.only(left: NeonTheme.spacingLG),
          child: Image.asset(
            'assets/videos/TheXlGymlogo.png',
            width: 40.w,
            height: 40.w,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(Icons.supervisor_account_rounded, color: NeonTheme.neonBlue, size: 32.sp);
            },
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TheXL Gym', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(user?.name ?? 'Floor Supervisor', style: TextStyle(fontSize: 12.sp, color: Colors.white.withOpacity(0.7))),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Get.dialog(AlertDialog(
                backgroundColor: NeonTheme.bgCard,
                title: Text('Logout', style: TextStyle(color: Colors.white)),
                content: Text('Are you sure you want to logout?', style: TextStyle(color: NeonTheme.textSecondary)),
                actions: [
                  TextButton(onPressed: () => Get.back(), child: Text('Cancel', style: TextStyle(color: NeonTheme.textSecondary))),
                  TextButton(onPressed: () { Get.back(); Get.find<AuthController>().logout(); }, child: Text('Logout', style: TextStyle(color: NeonTheme.error))),
                ],
              ));
            },
            icon: Icon(Icons.logout_rounded, color: NeonTheme.error, size: 24.sp),
            tooltip: 'Logout',
          ),
          SizedBox(width: NeonTheme.spacingSM),
        ],
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: RefreshIndicator(
            onRefresh: _fetchStats,
            color: NeonTheme.neonBlue,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Container(
                    margin: EdgeInsets.all(NeonTheme.spacingLG),
                    padding: EdgeInsets.all(NeonTheme.spacingXL),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [NeonTheme.neonBlue, NeonTheme.neonBlue.withOpacity(0.8)]),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56.w,
                          height: 56.w,
                          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: Icon(Icons.supervisor_account_rounded, size: 28.sp, color: NeonTheme.neonBlue),
                        ),
                        SizedBox(width: NeonTheme.spacingMD),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Floor Supervisor',
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: NeonTheme.spacingXS),
                              Text(
                                user?.name ?? 'Floor Supervisor',
                                style: TextStyle(
                                  fontSize: 13.sp,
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
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PremiumSectionHeader(
                          title: 'Overview',
                          subtitle: 'Training supervision stats',
                        ),
                        SizedBox(height: 12.h),
                        _loading
                            ? Padding(
                                padding: EdgeInsets.symmetric(vertical: NeonTheme.spacing4XL),
                                child: Center(
                                  child: CircularProgressIndicator(color: NeonTheme.neonBlue),
                                ),
                              )
                            : Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildStatCard(
                                          title: 'Total Trainers',
                                          value: '$_totalTrainers',
                                          icon: Icons.people_rounded,
                                          color: NeonTheme.neonBlue,
                                        ),
                                      ),
                                      SizedBox(width: NeonTheme.spacingMD),
                                      Expanded(
                                        child: _buildStatCard(
                                          title: 'Pending Leaves',
                                          value: '$_pendingLeaves',
                                          icon: Icons.pending_actions_rounded,
                                          color: NeonTheme.neonOrange,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: NeonTheme.spacingMD),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildStatCard(
                                          title: 'Approved Leaves',
                                          value: '$_approvedLeaves',
                                          icon: Icons.check_circle_rounded,
                                          color: NeonTheme.neonGreen,
                                        ),
                                      ),
                                      SizedBox(width: NeonTheme.spacingMD),
                                      Expanded(
                                        child: _buildStatCard(
                                          title: 'PT Targets',
                                          value: '$_totalTargets',
                                          icon: Icons.track_changes_rounded,
                                          color: NeonTheme.neonPurple,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: NeonTheme.spacingMD),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildStatCard(
                                          title: 'Workout Cards',
                                          value: '$_totalWorkoutCards',
                                          icon: Icons.sports_gymnastics_rounded,
                                          color: NeonTheme.neonYellow,
                                        ),
                                      ),
                                      SizedBox(width: NeonTheme.spacingMD),
                                      Expanded(child: SizedBox()),
                                    ],
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PremiumSectionHeader(
                          title: 'Quick Actions',
                          subtitle: 'Navigate to key features',
                        ),
                        SizedBox(height: 12.h),
                        _buildActionCard(
                          'Trainers Duty Assign',
                          Icons.assignment_ind_rounded,
                          NeonTheme.neonBlue,
                          () => Get.toNamed(AppRoutes.floorSupervisorTrainersDuty),
                        ),
                        SizedBox(height: 12.h),
                        _buildActionCard(
                          'Targets',
                          Icons.track_changes_rounded,
                          NeonTheme.neonPurple,
                          () => Get.toNamed(AppRoutes.floorSupervisorTargets),
                        ),
                        SizedBox(height: 12.h),
                        _buildActionCard(
                          'Card Plans',
                          Icons.sports_gymnastics_rounded,
                          NeonTheme.neonYellow,
                          () => Get.toNamed(AppRoutes.floorSupervisorCardPlans),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 20.h)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
