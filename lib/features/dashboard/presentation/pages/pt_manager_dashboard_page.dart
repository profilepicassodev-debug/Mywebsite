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

class PTManagerDashboardPage extends StatefulWidget {
  const PTManagerDashboardPage({super.key});

  @override
  State<PTManagerDashboardPage> createState() => _PTManagerDashboardPageState();
}

class _PTManagerDashboardPageState extends State<PTManagerDashboardPage> 
    with SingleTickerProviderStateMixin, RealtimeRefreshMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  
  // Stats
  bool _loading = true;
  int _activePT = 0;
  int _expiringPT = 0;
  int _monthlyTarget = 0;
  int _achieved = 0;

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
      _activePT = 0;
      _expiringPT = 0;
      _monthlyTarget = 0;
      _achieved = 0;
    });
    
    try {
      final today = DateTime.now();
      final thirtyDaysLater = today.add(const Duration(days: 30));
      
      // Fetch PT sessions and targets in parallel
      final results = await Future.wait([
        api.ptManagerApi.getSessions().catchError((e) {
          print('⚠️ PT sessions API error: $e');
          return <dynamic>[];
        }),
        api.ptManagerApi.getPTTargets().catchError((e) {
          print('⚠️ PT targets API error: $e');
          return <dynamic>[];
        }),
      ]);

      // Parse sessions
      List<dynamic> sessionsList = [];
      if (results[0] is List) {
        sessionsList = results[0];
      } else if (results[0] is Map) {
        final resultMap = results[0] as Map<String, dynamic>;
        final data = resultMap['data'];
        if (data is List) {
          sessionsList = data;
        } else if (data is Map && data['data'] is List) {
          sessionsList = data['data'];
        }
      }
      
      // Count active PT sessions and expiring soon
      int activeCount = 0;
      int expiringCount = 0;
      for (var session in sessionsList) {
        if (session is Map) {
          final status = (session['status'] ?? 'active').toString().toLowerCase();
          if (status == 'active' || status == 'ongoing') {
            activeCount++;
            
            // Check if expiring soon
            final endDate = session['end_date'] ?? session['expiry_date'] ?? session['expires_at'];
            if (endDate != null) {
              try {
                final expiryDate = DateTime.parse(endDate.toString());
                if (expiryDate.isBefore(thirtyDaysLater) && expiryDate.isAfter(today)) {
                  expiringCount++;
                }
              } catch (e) {
                // Skip invalid dates
              }
            }
          }
        }
      }

      // Parse targets
      List<dynamic> targetsList = [];
      if (results[1] is List) {
        targetsList = results[1];
      } else if (results[1] is Map) {
        final resultMap = results[1] as Map<String, dynamic>;
        final data = resultMap['data'];
        if (data is List) {
          targetsList = data;
        } else if (data is Map && data['data'] is List) {
          targetsList = data['data'];
        }
      }
      
      // Calculate monthly target and achieved
      int targetTotal = 0;
      int achievedTotal = 0;
      
      for (var target in targetsList) {
        if (target is Map) {
          final targetValue = target['target'] ?? target['monthly_target'] ?? target['target_value'] ?? 0;
          final achievedValue = target['achieved'] ?? target['current'] ?? target['achieved_value'] ?? 0;
          targetTotal += targetValue is int ? targetValue : (targetValue is double ? targetValue.toInt() : 0);
          achievedTotal += achievedValue is int ? achievedValue : (achievedValue is double ? achievedValue.toInt() : 0);
        }
      }
      
      setState(() {
        _activePT = activeCount;
        _expiringPT = expiringCount;
        _monthlyTarget = targetTotal > 0 ? targetTotal : 20; // Default if no targets
        _achieved = achievedTotal;
      });
      
      print('✅ PT Manager dashboard stats loaded successfully');
    } catch (e, stackTrace) {
      print('❌ Error fetching PT manager stats: $e');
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
          padding: EdgeInsets.only(left: 16.w),
          child: Image.asset(
            'assets/videos/TheXlGymlogo.png',
            width: 40.w,
            height: 40.w,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(Icons.fitness_center, color: NeonTheme.neonPink, size: 32.sp);
            },
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TheXL Gym', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(user?.name ?? 'PT Manager', style: TextStyle(fontSize: 12.sp, color: Colors.white.withOpacity(0.7))),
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
          SizedBox(width: 8.w),
        ],
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: RefreshIndicator(
            onRefresh: _fetchStats,
            color: NeonTheme.neonPurple,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
              SliverToBoxAdapter(
                child: Container(
                  margin: EdgeInsets.all(16.w),
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [NeonTheme.neonPurple, NeonTheme.neonPurple.withOpacity(0.8)]),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: Icon(Icons.fitness_center_rounded, size: 28.sp, color: NeonTheme.neonPurple),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('PT Manager', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w900, color: Colors.white)),
                            SizedBox(height: 4.h),
                            Text(user?.name ?? 'Manager', style: TextStyle(fontSize: 13.sp, color: Colors.white.withOpacity(0.9))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PremiumSectionHeader(
                        title: 'Today\'s Overview',
                        subtitle: 'PT management overview',
                      ),
                      SizedBox(height: 16.h),
                      _loading
                          ? Padding(
                              padding: EdgeInsets.symmetric(vertical: 40.h),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: NeonTheme.neonPurple,
                                ),
                              ),
                            )
                          : Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildStatCard(
                                        title: 'Active PT',
                                        value: '$_activePT',
                                        icon: Icons.fitness_center_rounded,
                                        color: NeonTheme.neonBlue,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: _buildStatCard(
                                        title: 'Expiring PT',
                                        value: '$_expiringPT',
                                        icon: Icons.warning_rounded,
                                        color: NeonTheme.neonOrange,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildStatCard(
                                        title: 'Monthly Target',
                                        value: '$_monthlyTarget',
                                        icon: Icons.track_changes_rounded,
                                        color: NeonTheme.neonGreen,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: _buildStatCard(
                                        title: 'Achieved',
                                        value: '$_achieved',
                                        icon: Icons.check_circle_rounded,
                                        color: NeonTheme.neonPurple,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                      SizedBox(height: 24.h),
                      PremiumSectionHeader(
                        title: 'Quick Actions',
                        subtitle: 'Navigate to key features',
                      ),
                      SizedBox(height: 16.h),
                      Column(
                        children: [
                          _buildQuickAction('View Classes', Icons.class_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.adminClasses)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('Manage Therapists', Icons.spa_rounded, NeonTheme.neonPurple, () => Get.toNamed(AppRoutes.ptManagerMassage)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('Appointment Slots', Icons.calendar_today_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.ptManagerSessions)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('Targets', Icons.track_changes_rounded, NeonTheme.neonGreen, () => Get.toNamed(AppRoutes.ptManagerTargets)),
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

