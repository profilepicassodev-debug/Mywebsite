import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/routing/app_routes.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    _animController = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    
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
          child: SlideTransition(
            position: _slideAnimation,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Profile Header
                SliverToBoxAdapter(
                  child: Container(
                    margin: EdgeInsets.all(20.w),
                    padding: EdgeInsets.all(28.w),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                      boxShadow: AppTheme.glowShadow,
                      image: const DecorationImage(
                        image: AssetImage('assets/images/full-body-image-sporty-brunette-female-doing-squats-with-barbell-gym-club.jpg'),
                        fit: BoxFit.cover,
                        colorFilter: ColorFilter.mode(
                          Color(0xFF1F5BEC), // AppTheme.primaryBlue
                          BlendMode.overlay,
                        ),
                      ),
                      gradient: AppTheme.primaryGradient,
                    ),
                    child: Column(
                      children: [
                        // Profile Picture
                        Stack(
                          children: [
                            Container(
                              width: 120.w,
                              height: 120.h,
                              decoration: BoxDecoration(
                                color: AppTheme.pureWhite,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppTheme.pureWhite, width: 4),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.pureBlack.withValues(alpha: 0.1),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              padding: EdgeInsets.all(24.w),
                              child: Image.asset(
                                'assets/images/logo.png',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(Icons.person_rounded, size: 60.sp, color: AppTheme.primaryBlue);
                                },
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [AppTheme.success, AppTheme.success.withValues(alpha: 0.8)],
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppTheme.pureWhite, width: 3),
                                ),
                                child: Icon(Icons.camera_alt_rounded, color: AppTheme.pureWhite, size: 18.sp),
                              ),
                            ),
                          ],
                        ),
                        
                        SizedBox(height: 20.h),
                        
                        // Name
                        Text(
                          user?.name ?? 'John Doe',
                          style: AppTheme.headlineMedium.copyWith(
                            color: AppTheme.pureWhite,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        
                        SizedBox(height: 8.h),
                        
                        // Member ID
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                          decoration: BoxDecoration(
                            color: AppTheme.pureWhite.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          ),
                          child: Text(
                            'ID: TG00001165',
                            style: AppTheme.titleSmall.copyWith(
                              color: AppTheme.pureWhite,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        
                        SizedBox(height: 12.h),
                        
                        // Membership Type
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                          decoration: BoxDecoration(
                            color: AppTheme.pureWhite,
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star_rounded, color: AppTheme.warning, size: 18.sp),
                              SizedBox(width: 8.w),
                              Text(
                                user?.membershipType ?? 'Premium Member',
                                style: AppTheme.titleSmall.copyWith(
                                  color: AppTheme.primaryBlue,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Stats Row
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Row(
                      children: [
                        Expanded(child: _buildStatCard('24', 'Workouts', Icons.fitness_center_rounded, AppTheme.success)),
                        SizedBox(width: 12.w),
                        Expanded(child: _buildStatCard('12', 'Days Active', Icons.calendar_today_rounded, AppTheme.primaryBlue)),
                        SizedBox(width: 12.w),
                        Expanded(child: _buildStatCard('85%', 'Progress', Icons.trending_up_rounded, AppTheme.warning)),
                      ],
                    ),
                  ),
                ),
                
                SliverToBoxAdapter(child: SizedBox(height: 28.h)),
                
                // Menu Options
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.pureWhite,
                        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                        boxShadow: AppTheme.cardShadow,
                      ),
                      child: Column(
                        children: [
                          _buildProfileOption(
                            'Edit Profile',
                            'Update your personal information',
                            Icons.edit_rounded,
                            AppTheme.primaryBlue,
                            () {},
                          ),
                          const Divider(height: 1),
                          _buildProfileOption(
                            'My QR Code',
                            'Show your check-in QR code',
                            Icons.qr_code_2_rounded,
                            AppTheme.success,
                            () => Get.toNamed(AppRoutes.memberQRCheckIn),
                          ),
                          const Divider(height: 1),
                          _buildProfileOption(
                            'Billing & Invoices',
                            'View payment history',
                            Icons.receipt_long_rounded,
                            AppTheme.warning,
                            () => Get.toNamed(AppRoutes.memberBilling),
                          ),
                          const Divider(height: 1),
                          _buildProfileOption(
                            'Settings',
                            'App preferences and notifications',
                            Icons.settings_rounded,
                            AppTheme.darkGray,
                            () => Get.toNamed(AppRoutes.settings),
                          ),
                          const Divider(height: 1),
                          _buildProfileOption(
                            'Help & Support',
                            'Get help and contact us',
                            FontAwesomeIcons.circleQuestion,
                            AppTheme.info,
                            () {
                              Get.snackbar('Coming Soon', 'Help Center page is under development', snackPosition: SnackPosition.TOP);
                            },
                          ),
                          const Divider(height: 1),
                          _buildProfileOption(
                            'About TheXL Gym',
                            'Learn more about us',
                            FontAwesomeIcons.circleInfo,
                            AppTheme.mediumGray,
                            () {
                              Get.snackbar('Coming Soon', 'About page is under development', snackPosition: SnackPosition.TOP);
                            },
                          ),
                          const Divider(height: 1),
                          _buildProfileOption(
                            'Privacy Policy',
                            'View our privacy policy',
                            Icons.privacy_tip_rounded,
                            AppTheme.mediumGray,
                            () {
                              Get.snackbar('Coming Soon', 'Privacy Policy page is under development', snackPosition: SnackPosition.TOP);
                            },
                          ),
                          const Divider(height: 1),
                          _buildProfileOption(
                            'Terms & Conditions',
                            'Read our terms',
                            Icons.description_rounded,
                            AppTheme.mediumGray,
                            () {
                              Get.snackbar('Coming Soon', 'Terms & Conditions page is under development', snackPosition: SnackPosition.TOP);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                
                // Danger Zone
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.pureWhite,
                        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                        boxShadow: AppTheme.cardShadow,
                      ),
                      child: Column(
                        children: [
                          _buildProfileOption(
                            'Delete Account',
                            'Permanently delete your account',
                            Icons.delete_forever_rounded,
                            AppTheme.error,
                            _showDeleteAccountDialog,
                          ),
                          const Divider(height: 1),
                          _buildProfileOption(
                            'Sign Out',
                            'Sign out from this device',
                            FontAwesomeIcons.arrowRightFromBracket,
                            AppTheme.error,
                            _handleSignOut,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                SliverToBoxAdapter(child: SizedBox(height: 28.h)),
                
                // Version Info
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      children: [
                        Text(
                          'Version 1.3.11',
                          style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '© 2025 TheXL Gym. All rights reserved.',
                          style: AppTheme.labelSmall.copyWith(color: AppTheme.mediumGray),
                        ),
                      ],
                    ),
                  ),
                ),
                
                SliverToBoxAdapter(child: SizedBox(height: 80.h)), // Added bottom padding
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24.sp),
          SizedBox(height: 8.h),
          Text(
            value,
            style: AppTheme.titleLarge.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: AppTheme.labelSmall.copyWith(color: AppTheme.darkGray),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProfileOption(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.h,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
              child: Icon(icon, color: color, size: 22.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w700)),
                  SizedBox(height: 2.h),
                  Text(subtitle, style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 16.sp, color: AppTheme.mediumGray),
          ],
        ),
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXL)),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: AppTheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
              child: Icon(Icons.warning_rounded, color: AppTheme.error, size: 28.sp),
            ),
            SizedBox(width: 12.w),
            const Expanded(child: Text('Delete Account?')),
          ],
        ),
        content: Text(
          'This action cannot be undone. All your data will be permanently deleted.',
          style: AppTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Get.snackbar(
                'Account Deletion',
                'Request submitted. Our team will contact you shortly.',
                snackPosition: SnackPosition.TOP,
                backgroundColor: AppTheme.error,
                colorText: AppTheme.pureWhite,
                icon: const Icon(Icons.info_outline, color: AppTheme.pureWhite),
                margin: EdgeInsets.all(16.w),
                borderRadius: AppTheme.radiusMD,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _handleSignOut() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXL)),
        title: const Text('Sign Out?'),
        content: Text('Are you sure you want to sign out?', style: AppTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Get.find<AuthController>().logout();
              Get.offAllNamed(AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
