import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/providers/media_controller.dart';
import '../../../../core/models/media_models.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../member/presentation/pages/my_attendance_page.dart';
import '../../../member/presentation/pages/my_workouts_page.dart';
import '../../../member/presentation/pages/my_progress_page.dart';
import '../../../member/presentation/pages/my_membership_page.dart';
import '../../../member/presentation/pages/my_diet_plans_page.dart';
import '../../../member/presentation/pages/my_inbody_reports_page.dart';
import '../../../member/presentation/pages/qr_checkin_page.dart';
import '../../../member/presentation/pages/my_bookings_page.dart';
import '../../../member/presentation/pages/billing_invoices_page.dart';

class MemberDashboardPage extends StatefulWidget {
  const MemberDashboardPage({super.key});

  @override
  State<MemberDashboardPage> createState() => _MemberDashboardPageState();
}

class _MemberDashboardPageState extends State<MemberDashboardPage> {
  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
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
              return Icon(Icons.fitness_center, color: NeonTheme.neonBlue, size: 32.sp);
            },
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TheXL Gym', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
            Obx(() => Text(authController.currentUser?.name ?? 'Member', style: TextStyle(fontSize: 12.sp, color: Colors.white.withOpacity(0.7)))),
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
      body: const DashboardHomePage(),
    );
  }
}

// ============ DASHBOARD HOME PAGE ============
class DashboardHomePage extends StatefulWidget {
  const DashboardHomePage({super.key});

  @override
  State<DashboardHomePage> createState() => _DashboardHomePageState();
}

class _DashboardHomePageState extends State<DashboardHomePage> with TickerProviderStateMixin {
  late AnimationController _headerAnimController;
  late AnimationController _cardsAnimController;
  late Animation<double> _headerFadeAnimation;
  late Animation<Offset> _headerSlideAnimation;
  
  @override
  void initState() {
    super.initState();
    
    _headerAnimController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _cardsAnimController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _headerFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _headerAnimController, curve: Curves.easeOut),
    );
    
    _headerSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _headerAnimController, curve: Curves.easeOut),
    );
    
    _headerAnimController.forward();
    _cardsAnimController.forward();
  }

  @override
  void dispose() {
    _headerAnimController.dispose();
    _cardsAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser;
    
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            SlideTransition(
              position: _headerSlideAnimation,
              child: FadeTransition(
                opacity: _headerFadeAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: MediaQuery.of(context).padding.top + 10.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back,',
                              style: TextStyle(fontSize: 14.sp, color: NeonTheme.textSecondary),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              user?.name ?? 'Member',
                              style: TextStyle(fontSize: 32.sp, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ],
                        ),
                        Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [NeonTheme.neonBlue, NeonTheme.neonPurple]),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: NeonTheme.neonBlue.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                            size: 24.sp,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 32.h),
            
            // Quick Actions Grid
            _buildQuickActionsGrid(),
            
            SizedBox(height: 32.h),
            
            // Features Section
            PremiumSectionHeader(
              title: 'My Features',
              subtitle: 'All your gym services',
            ),
            
            SizedBox(height: 16.h),
            
            _buildFeaturesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16.h,
      crossAxisSpacing: 16.w,
      childAspectRatio: 1.3,
      children: [
        _buildQuickActionCard(
          'QR Check-in',
          Icons.qr_code_scanner_rounded,
          NeonTheme.neonBlue,
          () => Get.toNamed(AppRoutes.memberQRCheckIn),
        ),
        _buildQuickActionCard(
          'My Bookings',
          Icons.calendar_today_rounded,
          NeonTheme.neonGreen,
          () => Get.toNamed(AppRoutes.memberBookings),
        ),
        _buildQuickActionCard(
          'My Attendance',
          Icons.check_circle_rounded,
          NeonTheme.neonYellow,
          () => Get.toNamed(AppRoutes.memberAttendance),
        ),
        _buildQuickActionCard(
          'Billing',
          Icons.receipt_rounded,
          NeonTheme.neonRed,
          () => Get.toNamed(AppRoutes.memberBilling),
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return PremiumCard(
      onTap: onTap,
      accentColor: color,
      enableGlow: true,
      padding: EdgeInsets.all(NeonTheme.spacingXL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(NeonTheme.spacingMD),
            decoration: NeonTheme.iconContainer(color),
            child: Icon(
              icon,
              color: color,
              size: 32.sp,
            ),
          ),
          SizedBox(height: NeonTheme.spacingMD),
          Text(
            title,
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesSection() {
    return Column(
      children: [
        _buildFeatureTile(
          'My Workouts',
          'View and track your workout plans',
          Icons.fitness_center_rounded,
          NeonTheme.neonBlue,
          () => Get.toNamed(AppRoutes.memberWorkouts),
        ),
        SizedBox(height: 12.h),
        _buildFeatureTile(
          'My Progress',
          'Track your fitness journey',
          Icons.trending_up_rounded,
          NeonTheme.neonGreen,
          () => Get.toNamed(AppRoutes.memberProgress),
        ),
        SizedBox(height: 12.h),
        _buildFeatureTile(
          'My Membership',
          'Manage your membership details',
          Icons.card_membership_rounded,
          NeonTheme.neonYellow,
          () => Get.toNamed(AppRoutes.memberMembership),
        ),
        SizedBox(height: 12.h),
        _buildFeatureTile(
          'Diet Plans',
          'View your nutrition plans',
          Icons.restaurant_menu_rounded,
          NeonTheme.neonRed,
          () => Get.toNamed(AppRoutes.memberDietPlans),
        ),
        SizedBox(height: 12.h),
        _buildFeatureTile(
          'InBody Reports',
          'View your body composition reports',
          Icons.analytics_rounded,
          NeonTheme.neonBlue,
          () => Get.toNamed(AppRoutes.memberInBodyReports),
        ),
        SizedBox(height: 12.h),
        _buildFeatureTile(
          'Training Plan',
          'View your personal training plan',
          Icons.assignment_rounded,
          NeonTheme.neonBlue,
          () => Get.toNamed(AppRoutes.memberTrainingPlan),
        ),
        SizedBox(height: 12.h),
        _buildFeatureTile(
          'Help Center',
          'Get support and assistance',
          Icons.help_center_rounded,
          NeonTheme.textSecondary,
          () => Get.toNamed(AppRoutes.memberHelpCenter),
        ),
      ],
    );
  }

  Widget _buildFeatureTile(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: title,
        subtitle: subtitle,
        leadingIcon: icon,
        accentColor: color,
        onTap: onTap,
        padding: EdgeInsets.all(NeonTheme.spacingLG),
      ),
    );
  }
}
