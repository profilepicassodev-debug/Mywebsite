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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: Text(
          'SETTINGS',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontSize: 18.sp,
            letterSpacing: 2.0,
          ),
        ),
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                strokeWidth: 3,
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(NeonTheme.spacingXL),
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
                  SizedBox(height: NeonTheme.spacingLG),
                  _buildSettingsSection(
                    'Email Settings',
                    Icons.email_rounded,
                    NeonTheme.neonYellow,
                    [
                      _buildSettingsItem('Email Templates', 'Manage email templates', Icons.email_outlined, () => Get.toNamed(AppRoutes.adminSettingsEmail)),
                      _buildSettingsItem('Notifications', 'Email notification settings', Icons.notifications_rounded, () {}),
                    ],
                  ),
                  SizedBox(height: NeonTheme.spacingLG),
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
                ],
              ),
            ),
    );
  }

  Widget _buildSettingsSection(String title, IconData icon, Color color, List<Widget> items) {
    return Container(
      margin: EdgeInsets.only(bottom: NeonTheme.spacingXL),
      padding: EdgeInsets.all(NeonTheme.spacingXL),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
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
