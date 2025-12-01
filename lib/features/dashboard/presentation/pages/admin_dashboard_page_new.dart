import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

/// Updated Admin Dashboard with Enhanced Glassmorphic Design
class AdminDashboardPageNew extends StatefulWidget {
  const AdminDashboardPageNew({super.key});

  @override
  State<AdminDashboardPageNew> createState() => _AdminDashboardPageNewState();
}

class _AdminDashboardPageNewState extends State<AdminDashboardPageNew>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Header Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: GlassCard.strong(
                    padding: EdgeInsets.all(20.w),
                    borderRadius: AppTheme.radiusXXL,
                    child: Row(
                      children: [
                        Container(
                          width: 56.w,
                          height: 56.w,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            shape: BoxShape.circle,
                            boxShadow: AppTheme.glowShadow,
                          ),
                          child: Icon(
                            Icons.admin_panel_settings_rounded,
                            size: 28.sp,
                            color: AppTheme.pureWhite,
                          ),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Admin Dashboard',
                                style: AppTheme.headlineSmall.copyWith(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20.sp,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Manage Everything',
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.darkGray,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.all(10.w),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.analytics_rounded,
                            color: AppTheme.primaryBlue,
                            size: 20.sp,
                          ),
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
                          Expanded(
                            child: StatCard(
                              title: 'Members',
                              value: '245',
                              icon: Icons.people_rounded,
                              color: AppTheme.primaryBlue,
                              trend: '+12%',
                              isPositive: true,
                              trendLabel: 'this month',
                              onTap: () => Get.toNamed('/members'),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: StatCard(
                              title: 'Staff',
                              value: '12',
                              icon: Icons.badge_rounded,
                              color: AppTheme.success,
                              onTap: () => Get.toNamed('/admin-staff-management'),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              title: 'Revenue',
                              value: '₹2.4L',
                              icon: Icons.currency_rupee_rounded,
                              color: AppTheme.warning,
                              trend: '+8.2%',
                              isPositive: true,
                              onTap: () => Get.toNamed('/admin-payment-management'),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: StatCard(
                              title: 'Today',
                              value: '42',
                              icon: Icons.calendar_today_rounded,
                              color: AppTheme.info,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20.h).toSliver,

              // Quick Actions Section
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
                        childAspectRatio: 3.0,
                        children: [
                          ActionCard(
                            title: 'Staff',
                            icon: Icons.badge_rounded,
                            color: AppTheme.primaryBlue,
                            onTap: () => Get.toNamed('/admin-staff-management'),
                          ),
                          ActionCard(
                            title: 'Payments',
                            icon: Icons.payment_rounded,
                            color: AppTheme.success,
                            onTap: () => Get.toNamed('/admin-payment-management'),
                          ),
                          ActionCard(
                            title: 'Audit Trail',
                            icon: Icons.history_rounded,
                            color: AppTheme.warning,
                            onTap: () => Get.toNamed('/admin-audit-trail'),
                          ),
                          ActionCard(
                            title: 'Search',
                            icon: Icons.search_rounded,
                            color: AppTheme.info,
                            onTap: () => Get.toNamed('/global-member-search'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20.h).toSliver,

              // Recent Activity Section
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
                      ActivityCard(
                        title: 'New Member Registration',
                        description: 'John Doe joined Premium plan',
                        time: '2m ago',
                        icon: Icons.person_add_rounded,
                        color: AppTheme.success,
                      ),
                      SizedBox(height: 10.h),
                      ActivityCard(
                        title: 'Payment Received',
                        description: '₹5,000 from Sarah Wilson',
                        time: '15m ago',
                        icon: Icons.payment_rounded,
                        color: AppTheme.primaryBlue,
                      ),
                      SizedBox(height: 10.h),
                      ActivityCard(
                        title: 'Staff Update',
                        description: 'Trainer Alex assigned to 5 members',
                        time: '1h ago',
                        icon: Icons.people_rounded,
                        color: AppTheme.warning,
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom padding for navigation bar
              SliverToBoxAdapter(child: SizedBox(height: 100.h)),
            ],
          ),
        ),
      ),
    );
  }
}

// Extension to convert SizedBox to Sliver
extension SizedBoxExtension on SizedBox {
  Widget get toSliver => SliverToBoxAdapter(child: this);
}

