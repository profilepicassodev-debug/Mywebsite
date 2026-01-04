import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/routing/app_routes.dart';
import '../../../../core/widgets/premium_card.dart';

class HRMDashboardPage extends StatefulWidget {
  const HRMDashboardPage({super.key});

  @override
  State<HRMDashboardPage> createState() => _HRMDashboardPageState();
}

class _HRMDashboardPageState extends State<HRMDashboardPage> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  
  bool _loading = true;
  int _totalStaff = 0;
  int _newHires = 0;
  int _pendingLeaves = 0;
  int _activeNotices = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
    _fetchStats();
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
      _totalStaff = 0;
      _newHires = 0;
      _pendingLeaves = 0;
      _activeNotices = 0;
    });
    
    try {
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      
      // Fetch all data in parallel
      final results = await Future.wait([
        api.staffApi.getAll().catchError((e) {
          print('⚠️ Staff API error: $e');
          return <dynamic>[];
        }),
        api.accountantApi.getLeaves(params: {'status': 'pending'}).catchError((e) {
          print('⚠️ Leaves API error: $e');
          return <dynamic>[];
        }),
        api.hrmApi.getNotices().catchError((e) {
          print('⚠️ Notices API error: $e');
          return <dynamic>[];
        }),
      ]);

      // Parse staff
      List<dynamic> staffList = [];
      if (results[0] is List) {
        staffList = results[0];
      } else if (results[0] is Map) {
        final data = results[0]['data'];
        if (data is List) {
          staffList = data;
        } else if (data is Map && (data as Map)['data'] is List) {
          staffList = (data as Map)['data'];
        }
      }
      
      _totalStaff = staffList.length;
      
      // Calculate new hires (staff created in last 30 days)
      int newHiresCount = 0;
      for (var staff in staffList) {
        if (staff is Map) {
          final createdAt = staff['created_at']?.toString() ?? '';
          if (createdAt.isNotEmpty) {
            try {
              final createdDate = DateTime.parse(createdAt);
              if (createdDate.isAfter(thirtyDaysAgo)) {
                newHiresCount++;
              }
            } catch (e) {
              // Skip if date parsing fails
            }
          }
        }
      }
      _newHires = newHiresCount;

      // Parse leaves
      List<dynamic> leavesList = [];
      if (results[1] is List) {
        leavesList = results[1];
      } else if (results[1] is Map) {
        final data = results[1]['data'];
        if (data is List) {
          leavesList = data;
        } else if (data is Map && (data as Map)['data'] is List) {
          leavesList = (data as Map)['data'];
        }
      }
      _pendingLeaves = leavesList.length;

      // Parse notices
      List<dynamic> noticesList = [];
      if (results[2] is List) {
        noticesList = results[2];
      } else if (results[2] is Map) {
        final data = results[2]['data'];
        if (data is List) {
          noticesList = data;
        } else if (data is Map && (data as Map)['data'] is List) {
          noticesList = (data as Map)['data'];
        }
      }
      _activeNotices = noticesList.length;
      
      print('✅ HRM dashboard stats loaded successfully');
    } catch (e, stackTrace) {
      print('❌ Error fetching HRM stats: $e');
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
              return Icon(Icons.fitness_center, color: NeonTheme.neonPurple, size: 32.sp);
            },
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TheXL Gym', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(user?.name ?? 'HR Manager', style: TextStyle(fontSize: 12.sp, color: Colors.white.withOpacity(0.7))),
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
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple))
            : RefreshIndicator(
                onRefresh: _fetchStats,
                color: NeonTheme.neonPurple,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      // Header
                      SliverToBoxAdapter(
                        child: Container(
                          margin: EdgeInsets.all(NeonTheme.spacingLG),
                          padding: EdgeInsets.all(NeonTheme.spacingXL),
                          decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonPurple),
                          child: Row(
                            children: [
                              Container(
                                width: 56.w,
                                height: 56.w,
                                decoration: NeonTheme.iconContainer(NeonTheme.neonPurple),
                                child: Icon(Icons.people_alt_rounded, size: 28.sp, color: NeonTheme.neonPurple),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('HR Manager', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w900, color: Colors.white)),
                                    SizedBox(height: 4.h),
                                    Text(user?.name ?? 'HR Manager', style: TextStyle(fontSize: 13.sp, color: Colors.white.withOpacity(0.9))),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // Stats Section
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('HR Overview', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800, color: Colors.white)),
                              SizedBox(height: 16.h),
                              Row(
                                children: [
                                  Expanded(child: _StatCard(title: 'Total Staff', value: '$_totalStaff', icon: Icons.people_rounded, color: NeonTheme.neonBlue)),
                                  SizedBox(width: 12.w),
                                  Expanded(child: _StatCard(title: 'New Hires', value: '$_newHires', icon: Icons.person_add_rounded, color: NeonTheme.neonGreen)),
                                ],
                              ),
                              SizedBox(height: NeonTheme.spacingMD),
                              Row(
                                children: [
                                  Expanded(child: _StatCard(title: 'Pending Leaves', value: '$_pendingLeaves', icon: Icons.event_busy_rounded, color: NeonTheme.neonOrange)),
                                  SizedBox(width: 12.w),
                                  Expanded(child: _StatCard(title: 'Active Notices', value: '$_activeNotices', icon: Icons.announcement_rounded, color: NeonTheme.neonPurple)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      SliverToBoxAdapter(child: SizedBox(height: 24.h)),
                      
                      // Quick Actions
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                          child: PremiumSectionHeader(
                            title: 'Quick Actions',
                            subtitle: 'Navigate to key features',
                          ),
                        ),
                      ),
                      
                      SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        sliver: SliverGrid(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12.h,
                            crossAxisSpacing: 12.w,
                            childAspectRatio: 1.4,
                          ),
                          delegate: SliverChildListDelegate([
                            _ActionCard(
                              title: 'Staff Onboarding',
                              icon: Icons.person_add_alt_1_rounded,
                              color: NeonTheme.neonBlue,
                              onTap: () => Get.toNamed(AppRoutes.hrmStaffOnboarding),
                            ),
                            _ActionCard(
                              title: 'Offer Letters',
                              icon: Icons.mail_rounded,
                              color: NeonTheme.neonGreen,
                              onTap: () => Get.toNamed(AppRoutes.hrmOfferLetters),
                            ),
                            _ActionCard(
                              title: 'Appointment Letters',
                              icon: Icons.description_rounded,
                              color: NeonTheme.neonPurple,
                              onTap: () => Get.toNamed(AppRoutes.hrmAppointmentLetters),
                            ),
                            _ActionCard(
                              title: 'Salary Management',
                              icon: Icons.attach_money_rounded,
                              color: NeonTheme.neonOrange,
                              onTap: () => Get.toNamed(AppRoutes.hrmSalary),
                            ),
                            _ActionCard(
                              title: 'Promotions',
                              icon: Icons.trending_up_rounded,
                              color: NeonTheme.neonBlue,
                              onTap: () => Get.toNamed(AppRoutes.hrmPromotions),
                            ),
                            _ActionCard(
                              title: 'Warning Letters',
                              icon: Icons.warning_rounded,
                              color: NeonTheme.neonRed,
                              onTap: () => Get.toNamed(AppRoutes.hrmWarningLetters),
                            ),
                            _ActionCard(
                              title: 'Termination Letters',
                              icon: Icons.person_remove_rounded,
                              color: NeonTheme.neonOrange,
                              onTap: () => Get.toNamed(AppRoutes.hrmTerminationLetters),
                            ),
                            _ActionCard(
                              title: 'Staff Notices',
                              icon: Icons.campaign_rounded,
                              color: NeonTheme.neonPurple,
                              onTap: () => Get.toNamed(AppRoutes.hrmNotices),
                            ),
                          ]),
                        ),
                      ),
                      
                      SliverToBoxAdapter(child: SizedBox(height: 100.h)),
                    ],
                  ),
                ),
              ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumStatCard(
      title: title,
      value: value,
      icon: icon,
      accentColor: color,
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      onTap: onTap,
      borderColor: color.withOpacity(0.3),
      glowColor: color,
      padding: EdgeInsets.all(NeonTheme.spacingLG),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(NeonTheme.spacingMD),
            decoration: NeonTheme.iconContainer(color),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(height: NeonTheme.spacingMD),
          Text(
            title,
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
