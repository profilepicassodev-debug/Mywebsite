import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';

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
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF00C853), Color(0xFF00E676)]), borderRadius: BorderRadius.circular(AppTheme.radiusXXL), boxShadow: [BoxShadow(color: const Color(0xFF00C853).withOpacity(0.3), blurRadius: 24)]),
                  child: Row(
                    children: [
                      Container(width: 64, height: 64, decoration: const BoxDecoration(color: AppTheme.pureWhite, shape: BoxShape.circle), child: const Icon(Icons.fitness_center_rounded, size: 32, color: Color(0xFF00C853))),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Trainer Dashboard', style: AppTheme.headlineSmall.copyWith(color: AppTheme.pureWhite, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            Text(user?.name ?? 'Trainer', style: AppTheme.bodySmall.copyWith(color: AppTheme.pureWhite.withOpacity(0.9))),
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
                      Text('Today\'s Stats', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('24', 'Assigned', Icons.people_rounded, AppTheme.success)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildStatCard('8', 'Sessions', Icons.event_rounded, AppTheme.primaryBlue)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('6', 'Completed', Icons.check_circle_rounded, AppTheme.success)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildStatCard('2', 'Pending', Icons.pending_rounded, AppTheme.warning)),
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
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Upcoming Sessions', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      _buildSessionCard('Personal Training', '10:00 AM', 'John Doe', AppTheme.success),
                      const SizedBox(height: 12),
                      _buildSessionCard('Strength Training', '02:00 PM', 'Sarah Wilson', AppTheme.primaryBlue),
                      const SizedBox(height: 12),
                      _buildSessionCard('Cardio Session', '04:30 PM', 'Mike Johnson', AppTheme.warning),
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

  Widget _buildSessionCard(String title, String time, String member, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.pureWhite, borderRadius: BorderRadius.circular(AppTheme.radiusLG), boxShadow: AppTheme.cardShadow),
      child: Row(
        children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(AppTheme.radiusMD)), child: Icon(Icons.fitness_center_rounded, color: color, size: 24)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('$time • $member', style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.mediumGray),
        ],
      ),
    );
  }
}
