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

class TrainerDashboardPage extends StatefulWidget {
  const TrainerDashboardPage({super.key});

  @override
  State<TrainerDashboardPage> createState() => _TrainerDashboardPageState();
}

class _TrainerDashboardPageState extends State<TrainerDashboardPage> 
    with SingleTickerProviderStateMixin, RealtimeRefreshMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  
  // Stats
  bool _loading = true;
  int _assignedMembers = 0;
  int _todaySessions = 0;
  int _completedSessions = 0;
  int _pendingSessions = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
    // Start real-time auto-refresh (fetches immediately, then every 10 seconds)
    startAutoRefresh();
  }
  
  // Override fetchData from RealtimeRefreshMixin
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
    
    // Reset stats
    setState(() {
      _assignedMembers = 0;
      _todaySessions = 0;
      _completedSessions = 0;
      _pendingSessions = 0;
    });
    
    try {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      
      // Fetch profile and active PT in parallel
      final results = await Future.wait([
        api.trainerApi.getProfile().catchError((e) {
          print('⚠️ Trainer profile API error: $e');
          return <String, dynamic>{};
        }),
        api.trainerApi.getActivePT().catchError((e) {
          print('⚠️ Active PT API error: $e');
          return <dynamic>[];
        }),
      ]);
      
      final profileResponse = results[0];
      final activePTResponse = results[1];
      
      // Parse profile
      Map<String, dynamic> profile = {};
      if (profileResponse is Map) {
        profile = Map<String, dynamic>.from(profileResponse as Map);
      } else if (profileResponse is Map && (profileResponse as Map)['data'] != null) {
        final data = (profileResponse as Map)['data'];
        if (data is Map) {
          profile = Map<String, dynamic>.from(data as Map);
        }
      }
      
      // Parse active PT sessions
      List<dynamic> activePTList = [];
      if (activePTResponse is List) {
        activePTList = activePTResponse;
      } else if (activePTResponse is Map) {
        final data = activePTResponse['data'];
        if (data is List) {
          activePTList = data;
        } else if (data is Map && data['data'] is List) {
          activePTList = data['data'];
        }
      }
      
      // Calculate today's sessions
      int todayCount = 0;
      int completedCount = 0;
      int pendingCount = 0;
      
      for (var session in activePTList) {
        if (session is Map) {
          final sessionDate = session['session_date'] ?? session['date'] ?? session['created_at'] ?? '';
          if (sessionDate.toString().contains(todayStr)) {
            todayCount++;
            final status = (session['status'] ?? 'pending').toString().toLowerCase();
            if (status == 'completed' || status == 'done') {
              completedCount++;
            } else if (status == 'pending' || status == 'scheduled' || status == 'upcoming') {
              pendingCount++;
            }
          }
        }
      }
      
      setState(() {
        _assignedMembers = activePTList.length;
        _todaySessions = todayCount;
        _completedSessions = completedCount;
        _pendingSessions = pendingCount;
      });
      
      print('✅ Trainer dashboard stats loaded successfully');
    } catch (e, stackTrace) {
      print('❌ Error fetching trainer stats: $e');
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
    } finally {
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
              return Icon(Icons.fitness_center, color: NeonTheme.neonOrange, size: 32.sp);
            },
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TheXL Gym', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(Get.find<AuthController>().currentUser?.name ?? 'Trainer', style: TextStyle(fontSize: 12.sp, color: Colors.white.withOpacity(0.7))),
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
            color: NeonTheme.neonOrange,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
              SliverToBoxAdapter(
                child: Container(
                  margin: EdgeInsets.all(NeonTheme.spacingLG),
                  padding: EdgeInsets.all(NeonTheme.spacingXL),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [NeonTheme.neonOrange, NeonTheme.neonOrange.withOpacity(0.8)]),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: Icon(Icons.fitness_center_rounded, size: 28.sp, color: NeonTheme.neonOrange),
                      ),
                      SizedBox(width: NeonTheme.spacingMD),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Trainer Dashboard',
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: NeonTheme.spacingXS),
                            Text(
                              user?.name ?? 'Trainer',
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
                        title: 'Today\'s Stats',
                        subtitle: 'Training overview',
                      ),
                      SizedBox(height: 12.h),
                      _loading
                          ? Padding(
                              padding: EdgeInsets.symmetric(vertical: NeonTheme.spacing4XL),
                              child: Center(
                                child: CircularProgressIndicator(color: NeonTheme.neonOrange),
                              ),
                            )
                          : Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildStatCard(
                                        title: 'Assigned Members',
                                        value: '$_assignedMembers',
                                        icon: Icons.people_rounded,
                                        color: NeonTheme.neonGreen,
                                      ),
                                    ),
                                    SizedBox(width: NeonTheme.spacingMD),
                                    Expanded(
                                      child: _buildStatCard(
                                        title: 'Today\'s Sessions',
                                        value: '$_todaySessions',
                                        icon: Icons.event_rounded,
                                        color: NeonTheme.neonBlue,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: NeonTheme.spacingMD),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildStatCard(
                                        title: 'Completed',
                                        value: '$_completedSessions',
                                        icon: Icons.check_circle_rounded,
                                        color: NeonTheme.neonGreen,
                                      ),
                                    ),
                                    SizedBox(width: NeonTheme.spacingMD),
                                    Expanded(
                                      child: _buildStatCard(
                                        title: 'Pending',
                                        value: '$_pendingSessions',
                                        icon: Icons.pending_rounded,
                                        color: NeonTheme.neonYellow,
                                      ),
                                    ),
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
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 10.h,
                        childAspectRatio: 3.0,
                        children: [
                          _buildActionCard('My Members', Icons.people_rounded, NeonTheme.neonGreen, () => Get.toNamed(AppRoutes.trainerAssignedMembers)),
                          _buildActionCard('Create Plan', Icons.create_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.trainerTrainingPlanBuilder)),
                          _buildActionCard('Slots', Icons.calendar_month_rounded, NeonTheme.neonYellow, () => Get.toNamed(AppRoutes.trainerSlotAllocation)),
                          _buildActionCard('Medical', Icons.medical_services_rounded, NeonTheme.neonRed, () => Get.toNamed(AppRoutes.trainerMemberMedicalView)),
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
                        title: 'Upcoming Sessions',
                        subtitle: 'Your scheduled sessions',
                      ),
                      SizedBox(height: 12.h),
                      _buildSessionCard('Personal Training', '10:00 AM', 'John Doe', NeonTheme.neonGreen),
                      SizedBox(height: 10.h),
                      _buildSessionCard('Strength Training', '02:00 PM', 'Sarah Wilson', NeonTheme.neonBlue),
                      SizedBox(height: 10.h),
                      _buildSessionCard('Cardio Session', '04:30 PM', 'Mike Johnson', NeonTheme.neonYellow),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(height: 80.h)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return PremiumListCard(
      title: title,
      leadingIcon: icon,
      accentColor: color,
      onTap: onTap,
      padding: EdgeInsets.all(NeonTheme.spacingMD),
    );
  }

  Widget _buildSessionCard(String title, String time, String member, Color color) {
    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: title,
        subtitle: '$time • $member',
        leadingIcon: Icons.fitness_center_rounded,
        accentColor: color,
        padding: EdgeInsets.all(NeonTheme.spacingLG),
      ),
    );
  }
}
