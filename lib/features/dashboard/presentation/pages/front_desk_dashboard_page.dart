import 'package:flutter/material.dart';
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
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF00BCD4), Color(0xFF00ACC1)]), borderRadius: BorderRadius.circular(AppTheme.radiusXXL), boxShadow: [BoxShadow(color: const Color(0xFF00BCD4).withOpacity(0.3), blurRadius: 24)]),
                  child: Row(
                    children: [
                      Container(width: 64, height: 64, decoration: const BoxDecoration(color: AppTheme.pureWhite, shape: BoxShape.circle), child: const Icon(Icons.desk_rounded, size: 32, color: Color(0xFF00BCD4))),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Front Desk', style: AppTheme.headlineSmall.copyWith(color: AppTheme.pureWhite, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            Text(user?.name ?? 'Reception', style: AppTheme.bodySmall.copyWith(color: AppTheme.pureWhite.withOpacity(0.9))),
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
                      Text('Today\'s Activity', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('54', 'Check-ins', Icons.login_rounded, const Color(0xFF00BCD4))),
                          const SizedBox(width: 12),
                          Expanded(child: _buildStatCard('8', 'New Members', Icons.person_add_rounded, AppTheme.success)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('₹12.5K', 'Collected', Icons.currency_rupee_rounded, AppTheme.primaryBlue)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildStatCard('16', 'Bookings', Icons.event_rounded, AppTheme.warning)),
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
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Recent Activity', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      _buildActivityCard('Check-in', 'John Doe checked in', '2 min ago', const Color(0xFF00BCD4)),
                      const SizedBox(height: 12),
                      _buildActivityCard('New Member', 'Sarah Wilson registered', '15 min ago', AppTheme.success),
                      const SizedBox(height: 12),
                      _buildActivityCard('Payment', '₹5,000 received from Mike', '30 min ago', AppTheme.primaryBlue),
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

  Widget _buildActivityCard(String title, String subtitle, String time, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.pureWhite, borderRadius: BorderRadius.circular(AppTheme.radiusLG), boxShadow: AppTheme.cardShadow),
      child: Row(
        children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(AppTheme.radiusMD)), child: Icon(Icons.notifications_rounded, color: color, size: 24)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
              ],
            ),
          ),
          Text(time, style: AppTheme.labelSmall.copyWith(color: AppTheme.mediumGray)),
        ],
      ),
    );
  }
}
