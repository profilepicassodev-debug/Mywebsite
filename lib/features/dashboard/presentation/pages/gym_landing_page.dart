import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class GymLandingPage extends StatefulWidget {
  const GymLandingPage({super.key});

  @override
  State<GymLandingPage> createState() => _GymLandingPageState();
}

class _GymLandingPageState extends State<GymLandingPage> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 800),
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
              // Hero Header
              SliverToBoxAdapter(
                child: Container(
                  height: 280.h,
                  margin: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                    boxShadow: AppTheme.glowShadow,
                  ),
                  child: Stack(
                    children: [
                      // Background pattern
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                          child: Stack(
                            children: [
                              Image.asset(
                                'assets/images/gym-workout-1100x733.jpg',
                                fit: BoxFit.cover,
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppTheme.primaryBlue.withValues(alpha: 0.85),
                                      AppTheme.accentBlue.withValues(alpha: 0.85),
                                    ],
                                  ),
                                ),
                              ),
                              CustomPaint(
                                painter: _GridPatternPainter(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Content
                      Padding(
                        padding: EdgeInsets.all(32.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: AppTheme.pureWhite.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                              ),
                              child: Icon(
                                Icons.fitness_center_rounded, size: 48.sp,
                                color: AppTheme.pureWhite,
                              ),
                            ),
                            SizedBox(height: 24.h),
                            Text(
                              'GYM',
                              style: AppTheme.displayMedium.copyWith(
                                color: AppTheme.pureWhite,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Transform Your Body & Mind',
                              style: AppTheme.titleMedium.copyWith(
                                color: AppTheme.pureWhite.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Quick Actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Quick Actions', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      SizedBox(height: 16.h),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 10.h,
                        childAspectRatio: 3.0, // Increased to prevent overflow
                        children: [
                          _buildActionCard('Book Session', Icons.event_available_rounded, AppTheme.primaryBlue, () {}),
                          _buildActionCard('Locate Us', Icons.location_on_rounded, AppTheme.error, _launchMaps),
                          _buildActionCard('Programs', Icons.format_list_bulleted_rounded, AppTheme.success, () {}),
                          _buildActionCard('Trainers', Icons.people_rounded, AppTheme.warning, () {}),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(child: SizedBox(height: 28.h)),

              // Programs
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Our Programs', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      SizedBox(height: 16.h),
                      _buildProgramCard(
                        'Strength Training',
                        'Build muscle and increase strength',
                        Icons.fitness_center_rounded,
                        AppTheme.primaryBlue,
                      ),
                      SizedBox(height: 12.h),
                      _buildProgramCard(
                        'Cardio Workouts',
                        'Improve endurance and burn calories',
                        Icons.directions_run_rounded,
                        AppTheme.error,
                      ),
                      SizedBox(height: 12.h),
                      _buildProgramCard(
                        'Yoga & Flexibility',
                        'Enhance flexibility and mindfulness',
                        Icons.self_improvement_rounded,
                        AppTheme.success,
                      ),
                      SizedBox(height: 12.h),
                      _buildProgramCard(
                        'Personal Training',
                        'One-on-one customized sessions',
                        Icons.person_rounded,
                        AppTheme.warning,
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(child: SizedBox(height: 28.h)),

              // Video Testimonials
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Success Stories', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                      SizedBox(height: 16.h),
                      Container(
                        height: 200.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                          image: const DecorationImage(
                            image: AssetImage('assets/images/man-training-gym.jpg'),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Stack(
                          children: [
                            // Dark overlay
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.2),
                                    Colors.black.withValues(alpha: 0.6),
                                  ],
                                ),
                              ),
                            ),
                            // Content
                            Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(20.w),
                                    decoration: BoxDecoration(
                                      gradient: AppTheme.primaryGradient,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.play_arrow_rounded, color: AppTheme.pureWhite, size: 40.sp),
                                  ),
                                  SizedBox(height: 16.h),
                                  Text(
                                    'Watch Our Members Transform',
                                    style: AppTheme.titleMedium.copyWith(
                                      color: AppTheme.pureWhite,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(child: SizedBox(height: 32.h)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: AppTheme.pureWhite,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.7)]),
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Icon(icon, color: AppTheme.pureWhite, size: 28.sp),
            ),
            SizedBox(height: 12.h),
            Text(title, style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildProgramCard(String title, String description, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 60.w,
            height: 60.h,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Icon(icon, color: color, size: 30.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                SizedBox(height: 4.h),
                Text(description, style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, size: 16.sp, color: AppTheme.mediumGray),
        ],
      ),
    );
  }

  void _launchMaps() async {
    final url = Uri.parse('https://maps.google.com/?q=TheXL+Gym');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar(
        'Error',
        'Could not open maps',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppTheme.error,
        colorText: AppTheme.pureWhite,
      );
    }
  }
}

class _GridPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.pureWhite.withValues(alpha: 0.05)
      ..strokeWidth = 1.5;

    const spacing = 30.0;
    for (double i = 0; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
