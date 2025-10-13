import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';

class NutriCafeLandingPage extends StatefulWidget {
  const NutriCafeLandingPage({super.key});

  @override
  State<NutriCafeLandingPage> createState() => _NutriCafeLandingPageState();
}

class _NutriCafeLandingPageState extends State<NutriCafeLandingPage> with SingleTickerProviderStateMixin {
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
                  height: 280.h,
                  margin: const EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF8E24AA), Color(0xFFAB47BC)]),
                    borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                    boxShadow: [BoxShadow(color: const Color(0xFF8E24AA).withOpacity(0.3), blurRadius: 24)],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(32.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16.w),
                          decoration: BoxDecoration(color: AppTheme.pureWhite.withOpacity(0.2), borderRadius: BorderRadius.circular(AppTheme.radiusLG)),
                          child: const Icon(Icons.restaurant_menu_rounded, size: 48.sp, color: AppTheme.pureWhite),
                        ),
                        const SizedBox(height: 24.h),
                        Text('NUTRI CAFE', style: AppTheme.displayMedium.copyWith(color: AppTheme.pureWhite, fontWeight: FontWeight.w900, letterSpacing: 2)),
                        const SizedBox(height: 8.h),
                        Text('Healthy Meals, Delicious Taste', style: AppTheme.titleMedium.copyWith(color: AppTheme.pureWhite.withOpacity(0.9))),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Menu Categories', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16.h),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 10.h,
                        childAspectRatio: 3.0, // Increased to prevent overflow
                        children: [
                          _buildMenuCard('Protein Bowls', Icons.rice_bowl_rounded, const Color(0xFFFF6B6B)),
                          _buildMenuCard('Smoothies', Icons.local_drink_rounded, const Color(0xFF4ECDC4)),
                          _buildMenuCard('Salads', Icons.eco_rounded, const Color(0xFF95E1D3)),
                          _buildMenuCard('Snacks', Icons.fastfood_rounded, const Color(0xFFFFA07A)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 28.h)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Featured Items', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16.h),
                      _buildFeaturedItem('Power Protein Bowl', '420 kcal • 35g Protein', Icons.rice_bowl_rounded, const Color(0xFF8E24AA)),
                      const SizedBox(height: 12.h),
                      _buildFeaturedItem('Green Detox Smoothie', '180 kcal • Rich in Vitamins', Icons.local_drink_rounded, const Color(0xFF00BCD4)),
                      const SizedBox(height: 12.h),
                      _buildFeaturedItem('Quinoa Salad Bowl', '320 kcal • High Fiber', Icons.eco_rounded, const Color(0xFF4CAF50)),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32.h)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(String title, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20.w),
      decoration: BoxDecoration(color: AppTheme.pureWhite, borderRadius: BorderRadius.circular(AppTheme.radiusLG), boxShadow: AppTheme.cardShadow),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(14.w),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
            child: Icon(icon, color: color, size: 28.sp),
          ),
          const SizedBox(height: 12.h),
          Text(title, style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildFeaturedItem(String title, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20.w),
      decoration: BoxDecoration(color: AppTheme.pureWhite, borderRadius: BorderRadius.circular(AppTheme.radiusLG), boxShadow: AppTheme.cardShadow),
      child: Row(
        children: [
          Container(
            width: 60.w,
            height: 60.h,
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(AppTheme.radiusMD)),
            child: Icon(icon, color: color, size: 30.sp),
          ),
          const SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4.h),
                Text(subtitle, style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, size: 16.sp, color: AppTheme.mediumGray),
        ],
      ),
    );
  }
}
