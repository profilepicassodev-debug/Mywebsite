import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/routing/app_routes.dart';

class CafeSettingsPage extends StatefulWidget {
  const CafeSettingsPage({super.key});

  @override
  State<CafeSettingsPage> createState() => _CafeSettingsPageState();
}

class _CafeSettingsPageState extends State<CafeSettingsPage> with SingleTickerProviderStateMixin {
  bool _notificationsEnabled = true;
  bool _orderNotifications = true;
  bool _stockAlerts = true;
  
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _animController = AnimationController(
      duration: const Duration(milliseconds: 600),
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
    final authController = Get.find<AuthController>();
    final user = authController.currentUser;
    
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Aesthetic Header - Full Width (Member Design System Style)
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonPurple.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.settings_rounded,
                          color: NeonTheme.neonPurple,
                          size: 28.sp,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'SETTINGS',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Manage your preferences',
                              style: NeonTheme.bodySmall.copyWith(
                                fontSize: 12.sp,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              SliverToBoxAdapter(child: SizedBox(height: 20.h)),
              
              // Profile Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: PremiumCard(
                    padding: EdgeInsets.all(20.w),
                    child: Row(
                      children: [
                        Container(
                          width: 56.w,
                          height: 56.w,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [NeonTheme.neonPurple, NeonTheme.neonBlue],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              (user?.name ?? 'C').substring(0, 1).toUpperCase(),
                              style: TextStyle(
                                fontSize: 24.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.name ?? 'Café Staff',
                                style: NeonTheme.titleLarge.copyWith(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w800,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                user?.email ?? '',
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 13.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              SliverToBoxAdapter(child: SizedBox(height: 20.h)),
              
              // Notifications Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: _buildSection(
                    'Notifications',
                    [
                      _buildSwitchTile(
                        'Enable Notifications',
                        'Receive push notifications',
                        _notificationsEnabled,
                        Icons.notifications_rounded,
                        (value) => setState(() => _notificationsEnabled = value),
                      ),
                      if (_notificationsEnabled) ...[
                        Divider(height: 1, color: Colors.white.withOpacity(0.1)),
                        _buildSwitchTile(
                          'Order Notifications',
                          'Get alerts for new orders',
                          _orderNotifications,
                          Icons.shopping_cart_rounded,
                          (value) => setState(() => _orderNotifications = value),
                        ),
                        Divider(height: 1, color: Colors.white.withOpacity(0.1)),
                        _buildSwitchTile(
                          'Stock Alerts',
                          'Low stock warnings',
                          _stockAlerts,
                          Icons.inventory_2_rounded,
                          (value) => setState(() => _stockAlerts = value),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              
              SliverToBoxAdapter(child: SizedBox(height: 20.h)),
              
              // App Info Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: _buildSection(
                    'App Information',
                    [
                      _buildInfoTile('Version', '1.3.11', Icons.info_rounded),
                      Divider(height: 1, color: Colors.white.withOpacity(0.1)),
                      _buildInfoTile('Build Number', '2025.01', Icons.numbers_rounded),
                      Divider(height: 1, color: Colors.white.withOpacity(0.1)),
                      _buildInfoTile('Last Updated', 'January 2025', Icons.update_rounded),
                    ],
                  ),
                ),
              ),
              
              SliverToBoxAdapter(child: SizedBox(height: 20.h)),
              
              // Action Buttons
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    children: [
                      _buildActionButton(
                        'Clear Cache',
                        'Free up storage space',
                        Icons.cleaning_services_rounded,
                        NeonTheme.neonBlue,
                        _handleClearCache,
                      ),
                      SizedBox(height: 12.h),
                      _buildActionButton(
                        'Reset Settings',
                        'Restore default settings',
                        Icons.restore_rounded,
                        NeonTheme.neonYellow,
                        _handleResetSettings,
                      ),
                      SizedBox(height: 12.h),
                      _buildActionButton(
                        'Logout',
                        'Sign out of your account',
                        Icons.logout_rounded,
                        NeonTheme.error,
                        _handleLogout,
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

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 12.h),
          child: Text(
            title,
            style: NeonTheme.headlineSmall.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        PremiumCard(
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, IconData icon, Function(bool) onChanged) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.h,
            decoration: BoxDecoration(
              color: value ? NeonTheme.neonPurple.withOpacity(0.1) : NeonTheme.bgCardLight,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: value ? NeonTheme.neonPurple : NeonTheme.textTertiary, size: 22.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: NeonTheme.bodyMedium.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: NeonTheme.bodySmall.copyWith(
                    fontSize: 12.sp,
                    color: NeonTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: NeonTheme.neonPurple,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String title, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.h,
            decoration: BoxDecoration(
              color: NeonTheme.bgCardLight,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: NeonTheme.textTertiary, size: 22.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: NeonTheme.bodySmall.copyWith(
                    fontSize: 12.sp,
                    color: NeonTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Text(
                  value,
                  style: NeonTheme.bodyMedium.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: PremiumCard(
        accentColor: color,
        padding: EdgeInsets.all(20.w),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.h,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: color, size: 24.sp),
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
                      color: color,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: NeonTheme.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: NeonTheme.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 16.sp, color: color),
          ],
        ),
      ),
    );
  }

  void _handleClearCache() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text('Clear Cache?', style: NeonTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
        content: Text('This will free up storage space but may slow down the app temporarily.', style: NeonTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: NeonTheme.labelMedium.copyWith(color: NeonTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Get.snackbar(
                'Success',
                'Cache cleared successfully',
                snackPosition: SnackPosition.TOP,
                backgroundColor: NeonTheme.neonGreen,
                colorText: Colors.white,
                icon: Icon(Icons.check_circle_outline, color: Colors.white),
                margin: EdgeInsets.all(16.w),
                borderRadius: 12.r,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: NeonTheme.neonPurple),
            child: Text('Clear', style: NeonTheme.labelMedium),
          ),
        ],
      ),
    );
  }

  void _handleResetSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text('Reset Settings?', style: NeonTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
        content: Text('This will restore all settings to their default values.', style: NeonTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: NeonTheme.labelMedium.copyWith(color: NeonTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _notificationsEnabled = true;
                _orderNotifications = true;
                _stockAlerts = true;
              });
              Get.snackbar(
                'Success',
                'Settings reset to default',
                snackPosition: SnackPosition.TOP,
                backgroundColor: NeonTheme.neonGreen,
                colorText: Colors.white,
                icon: Icon(Icons.check_circle_outline, color: Colors.white),
                margin: EdgeInsets.all(16.w),
                borderRadius: 12.r,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: NeonTheme.neonYellow,
              foregroundColor: Colors.black,
            ),
            child: Text('Reset', style: NeonTheme.labelMedium.copyWith(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text('Logout?', style: NeonTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
        content: Text('Are you sure you want to sign out of your account?', style: NeonTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: NeonTheme.labelMedium.copyWith(color: NeonTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                final authController = Get.find<AuthController>();
                await authController.logout();
                Get.offAllNamed(AppRoutes.login);
                Get.snackbar(
                  'Logged Out',
                  'You have been successfully logged out',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: NeonTheme.neonGreen,
                  colorText: Colors.white,
                  icon: Icon(Icons.check_circle_outline, color: Colors.white),
                  margin: EdgeInsets.all(16.w),
                  borderRadius: 12.r,
                );
              } catch (e) {
                Get.snackbar(
                  'Error',
                  'Failed to logout: $e',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: NeonTheme.error,
                  colorText: Colors.white,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: NeonTheme.error),
            child: Text('Logout', style: NeonTheme.labelMedium),
          ),
        ],
      ),
    );
  }
}