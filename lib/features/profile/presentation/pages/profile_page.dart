import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/routing/app_routes.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser;
    
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Profile Header
            SliverToBoxAdapter(
              child: Container(
                height: 280.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      NeonTheme.neonBlue.withOpacity(0.8),
                      NeonTheme.neonPurple.withOpacity(0.8),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/full-body-image-sporty-brunette-female-doing-squats-with-barbell-gym-club.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container();
                        },
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.6),
                            Colors.black.withOpacity(0.8),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 16.h,
                      left: 20.w,
                      right: 20.w,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'PROFILE',
                            style: NeonTheme.titleLarge.copyWith(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Get.toNamed(AppRoutes.settings),
                            icon: Icon(Icons.settings_rounded, color: Colors.white, size: 24.sp),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 20.h,
                      left: 0,
                      right: 0,
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              Container(
                                width: 100.w,
                                height: 100.w,
                                decoration: BoxDecoration(
                                  color: NeonTheme.bgCard,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 4),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    'assets/images/logo.png',
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Icon(Icons.person_rounded, size: 50.sp, color: NeonTheme.neonGreen);
                                    },
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: EdgeInsets.all(8.w),
                                  decoration: BoxDecoration(
                                    color: NeonTheme.neonGreen,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 3),
                                  ),
                                  child: Icon(Icons.camera_alt_rounded, color: Colors.white, size: 18.sp),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            user?.name ?? 'Member',
                            style: NeonTheme.headlineMedium.copyWith(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(100.r),
                              border: Border.all(color: Colors.white.withOpacity(0.3)),
                            ),
                            child: Text(
                              'ID: ${user?.id?.substring(0, 8) ?? 'TG00001165'}',
                              style: NeonTheme.labelMedium.copyWith(
                                fontSize: 12.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonYellow.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(100.r),
                              border: Border.all(color: NeonTheme.neonYellow, width: 1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.star_rounded, color: NeonTheme.neonYellow, size: 18.sp),
                                SizedBox(width: 6.w),
                                Text(
                                  (user?.membershipType ?? 'basic').toUpperCase(),
                                  style: NeonTheme.labelMedium.copyWith(
                                    fontSize: 14.sp,
                                    color: NeonTheme.neonYellow,
                                    fontWeight: FontWeight.w800,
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
            
            // Statistics Cards
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
                child: Row(
                  children: [
                    Expanded(child: _buildStatCard('24', 'Workouts', Icons.fitness_center_rounded, NeonTheme.neonGreen)),
                    SizedBox(width: 12.w),
                    Expanded(child: _buildStatCard('12', 'Days Active', Icons.calendar_today_rounded, NeonTheme.neonBlue)),
                    SizedBox(width: 12.w),
                    Expanded(child: _buildStatCard('85%', 'Progress', Icons.trending_up_rounded, NeonTheme.neonOrange)),
                  ],
                ),
              ),
            ),
            
            SliverToBoxAdapter(child: SizedBox(height: 24.h)),
            
            // Profile Options
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Container(
                  decoration: NeonTheme.modernCard(),
                  child: Column(
                    children: [
                      _buildProfileOption(
                        'Edit Profile',
                        'Update your personal information',
                        Icons.edit_rounded,
                        NeonTheme.neonBlue,
                        () => Get.toNamed(AppRoutes.editProfile),
                      ),
                      const Divider(height: 1, color: Colors.white10),
                      _buildProfileOption(
                        'My Attendance',
                        'View your attendance history',
                        Icons.login_rounded,
                        NeonTheme.neonGreen,
                        () => Get.toNamed(AppRoutes.memberAttendance),
                      ),
                      const Divider(height: 1, color: Colors.white10),
                      _buildProfileOption(
                        'Billing & Invoices',
                        'View payment history',
                        Icons.receipt_long_rounded,
                        NeonTheme.neonOrange,
                        () => Get.toNamed(AppRoutes.memberBilling),
                      ),
                      const Divider(height: 1, color: Colors.white10),
                      _buildProfileOption(
                        'Settings',
                        'App preferences and notifications',
                        Icons.settings_rounded,
                        NeonTheme.neonPurple,
                        () => Get.toNamed(AppRoutes.settings),
                      ),
                      const Divider(height: 1, color: Colors.white10),
                      _buildProfileOption(
                        'Help & Support',
                        'Get help and contact us',
                        FontAwesomeIcons.circleQuestion,
                        NeonTheme.neonPink,
                        () => Get.toNamed(AppRoutes.memberHelpCenter),
                      ),
                      const Divider(height: 1, color: Colors.white10),
                      _buildProfileOption(
                        'About TheXL Gym',
                        'Learn more about us',
                        FontAwesomeIcons.circleInfo,
                        NeonTheme.textSecondary,
                        () {
                          Get.snackbar('About', 'TheXL Gym - Your fitness journey starts here', snackPosition: SnackPosition.TOP);
                        },
                      ),
                      const Divider(height: 1, color: Colors.white10),
                      _buildProfileOption(
                        'Privacy Policy',
                        'View our privacy policy',
                        Icons.privacy_tip_rounded,
                        NeonTheme.textSecondary,
                        () {
                          Get.snackbar('Privacy Policy', 'Privacy policy page coming soon', snackPosition: SnackPosition.TOP);
                        },
                      ),
                      const Divider(height: 1, color: Colors.white10),
                      _buildProfileOption(
                        'Terms & Conditions',
                        'Read our terms',
                        Icons.description_rounded,
                        NeonTheme.textSecondary,
                        () {
                          Get.snackbar('Terms & Conditions', 'Terms page coming soon', snackPosition: SnackPosition.TOP);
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
                  decoration: NeonTheme.modernCard(
                    accentColor: NeonTheme.error,
                    borderRadius: 16,
                  ),
                  child: Column(
                    children: [
                      _buildProfileOption(
                        'Delete Account',
                        'Permanently delete your account',
                        Icons.delete_forever_rounded,
                        NeonTheme.error,
                        _showDeleteAccountDialog,
                      ),
                      const Divider(height: 1, color: Colors.white10),
                      _buildProfileOption(
                        'Sign Out',
                        'Sign out from this device',
                        FontAwesomeIcons.arrowRightFromBracket,
                        NeonTheme.error,
                        _handleSignOut,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            SliverToBoxAdapter(child: SizedBox(height: 32.h)),
            
            // Version Info
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    Text(
                      'Version 1.3.11',
                      style: NeonTheme.bodySmall.copyWith(
                        fontSize: 12.sp,
                        color: NeonTheme.textTertiary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '© 2025 TheXL Gym. All rights reserved.',
                      style: NeonTheme.bodySmall.copyWith(
                        fontSize: 10.sp,
                        color: NeonTheme.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            SliverToBoxAdapter(child: SizedBox(height: 20.h)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: NeonTheme.modernCard(
        accentColor: color,
        borderRadius: 16,
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            style: NeonTheme.headlineMedium.copyWith(
              fontSize: 20.sp,
              fontWeight: FontWeight.w900,
              color: color,
              height: 1.2,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: NeonTheme.bodySmall.copyWith(
              fontSize: 12.sp,
              color: NeonTheme.textSecondary,
            ),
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
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: color, size: 22.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: NeonTheme.titleMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: NeonTheme.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: NeonTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 16.sp, color: NeonTheme.textSecondary),
          ],
        ),
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: NeonTheme.error.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(Icons.warning_rounded, color: NeonTheme.error, size: 28.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                'Delete Account?',
                style: NeonTheme.titleLarge.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: Text(
          'This action cannot be undone. All your data will be permanently deleted.',
          style: NeonTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: NeonTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Get.snackbar(
                'Account Deletion',
                'Request submitted. Our team will contact you shortly.',
                snackPosition: SnackPosition.TOP,
                backgroundColor: NeonTheme.error,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: NeonTheme.error),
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
        backgroundColor: NeonTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text('Sign Out?', style: NeonTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
        content: Text('Are you sure you want to sign out?', style: NeonTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: NeonTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Get.find<AuthController>().logout();
              Get.offAllNamed(AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(backgroundColor: NeonTheme.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
