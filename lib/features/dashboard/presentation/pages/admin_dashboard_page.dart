import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_theme.dart';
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
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.pureWhite,
          boxShadow: [BoxShadow(color: AppTheme.pureBlack.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -4))],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: isActive ? AppTheme.primaryGradient : null,
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isActive ? activeIcon : inactiveIcon, size: 24, color: isActive ? AppTheme.pureWhite : AppTheme.darkGray),
              const SizedBox(height: 4),
              Text(label, style: AppTheme.labelSmall.copyWith(color: isActive ? AppTheme.pureWhite : AppTheme.darkGray, fontWeight: isActive ? FontWeight.w700 : FontWeight.w500)),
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
                  decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(AppTheme.radiusXXL), boxShadow: AppTheme.glowShadow),
                  child: Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(color: AppTheme.pureWhite, shape: BoxShape.circle),
                        child: const Icon(Icons.admin_panel_settings_rounded, size: 32, color: AppTheme.primaryBlue),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Admin Dashboard', style: AppTheme.headlineSmall.copyWith(color: AppTheme.pureWhite, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            Text('Manage Everything', style: AppTheme.bodySmall.copyWith(color: AppTheme.pureWhite.withOpacity(0.9))),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Get.toNamed('/admin-reports'),
                        icon: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: AppTheme.pureWhite.withOpacity(0.2), shape: BoxShape.circle),
                          child: const Icon(Icons.analytics_rounded, color: AppTheme.pureWhite, size: 22),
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
                      Text('Overview', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('245', 'Members', Icons.people_rounded, AppTheme.primaryBlue)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildStatCard('12', 'Staff', Icons.badge_rounded, AppTheme.success)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('₹2.4L', 'Revenue', Icons.currency_rupee_rounded, AppTheme.warning)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildStatCard('42', 'Today', Icons.calendar_today_rounded, AppTheme.info)),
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
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Recent Activity', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      _buildActivityCard('New Member Registration', 'John Doe joined Premium plan', Icons.person_add_rounded, AppTheme.success),
                      const SizedBox(height: 12),
                      _buildActivityCard('Payment Received', '₹5,000 from Sarah Wilson', Icons.payment_rounded, AppTheme.primaryBlue),
                      const SizedBox(height: 12),
                      _buildActivityCard('Staff Update', 'Trainer Alex assigned to 5 members', Icons.people_rounded, AppTheme.warning),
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
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
            child: Icon(icon, color: color, size: 24),
          ),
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
            Container(
              padding: const EdgeInsets.all(10), // Reduced from 12 to 10
              decoration: BoxDecoration(gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]), borderRadius: BorderRadius.circular(AppTheme.radiusMD), boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))]),
              child: Icon(icon, color: AppTheme.pureWhite, size: 24), // Reduced from 28 to 24
            ),
            const SizedBox(height: 8), // Reduced from 12 to 8
            Text(title, style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w700, fontSize: 13), textAlign: TextAlign.center), // Reduced font size
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(String title, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.pureWhite, borderRadius: BorderRadius.circular(AppTheme.radiusLG), boxShadow: AppTheme.cardShadow),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
            child: Icon(icon, color: color, size: 24),
          ),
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
          Text('2m ago', style: AppTheme.labelSmall.copyWith(color: AppTheme.mediumGray)),
        ],
      ),
    );
  }
}
