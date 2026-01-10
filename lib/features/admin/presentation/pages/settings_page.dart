import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/routing/app_routes.dart';

class AdminSettingsPage extends StatefulWidget {
  const AdminSettingsPage({super.key});

  @override
  State<AdminSettingsPage> createState() => _AdminSettingsPageState();
}

class _AdminSettingsPageState extends State<AdminSettingsPage> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                  strokeWidth: 3,
                ),
              )
            : CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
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
                              color: NeonTheme.textSecondary.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(
                              Icons.settings_rounded,
                              color: NeonTheme.textSecondary,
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
                                  'Manage system settings',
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
                  // Settings Sections
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
              child: Column(
                children: [
                  _buildSettingsSection(
                    'General Settings',
                    Icons.business_rounded,
                    NeonTheme.neonBlue,
                    [
                      _buildSettingsItem('General', 'Update gym information', Icons.store_rounded, () => Get.toNamed(AppRoutes.adminSettingsGeneral)),
                      _buildSettingsItem('Locations', 'Manage locations', Icons.location_on_rounded, () => Get.toNamed(AppRoutes.adminLocations)),
                      _buildSettingsItem('Membership Plans', 'Manage membership plans', Icons.card_membership_rounded, () => Get.toNamed(AppRoutes.adminMembershipPlans)),
                      _buildSettingsItem('Equipment', 'Manage gym equipment', Icons.fitness_center_rounded, () => Get.toNamed(AppRoutes.adminEquipment)),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  _buildSettingsSection(
                    'Email Settings',
                    Icons.email_rounded,
                    NeonTheme.neonYellow,
                    [
                      _buildSettingsItem('Email Templates', 'Manage email templates', Icons.email_outlined, () => Get.toNamed(AppRoutes.adminSettingsEmail)),
                      _buildSettingsItem('Notifications', 'Email notification settings', Icons.notifications_rounded, () {}),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  _buildSettingsSection(
                    'Integrations',
                    Icons.integration_instructions_rounded,
                    NeonTheme.neonPurple,
                    [
                      _buildSettingsItem('Integrations', 'Manage all integrations', Icons.power_settings_new_rounded, () => Get.toNamed(AppRoutes.adminSettingsIntegrations)),
                      _buildSettingsItem('eSSL Integration', 'Biometric system settings', Icons.fingerprint_rounded, () => Get.toNamed(AppRoutes.adminEssl)),
                      _buildSettingsItem('InBody Integration', 'InBody device settings', Icons.monitor_weight_rounded, () => Get.toNamed(AppRoutes.adminInBody)),
                    ],
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection(String title, IconData icon, Color color, List<Widget> items) {
    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 20.0,
      accentColor: color,
      enableGlow: true,
      margin: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50.w,
                height: 50.w,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(icon, color: color, size: 26.sp),
              ),
              SizedBox(width: NeonTheme.spacingMD),
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16.sp,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          SizedBox(height: NeonTheme.spacingXL),
          ...items,
        ],
      ),
    );
  }

  Widget _buildSettingsItem(String title, String subtitle, IconData icon, [VoidCallback? onTap]) {
    return PremiumListCard(
      title: title,
      subtitle: subtitle,
      leadingIcon: icon,
      accentColor: NeonTheme.neonBlue,
      onTap: onTap ?? () {
        Get.snackbar('Info', '$title settings coming soon');
      },
      padding: EdgeInsets.all(NeonTheme.spacingLG),
    );
  }
}
