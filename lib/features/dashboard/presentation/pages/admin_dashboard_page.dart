import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../members/presentation/pages/members_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import 'admin_reports_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const AdminHomePage(),
    const MembersPage(),
    const AdminReportsPage(),
    const SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.pureWhite.withValues(alpha: 0.95),
          boxShadow: [BoxShadow(color: AppTheme.pureBlack.withValues(alpha: 0.08), blurRadius: 20.r, offset: Offset(0, -4.h))],
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.dashboard_rounded, Icons.dashboard_outlined, 'Dashboard'),
                _buildNavItem(1, Icons.people_rounded, Icons.people_outline_rounded, 'Members'),
                _buildNavItem(2, Icons.analytics_rounded, Icons.analytics_outlined, 'Reports'),
                _buildNavItem(3, Icons.settings_rounded, Icons.settings_outlined, 'Settings'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final isActive = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            gradient: isActive ? AppTheme.primaryGradient : null,
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isActive ? activeIcon : inactiveIcon, size: 22.sp, color: isActive ? AppTheme.pureWhite : AppTheme.darkGray),
              SizedBox(height: 4.h),
              Text(label, style: AppTheme.labelSmall.copyWith(color: isActive ? AppTheme.pureWhite : AppTheme.darkGray, fontWeight: isActive ? FontWeight.w700 : FontWeight.w500, fontSize: 11.sp)),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: GlassCard.strong(
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(20.w),
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56.w,
                      height: 56.w,
                      decoration: const BoxDecoration(
                        color: AppTheme.pureWhite,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.admin_panel_settings_rounded, size: 28.sp, color: AppTheme.primaryBlue),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Admin Dashboard',
                            style: AppTheme.headlineSmall.copyWith(
                              color: AppTheme.pureWhite,
                              fontWeight: FontWeight.w900,
                              fontSize: 20.sp,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Manage Everything',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.pureWhite.withValues(alpha: 0.9),
                              fontSize: 13.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.toNamed('/admin-reports'),
                      icon: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: AppTheme.pureWhite.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.analytics_rounded, color: AppTheme.pureWhite, size: 20.sp),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Overview',
                        style: AppTheme.titleLarge.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 20.sp,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(child: StatCard(title: 'Members', value: '245', icon: Icons.people_rounded, color: AppTheme.primaryBlue)),
                          SizedBox(width: 10.w),
                          Expanded(child: StatCard(title: 'Staff', value: '12', icon: Icons.badge_rounded, color: AppTheme.success)),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          Expanded(child: StatCard(title: 'Revenue', value: '₹2.4L', icon: Icons.currency_rupee_rounded, color: AppTheme.warning)),
                          SizedBox(width: 10.w),
                          Expanded(child: StatCard(title: 'Today', value: '42', icon: Icons.calendar_today_rounded, color: AppTheme.info)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: 20.h)),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick Actions',
                        style: AppTheme.titleLarge.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 20.sp,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      // Primary Actions - New Member & New Enquiry
                      Row(
                        children: [
                          Expanded(child: _buildPrimaryActionCard('New Member', Icons.person_add_rounded, AppTheme.primaryBlue, () => Get.toNamed('/front-desk-registration'))),
                          SizedBox(width: 10.w),
                          Expanded(child: _buildPrimaryActionCard('New Enquiry', Icons.assignment_rounded, Colors.red, () => Get.toNamed('/front-desk-official-enquiry'))),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 10.h,
                        childAspectRatio: 3.0, // Increased to prevent any overflow
                        children: [
                          _buildActionCard('Staff', Icons.badge_rounded, AppTheme.primaryBlue, () => Get.toNamed('/admin-staff-management')),
                          _buildActionCard('Payments', Icons.payment_rounded, AppTheme.success, () => Get.toNamed('/admin-payment-management')),
                          _buildActionCard('Audit Trail', Icons.history_rounded, AppTheme.warning, () => Get.toNamed('/admin-audit-trail')),
                          _buildActionCard('Search', Icons.search_rounded, AppTheme.info, () => Get.toNamed('/global-member-search')),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: 20.h)),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recent Activity',
                    style: AppTheme.titleLarge.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 20.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  _buildActivityCard('New Member Registration', 'John Doe joined Premium plan', Icons.person_add_rounded, AppTheme.success),
                  SizedBox(height: 10.h),
                  _buildActivityCard('Payment Received', '₹5,000 from Sarah Wilson', Icons.payment_rounded, AppTheme.primaryBlue),
                  SizedBox(height: 10.h),
                  _buildActivityCard('Staff Update', 'Trainer Alex assigned to 5 members', Icons.people_rounded, AppTheme.warning),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 24.h)),
          // Add bottom padding to account for bottom navigation bar
          SliverToBoxAdapter(child: SizedBox(height: 80.h)),
        ],
      ),
        ),
      ),
    );
  }


  Widget _buildPrimaryActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.8)]),
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 12.r, offset: Offset(0, 4.h)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: AppTheme.pureWhite.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
              child: Icon(icon, color: AppTheme.pureWhite, size: 24.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: AppTheme.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 15.sp,
                  color: AppTheme.pureWhite,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GlassCard.strong(
      onTap: onTap,
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.7)]),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 6.r, offset: Offset(0, 2.h))],
            ),
            child: Icon(icon, color: AppTheme.pureWhite, size: 18.sp),
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              title,
              style: AppTheme.titleSmall.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 12.sp,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(String title, String subtitle, IconData icon, Color color) {
    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Icon(icon, color: color, size: 22.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '2m ago',
            style: AppTheme.labelSmall.copyWith(
              color: AppTheme.mediumGray,
              fontSize: 11.sp,
            ),
          ),
        ],
      ),
    );
  }
}
