import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class HRMDashboardPage extends StatefulWidget {
  const HRMDashboardPage({super.key});

  @override
  State<HRMDashboardPage> createState() => _HRMDashboardPageState();
}

class _HRMDashboardPageState extends State<HRMDashboardPage> with SingleTickerProviderStateMixin {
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
              // Header
              SliverToBoxAdapter(
                child: GlassCard.strong(
                  margin: EdgeInsets.all(16.w),
                  padding: EdgeInsets.all(20.w),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF9C27B0), Color(0xFF7B1FA2)]),
                      borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56.w,
                          height: 56.w,
                          decoration: const BoxDecoration(color: AppTheme.pureWhite, shape: BoxShape.circle),
                          child: Icon(Icons.people_alt_rounded, size: 28.sp, color: const Color(0xFF9C27B0)),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('HR Manager', style: AppTheme.headlineSmall.copyWith(color: AppTheme.pureWhite, fontWeight: FontWeight.w900, fontSize: 20.sp)),
                              SizedBox(height: 4.h),
                              Text(user?.name ?? 'HR Manager', style: AppTheme.bodySmall.copyWith(color: AppTheme.pureWhite.withValues(alpha: 0.9), fontSize: 13.sp)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.notifications_rounded, color: AppTheme.pureWhite, size: 24.sp),
                          onPressed: () => Get.toNamed('/notification-center'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Stats Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('HR Overview', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800, fontSize: 18.sp)),
                      SizedBox(height: 16.h),
                      Row(
                        children: [
                          Expanded(child: _StatCard(title: 'Total Staff', value: '45', icon: Icons.people_rounded, color: Colors.blue)),
                          SizedBox(width: 12.w),
                          Expanded(child: _StatCard(title: 'New Hires', value: '3', icon: Icons.person_add_rounded, color: Colors.green)),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(child: _StatCard(title: 'Pending Leaves', value: '5', icon: Icons.event_busy_rounded, color: Colors.orange)),
                          SizedBox(width: 12.w),
                          Expanded(child: _StatCard(title: 'Active Notices', value: '2', icon: Icons.announcement_rounded, color: Colors.purple)),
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
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Quick Actions', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800, fontSize: 18.sp)),
                      SizedBox(height: 16.h),
                    ],
                  ),
                ),
              ),
              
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
                      color: const Color(0xFF2196F3),
                      onTap: () => Get.toNamed('/hrm-staff-onboarding'),
                    ),
                    _ActionCard(
                      title: 'Offer Letters',
                      icon: Icons.mail_rounded,
                      color: const Color(0xFF4CAF50),
                      onTap: () => Get.toNamed('/hrm-offer-letters'),
                    ),
                    _ActionCard(
                      title: 'Appointment Letters',
                      icon: Icons.description_rounded,
                      color: const Color(0xFF9C27B0),
                      onTap: () => Get.toNamed('/hrm-appointment-letters'),
                    ),
                    _ActionCard(
                      title: 'Salary Management',
                      icon: Icons.attach_money_rounded,
                      color: const Color(0xFFFF9800),
                      onTap: () => Get.toNamed('/hrm-salary'),
                    ),
                    _ActionCard(
                      title: 'Promotions',
                      icon: Icons.trending_up_rounded,
                      color: const Color(0xFF00BCD4),
                      onTap: () => Get.toNamed('/hrm-promotions'),
                    ),
                    _ActionCard(
                      title: 'Warning Letters',
                      icon: Icons.warning_rounded,
                      color: const Color(0xFFF44336),
                      onTap: () => Get.toNamed('/hrm-warning-letters'),
                    ),
                    _ActionCard(
                      title: 'Termination Letters',
                      icon: Icons.person_remove_rounded,
                      color: const Color(0xFF795548),
                      onTap: () => Get.toNamed('/hrm-termination-letters'),
                    ),
                    _ActionCard(
                      title: 'Staff Notices',
                      icon: Icons.campaign_rounded,
                      color: const Color(0xFF673AB7),
                      onTap: () => Get.toNamed('/hrm-notices'),
                    ),
                  ]),
                ),
              ),
              
              SliverToBoxAdapter(child: SizedBox(height: 24.h)),
              
              // Recent Activity
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Recent Activity', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800, fontSize: 18.sp)),
                      SizedBox(height: 16.h),
                      _ActivityItem(
                        title: 'New hire: John Doe',
                        subtitle: 'Trainer - Joined today',
                        icon: Icons.person_add_rounded,
                        color: Colors.green,
                        time: '2 hours ago',
                      ),
                      _ActivityItem(
                        title: 'Leave approved: Jane Smith',
                        subtitle: 'Medical leave - 3 days',
                        icon: Icons.check_circle_rounded,
                        color: Colors.blue,
                        time: '5 hours ago',
                      ),
                      _ActivityItem(
                        title: 'Warning issued: Mike Johnson',
                        subtitle: 'Late attendance - 2nd warning',
                        icon: Icons.warning_rounded,
                        color: Colors.orange,
                        time: '1 day ago',
                      ),
                    ],
                  ),
                ),
              ),
              
              SliverToBoxAdapter(child: SizedBox(height: 100.h)),
            ],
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
    return GlassCard.subtle(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24.sp),
              Text(value, style: AppTheme.headlineMedium.copyWith(fontWeight: FontWeight.w900, color: color, fontSize: 24.sp)),
            ],
          ),
          SizedBox(height: 8.h),
          Text(title, style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary, fontSize: 12.sp)),
        ],
      ),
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
    return GlassCard.subtle(
      onTap: onTap,
      padding: EdgeInsets.all(16.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            title,
            style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600, fontSize: 13.sp),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String time;

  const _ActivityItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard.subtle(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 22.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600, fontSize: 14.sp)),
                SizedBox(height: 2.h),
                Text(subtitle, style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary, fontSize: 12.sp)),
              ],
            ),
          ),
          Text(time, style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary, fontSize: 11.sp)),
        ],
      ),
    );
  }
}
