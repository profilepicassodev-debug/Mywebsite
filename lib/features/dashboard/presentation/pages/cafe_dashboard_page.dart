import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';

class CafeDashboardPage extends StatefulWidget {
  const CafeDashboardPage({super.key});

  @override
  State<CafeDashboardPage> createState() => _CafeDashboardPageState();
}

class _CafeDashboardPageState extends State<CafeDashboardPage> with SingleTickerProviderStateMixin {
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
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF8E24AA), Color(0xFFAB47BC)]), borderRadius: BorderRadius.circular(AppTheme.radiusXXL), boxShadow: [BoxShadow(color: const Color(0xFF8E24AA).withOpacity(0.3), blurRadius: 24)]),
                  child: Row(
                    children: [
                      Container(width: 64, height: 64, decoration: const BoxDecoration(color: AppTheme.pureWhite, shape: BoxShape.circle), child: const Icon(Icons.local_cafe_rounded, size: 32, color: Color(0xFF8E24AA))),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Cafe Dashboard', style: AppTheme.headlineSmall.copyWith(color: AppTheme.pureWhite, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            Text(user?.name ?? 'Cafe Staff', style: AppTheme.bodySmall.copyWith(color: AppTheme.pureWhite.withOpacity(0.9))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Today\'s Overview', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('42', 'Orders', Icons.receipt_long_rounded, const Color(0xFF8E24AA))),
                          const SizedBox(width: 12),
                          Expanded(child: _buildStatCard('28', 'Served', Icons.check_circle_rounded, AppTheme.success)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('14', 'Pending', Icons.pending_rounded, AppTheme.warning)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildStatCard('₹4.2K', 'Revenue', Icons.currency_rupee_rounded, AppTheme.primaryBlue)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Quick Actions', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 2.1, // Increased to 2.1 to fix 19px overflow
                        children: [
                          _buildActionCard('Diet Queue', Icons.queue_rounded, const Color(0xFF8E24AA), () => Get.toNamed('/cafe-diet-queue')),
                          _buildActionCard('Mark Served', Icons.done_all_rounded, AppTheme.success, () => Get.toNamed('/cafe-meal-served')),
                          _buildActionCard('Reports', Icons.analytics_rounded, AppTheme.primaryBlue, () => Get.toNamed('/cafe-reports')),
                          _buildActionCard('Menu', Icons.restaurant_menu_rounded, AppTheme.warning, () {}),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pending Orders', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      _buildOrderCard('Protein Bowl', 'John Doe', '10:30 AM', const Color(0xFF8E24AA)),
                      const SizedBox(height: 12),
                      _buildOrderCard('Green Smoothie', 'Sarah Wilson', '11:00 AM', AppTheme.success),
                      const SizedBox(height: 12),
                      _buildOrderCard('Quinoa Salad', 'Mike Johnson', '11:15 AM', AppTheme.primaryBlue),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.pureWhite, borderRadius: BorderRadius.circular(AppTheme.radiusLG), boxShadow: AppTheme.cardShadow),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(AppTheme.radiusMD)), child: Icon(icon, color: color, size: 24)),
          const SizedBox(height: 16),
          Text(value, style: AppTheme.headlineMedium.copyWith(fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 4),
          Text(label, style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
        ],
      ),
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      child: Container(
        padding: const EdgeInsets.all(12), // Reduced from 16 to 12
        decoration: BoxDecoration(color: AppTheme.pureWhite, borderRadius: BorderRadius.circular(AppTheme.radiusLG), boxShadow: AppTheme.cardShadow),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]), borderRadius: BorderRadius.circular(AppTheme.radiusMD), boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))]), child: Icon(icon, color: AppTheme.pureWhite, size: 24)), // Reduced from 28 to 24
            const SizedBox(height: 8), // Reduced from 12 to 8
            Text(title, style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w700, fontSize: 13), textAlign: TextAlign.center), // Reduced font size
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(String item, String member, String time, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.pureWhite, borderRadius: BorderRadius.circular(AppTheme.radiusLG), boxShadow: AppTheme.cardShadow),
      child: Row(
        children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(AppTheme.radiusMD)), child: Icon(Icons.restaurant_rounded, color: color, size: 24)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item, style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('$member • $time', style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: AppTheme.warning.withOpacity(0.1), borderRadius: BorderRadius.circular(AppTheme.radiusFull)),
            child: Text('Pending', style: AppTheme.labelSmall.copyWith(color: AppTheme.warning, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
