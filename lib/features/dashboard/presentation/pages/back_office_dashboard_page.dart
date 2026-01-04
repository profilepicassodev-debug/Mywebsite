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
import '../../../back_office/presentation/pages/thumb_attendance_page.dart';
import '../../../back_office/presentation/pages/daily_follow_ups_page.dart';

class BackOfficeDashboardPage extends StatefulWidget {
  const BackOfficeDashboardPage({super.key});

  @override
  State<BackOfficeDashboardPage> createState() => _BackOfficeDashboardPageState();
}

class _BackOfficeDashboardPageState extends State<BackOfficeDashboardPage> 
    with SingleTickerProviderStateMixin, RealtimeRefreshMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  
  // Stats
  bool _loading = true;
  int _todayAttendance = 0;
  int _pendingFollowUps = 0;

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
      _todayAttendance = 0;
      _pendingFollowUps = 0;
    });
    
    try {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      
      // Fetch all data in parallel
      final results = await Future.wait([
        api.backOfficeApi.getThumbAttendance().catchError((e) {
          print('⚠️ Attendance API error: $e');
          return <dynamic>[];
        }),
        api.backOfficeApi.getDailyFollowUps().catchError((e) {
          print('⚠️ Follow-ups API error: $e');
          return <dynamic>[];
        }),
      ]);

      // Parse attendance
      List<dynamic> attendanceList = [];
      if (results[0] is List) {
        attendanceList = results[0];
      } else if (results[0] is Map) {
        final resultMap = results[0] as Map<String, dynamic>;
        final data = resultMap['data'];
        if (data is List) {
          attendanceList = data;
        } else if (data is Map && data['data'] is List) {
          attendanceList = data['data'];
        }
      }
      
      int todayCount = 0;
      for (var record in attendanceList) {
        if (record is Map) {
          final date = record['date']?.toString() ?? record['created_at']?.toString() ?? '';
          if (date.contains(todayStr)) {
            todayCount++;
          }
        }
      }

      // Parse follow-ups
      List<dynamic> followUpsList = [];
      if (results[1] is List) {
        followUpsList = results[1];
      } else if (results[1] is Map) {
        final resultMap = results[1] as Map<String, dynamic>;
        final data = resultMap['data'];
        if (data is List) {
          followUpsList = data;
        } else if (data is Map && data['data'] is List) {
          followUpsList = data['data'];
        }
      }
      
      int pendingCount = 0;
      for (var followUp in followUpsList) {
        if (followUp is Map) {
          final status = (followUp['status'] ?? 'pending').toString().toLowerCase();
          if (status == 'pending' || status == 'followup' || status == 'follow_up') {
            pendingCount++;
          }
        }
      }
      
      setState(() {
        _todayAttendance = todayCount;
        _pendingFollowUps = pendingCount;
      });
      
      print('✅ Back office dashboard stats loaded successfully');
    } catch (e, stackTrace) {
      print('❌ Error fetching back office stats: $e');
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
              return Icon(Icons.fitness_center, color: NeonTheme.neonBlue, size: 32.sp);
            },
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TheXL Gym', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(user?.name ?? 'Back Office', style: TextStyle(fontSize: 12.sp, color: Colors.white.withOpacity(0.7))),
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
                  TextButton(onPressed: () { Get.back(); authController.logout(); }, child: Text('Logout', style: TextStyle(color: NeonTheme.error))),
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
                        child: Icon(Icons.business_center_rounded, size: 28.sp, color: NeonTheme.neonBlue),
                      ),
                      SizedBox(width: NeonTheme.spacingMD),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Back Office', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w900, color: Colors.white)),
                            SizedBox(height: NeonTheme.spacingXS),
                            Text(user?.name ?? 'Staff', style: TextStyle(fontSize: 13.sp, color: Colors.white.withOpacity(0.9))),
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
                        title: 'Today\'s Overview',
                        subtitle: 'Back office operations',
                      ),
                      SizedBox(height: NeonTheme.spacingLG),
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
                                        'Today\'s Attendance',
                                        '$_todayAttendance',
                                        Icons.fingerprint_rounded,
                                        NeonTheme.neonBlue,
                                      ),
                                    ),
                                    SizedBox(width: NeonTheme.spacingMD),
                                    Expanded(
                                      child: _buildStatCard(
                                        'Pending Follow-ups',
                                        '$_pendingFollowUps',
                                        Icons.phone_callback_rounded,
                                        NeonTheme.neonOrange,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: NeonTheme.spacingMD),
                                Row(
                                  children: [
                                    Expanded(child: _buildStatCard('Absent Members', '5', Icons.person_off_rounded, NeonTheme.neonRed)),
                                  ],
                                ),
                              ],
                            ),
                      SizedBox(height: NeonTheme.spacing2XL),
                      PremiumSectionHeader(
                        title: 'Quick Actions',
                        subtitle: 'Navigate to key features',
                      ),
                      SizedBox(height: NeonTheme.spacingLG),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 10.h,
                        childAspectRatio: 3.0,
                        children: [
                          _buildQuickAction('Absent Follow-up', Icons.phone_callback_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.backOfficeAbsentFollowup)),
                          _buildQuickAction('Thumb Attendance', Icons.fingerprint_rounded, NeonTheme.neonPurple, () {
                            Get.to(() => const ThumbAttendancePage());
                          }),
                          _buildQuickAction('Daily Follow-up Report', Icons.description_rounded, NeonTheme.neonGreen, () {
                            Get.to(() => const DailyFollowUpsPage());
                          }),
                          _buildQuickAction('Birthday Wishes', Icons.cake_rounded, NeonTheme.neonOrange, () => Get.toNamed(AppRoutes.backOfficeBirthdayWishes)),
                          _buildQuickAction('Reports', Icons.trending_up_rounded, NeonTheme.neonPurple, () => Get.toNamed(AppRoutes.backOfficeReports)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return PremiumStatCard(
      title: title,
      value: value,
      icon: icon,
      accentColor: color,
    );
  }

  Widget _buildQuickAction(String title, IconData icon, Color color, VoidCallback onTap) {
    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: title,
        leadingIcon: icon,
        accentColor: color,
        onTap: onTap,
        padding: EdgeInsets.all(NeonTheme.spacingLG),
      ),
    );
  }

}
