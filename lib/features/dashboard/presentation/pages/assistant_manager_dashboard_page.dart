import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class AssistantManagerDashboardPage extends StatefulWidget {
  const AssistantManagerDashboardPage({super.key});

  @override
  State<AssistantManagerDashboardPage> createState() => _AssistantManagerDashboardPageState();
}

class _AssistantManagerDashboardPageState extends State<AssistantManagerDashboardPage> with SingleTickerProviderStateMixin {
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
                      gradient: const LinearGradient(colors: [Color(0xFF009688), Color(0xFF00796B)]),
                      borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                    ),
                  child: Row(
                    children: [
                      Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: const BoxDecoration(color: AppTheme.pureWhite, shape: BoxShape.circle),
                        child: Icon(Icons.assistant_rounded, size: 28.sp, color: Color(0xFF009688)),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Assistant Manager', style: AppTheme.headlineSmall.copyWith(color: AppTheme.pureWhite, fontWeight: FontWeight.w900, fontSize: 20.sp)),
                            SizedBox(height: 4.h),
                            Text(user?.name ?? 'Manager', style: AppTheme.bodySmall.copyWith(color: AppTheme.pureWhite.withValues(alpha: 0.9), fontSize: 13.sp)),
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
                      Text('Management Overview', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800, fontSize: 18.sp)),
                      SizedBox(height: 16.h),
                      Row(
                        children: [
                          Expanded(child: StatCard(title: 'Total Members', value: '320', icon: Icons.people_rounded, color: Colors.blue)),
                          SizedBox(width: 12.w),
                          Expanded(child: StatCard(title: 'Total Staff', value: '45', icon: Icons.groups_rounded, color: Colors.green)),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(child: StatCard(title: 'Monthly Revenue', value: '₹2.5L', icon: Icons.trending_up_rounded, color: Colors.purple)),
                          SizedBox(width: 12.w),
                          Expanded(child: StatCard(title: 'Pending Tasks', value: '8', icon: Icons.pending_rounded, color: Colors.orange)),
                        ],
                      ),
                      SizedBox(height: 24.h),
                      Text('Quick Actions', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800, fontSize: 18.sp)),
                      SizedBox(height: 16.h),
                      _buildQuickAction('Members', Icons.people_rounded, Colors.blue, () {}),
                      SizedBox(height: 12.h),
                      _buildQuickAction('Staff', Icons.groups_rounded, Colors.green, () {}),
                      SizedBox(height: 12.h),
                      _buildQuickAction('Payments', Icons.payment_rounded, Colors.purple, () {}),
                      SizedBox(height: 12.h),
                      _buildQuickAction('Reports', Icons.analytics_rounded, Colors.orange, () {}),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction(String title, IconData icon, Color color, VoidCallback onTap) {
    return GlassCard.strong(
      onTap: onTap,
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(child: Text(title, style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 15.sp))),
          Icon(Icons.chevron_right_rounded, color: AppTheme.darkGray, size: 24.sp),
        ],
      ),
    );
  }
}

