import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class FrontDeskDashboardPage extends StatefulWidget {
  const FrontDeskDashboardPage({super.key});

  @override
  State<FrontDeskDashboardPage> createState() => _FrontDeskDashboardPageState();
}

class _FrontDeskDashboardPageState extends State<FrontDeskDashboardPage> with SingleTickerProviderStateMixin {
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
    final authController = Get.find<AuthController>();
    final user = authController.currentUser;

    return GlassScaffold(
      body: SafeArea(
        child: FadeTransition(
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
                      gradient: const LinearGradient(colors: [Color(0xFF00BCD4), Color(0xFF00ACC1)]),
                      borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                    ),
                  child: Row(
                    children: [
                      Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: const BoxDecoration(color: AppTheme.pureWhite, shape: BoxShape.circle),
                        child: Icon(Icons.desk_rounded, size: 28.sp, color: Color(0xFF00BCD4)),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Front Desk',
                              style: AppTheme.headlineSmall.copyWith(
                                color: AppTheme.pureWhite,
                                fontWeight: FontWeight.w900,
                                fontSize: 20.sp,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              user?.name ?? 'Reception',
                              style: AppTheme.bodySmall.copyWith(
                                color: AppTheme.pureWhite.withValues(alpha: 0.9),
                                fontSize: 13.sp,
                              ),
                            ),
                          ],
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
                        'Today\'s Activity',
                        style: AppTheme.titleLarge.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 20.sp,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(child: StatCard(title: 'Check-ins', value: '54', icon: Icons.login_rounded, color: const Color(0xFF00BCD4))),
                          SizedBox(width: 10.w),
                          Expanded(child: StatCard(title: 'New Members', value: '8', icon: Icons.person_add_rounded, color: AppTheme.success)),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          Expanded(child: StatCard(title: 'Collected', value: '₹12.5K', icon: Icons.currency_rupee_rounded, color: AppTheme.primaryBlue)),
                          SizedBox(width: 10.w),
                          Expanded(child: StatCard(title: 'Bookings', value: '16', icon: Icons.event_rounded, color: AppTheme.warning)),
                        ],
                      ),
                    ],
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
                      // Secondary Actions
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 10.h,
                        childAspectRatio: 3.0, // Increased to prevent overflow
                        children: [
                          _buildActionCard('Members', Icons.people_rounded, const Color(0xFF00BCD4), () => Get.toNamed('/front-desk-member-directory')),
                          _buildActionCard('Enquiries', Icons.list_alt_rounded, Colors.orange, () => Get.toNamed('/front-desk-enquiries')),
                          _buildActionCard('Payment', Icons.payment_rounded, AppTheme.success, () => Get.toNamed('/front-desk-payment-collection')),
                          _buildActionCard('Bookings', Icons.event_available_rounded, AppTheme.warning, () => Get.toNamed('/front-desk-booking-desks')),
                        ],
                      ),
                    ],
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
                      _buildActivityCard('Check-in', 'John Doe checked in', '2 min ago', const Color(0xFF00BCD4)),
                      SizedBox(height: 10.h),
                      _buildActivityCard('New Member', 'Sarah Wilson registered', '15 min ago', AppTheme.success),
                      SizedBox(height: 10.h),
                      _buildActivityCard('Payment', '₹5,000 received from Mike', '30 min ago', AppTheme.primaryBlue),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(height: 24.h)),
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

  Widget _buildActivityCard(String title, String subtitle, String time, Color color) {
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
            child: Icon(Icons.notifications_rounded, color: color, size: 22.sp),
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
            time,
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
