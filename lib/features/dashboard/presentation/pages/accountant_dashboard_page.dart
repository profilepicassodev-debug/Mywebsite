import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../accountant/presentation/pages/expenses_page.dart';

class AccountantDashboardPage extends StatefulWidget {
  const AccountantDashboardPage({super.key});

  @override
  State<AccountantDashboardPage> createState() => _AccountantDashboardPageState();
}

class _AccountantDashboardPageState extends State<AccountantDashboardPage> with SingleTickerProviderStateMixin {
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
                    gradient: const LinearGradient(colors: [Color(0xFF4CAF50), Color(0xFF388E3C)]),
                    borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                    boxShadow: [BoxShadow(color: Color(0xFF4CAF50).withValues(alpha: 0.3), blurRadius: 20.r)],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: const BoxDecoration(color: AppTheme.pureWhite, shape: BoxShape.circle),
                        child: Icon(Icons.account_balance_wallet_rounded, size: 28.sp, color: Color(0xFF4CAF50)),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Accountant', style: AppTheme.headlineSmall.copyWith(color: AppTheme.pureWhite, fontWeight: FontWeight.w900, fontSize: 20.sp)),
                            SizedBox(height: 4.h),
                            Text(user?.name ?? 'Accountant', style: AppTheme.bodySmall.copyWith(color: AppTheme.pureWhite.withValues(alpha: 0.9), fontSize: 13.sp)),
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
                      Text('Financial Overview', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800, fontSize: 18.sp)),
                      SizedBox(height: 16.h),
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('Monthly Revenue', '₹2,50,000', Icons.trending_up_rounded, Colors.green)),
                          SizedBox(width: 12.w),
                          Expanded(child: _buildStatCard('Monthly Expenses', '₹85,000', Icons.trending_down_rounded, Colors.red)),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('Pending Payments', '5', Icons.pending_rounded, Colors.orange)),
                          SizedBox(width: 12.w),
                          Expanded(child: _buildStatCard('Cash Balance', '₹1,65,000', Icons.account_balance_rounded, Colors.blue)),
                        ],
                      ),
                      SizedBox(height: 24.h),
                      Text('Quick Actions', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800, fontSize: 18.sp)),
                      SizedBox(height: 16.h),
                      _buildQuickAction('PT Sessions', Icons.fitness_center_rounded, Colors.blue, () {}),
                      SizedBox(height: 12.h),
                      _buildQuickAction('Staff Attendance', Icons.people_rounded, Colors.purple, () {}),
                      SizedBox(height: 12.h),
                      _buildQuickAction('Expenses', Icons.receipt_rounded, Colors.red, () {
                        Get.to(() => const ExpensesPage());
                      }),
                      SizedBox(height: 12.h),
                      _buildQuickAction('Cash Handover', Icons.handshake_rounded, Colors.green, () {}),
                      SizedBox(height: 12.h),
                      _buildQuickAction('Monthly Sales', Icons.bar_chart_rounded, Colors.orange, () {}),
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

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(color: AppTheme.pureWhite, borderRadius: BorderRadius.circular(AppTheme.radiusXL), boxShadow: [BoxShadow(color: AppTheme.pureBlack.withValues(alpha: 0.05), blurRadius: 10.r)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24.sp),
          SizedBox(height: 12.h),
          Text(value, style: AppTheme.headlineMedium.copyWith(fontWeight: FontWeight.w900, fontSize: 20.sp)),
          SizedBox(height: 4.h),
          Text(title, style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray, fontSize: 12.sp)),
        ],
      ),
    );
  }

  Widget _buildQuickAction(String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusXL),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(color: AppTheme.pureWhite, borderRadius: BorderRadius.circular(AppTheme.radiusXL), boxShadow: [BoxShadow(color: AppTheme.pureBlack.withValues(alpha: 0.05), blurRadius: 10.r)]),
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
      ),
    );
  }
}

