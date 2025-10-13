import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';

class MassageSpaceLandingPage extends StatefulWidget {
  const MassageSpaceLandingPage({super.key});

  @override
  State<MassageSpaceLandingPage> createState() => _MassageSpaceLandingPageState();
}

class _MassageSpaceLandingPageState extends State<MassageSpaceLandingPage> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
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
                  height: 280,
                  margin: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF00BCD4), Color(0xFF00ACC1)]),
                    borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                    boxShadow: [BoxShadow(color: const Color(0xFF00BCD4).withOpacity(0.3), blurRadius: 24)],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: AppTheme.pureWhite.withOpacity(0.2), borderRadius: BorderRadius.circular(AppTheme.radiusLG)),
                          child: const Icon(Icons.spa_rounded, size: 48, color: AppTheme.pureWhite),
                        ),
                        const SizedBox(height: 24),
                        Text('MASSAGE SPACE', style: AppTheme.displayMedium.copyWith(color: AppTheme.pureWhite, fontWeight: FontWeight.w900, letterSpacing: 2)),
                        const SizedBox(height: 8),
                        Text('Relax, Rejuvenate, Restore', style: AppTheme.titleMedium.copyWith(color: AppTheme.pureWhite.withOpacity(0.9))),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Our Services', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      _buildServiceCard('Swedish Massage', '60 min • Full Body Relaxation', Icons.self_improvement_rounded, const Color(0xFF00BCD4)),
                      const SizedBox(height: 12),
                      _buildServiceCard('Deep Tissue', '75 min • Muscle Pain Relief', Icons.fitness_center_rounded, const Color(0xFF0097A7)),
                      const SizedBox(height: 12),
                      _buildServiceCard('Sports Massage', '45 min • Performance Recovery', Icons.sports_rounded, const Color(0xFF00838F)),
                      const SizedBox(height: 12),
                      _buildServiceCard('Aromatherapy', '90 min • Stress & Anxiety Relief', Icons.local_florist_rounded, const Color(0xFF006064)),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Benefits', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildBenefitCard('Stress Relief', Icons.mood_rounded, const Color(0xFF4CAF50))),
                          const SizedBox(width: 12),
                          Expanded(child: _buildBenefitCard('Pain Reduction', Icons.healing_rounded, const Color(0xFFFF9800))),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildBenefitCard('Better Sleep', Icons.nightlight_round_rounded, const Color(0xFF9C27B0))),
                          const SizedBox(width: 12),
                          Expanded(child: _buildBenefitCard('Flexibility', Icons.accessibility_new_rounded, const Color(0xFF2196F3))),
                        ],
                      ),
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

  Widget _buildServiceCard(String title, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.pureWhite, borderRadius: BorderRadius.circular(AppTheme.radiusLG), boxShadow: AppTheme.cardShadow),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.mediumGray),
        ],
      ),
    );
  }

  Widget _buildBenefitCard(String title, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.pureWhite, borderRadius: BorderRadius.circular(AppTheme.radiusLG), boxShadow: AppTheme.cardShadow),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 12),
          Text(title, style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
