import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';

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

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  margin: EdgeInsets.all(16.w),
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF00BCD4), Color(0xFF00ACC1)]),
                    borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                    boxShadow: [BoxShadow(color: const Color(0xFF00BCD4).withValues(alpha: 0.3), blurRadius: 20.r)],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: const BoxDecoration(color: AppTheme.pureWhite, shape: BoxShape.circle),
                        child: Icon(Icons.desk_rounded, size: 28.sp, color: const Color(0xFF00BCD4)),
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
                          Expanded(child: _buildStatCard('54', 'Check-ins', Icons.login_rounded, const Color(0xFF00BCD4))),
                          SizedBox(width: 10.w),
                          Expanded(child: _buildStatCard('8', 'New Members', Icons.person_add_rounded, AppTheme.success)),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('₹12.5K', 'Collected', Icons.currency_rupee_rounded, AppTheme.primaryBlue)),
                          SizedBox(width: 10.w),
                          Expanded(child: _buildStatCard('16', 'Bookings', Icons.event_rounded, AppTheme.warning)),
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
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 10.h,
                        childAspectRatio: 3.0, // Increased to prevent overflow
                        children: [
                          _buildActionCard('Register', Icons.person_add_rounded, const Color(0xFF00BCD4), () => Get.toNamed('/front-desk-registration')),
                          _buildActionCard('Members', Icons.people_rounded, AppTheme.primaryBlue, () => Get.toNamed('/front-desk-member-directory')),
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

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Icon(icon, color: color, size: 22.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            value,
            style: AppTheme.headlineMedium.copyWith(
              fontWeight: FontWeight.w900,
              color: color,
              fontSize: 24.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.darkGray,
              fontSize: 12.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppTheme.pureWhite,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          boxShadow: AppTheme.cardShadow,
        ),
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
      ),
    );
  }

  Widget _buildActivityCard(String title, String subtitle, String time, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.cardShadow,
      ),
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
