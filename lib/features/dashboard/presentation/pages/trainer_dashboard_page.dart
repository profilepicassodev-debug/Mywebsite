import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class TrainerDashboardPage extends StatefulWidget {
  const TrainerDashboardPage({super.key});

  @override
  State<TrainerDashboardPage> createState() => _TrainerDashboardPageState();
}

class _TrainerDashboardPageState extends State<TrainerDashboardPage> with SingleTickerProviderStateMixin {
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
                      gradient: const LinearGradient(colors: [Color(0xFF00C853), Color(0xFF00E676)]),
                      borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                    ),
                  child: Row(
                    children: [
                      Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: const BoxDecoration(color: AppTheme.pureWhite, shape: BoxShape.circle),
                        child: Icon(Icons.fitness_center_rounded, size: 28.sp, color: Color(0xFF00C853)),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Trainer Dashboard',
                              style: AppTheme.headlineSmall.copyWith(
                                color: AppTheme.pureWhite,
                                fontWeight: FontWeight.w900,
                                fontSize: 20.sp,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              user?.name ?? 'Trainer',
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
                        'Today\'s Stats',
                        style: AppTheme.titleLarge.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 20.sp,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(child: StatCard(title: 'Assigned', value: '24', icon: Icons.people_rounded, color: AppTheme.success)),
                          SizedBox(width: 10.w),
                          Expanded(child: StatCard(title: 'Sessions', value: '8', icon: Icons.event_rounded, color: AppTheme.primaryBlue)),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          Expanded(child: StatCard(title: 'Completed', value: '6', icon: Icons.check_circle_rounded, color: AppTheme.success)),
                          SizedBox(width: 10.w),
                          Expanded(child: StatCard(title: 'Pending', value: '2', icon: Icons.pending_rounded, color: AppTheme.warning)),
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
                          _buildActionCard('My Members', Icons.people_rounded, AppTheme.success, () => Get.toNamed('/trainer-assigned-members')),
                          _buildActionCard('Create Plan', Icons.create_rounded, AppTheme.primaryBlue, () => Get.toNamed('/trainer-training-plan-builder')),
                          _buildActionCard('Slots', Icons.calendar_month_rounded, AppTheme.warning, () => Get.toNamed('/trainer-slot-allocation')),
                          _buildActionCard('Medical', Icons.medical_services_rounded, AppTheme.error, () => Get.toNamed('/trainer-member-medical-view')),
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
                        'Upcoming Sessions',
                        style: AppTheme.titleLarge.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 20.sp,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      _buildSessionCard('Personal Training', '10:00 AM', 'John Doe', AppTheme.success),
                      SizedBox(height: 10.h),
                      _buildSessionCard('Strength Training', '02:00 PM', 'Sarah Wilson', AppTheme.primaryBlue),
                      SizedBox(height: 10.h),
                      _buildSessionCard('Cardio Session', '04:30 PM', 'Mike Johnson', AppTheme.warning),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(height: 80.h)), // Added bottom padding
            ],
          ),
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

  Widget _buildSessionCard(String title, String time, String member, Color color) {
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
            child: Icon(Icons.fitness_center_rounded, color: color, size: 22.sp),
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
                  '$time • $member',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, size: 14.sp, color: AppTheme.mediumGray),
        ],
      ),
    );
  }
}
