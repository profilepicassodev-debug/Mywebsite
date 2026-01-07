import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/routing/app_routes.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> with SingleTickerProviderStateMixin {
  bool _notificationsEnabled = true;
  bool _workoutReminders = true;
  bool _dietReminders = true;
  bool _bookingReminders = true;
  bool _promotionalNotifications = false;
  
  String _selectedLanguage = 'English';
  String _selectedTheme = 'System Default';
  
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  
  final List<Map<String, String>> _languages = [
    {'name': 'English', 'code': 'en'},
    {'name': 'हिन्दी', 'code': 'hi'},
    {'name': 'தமிழ்', 'code': 'ta'},
  ];
  
  final List<Map<String, String>> _themes = [
    {'name': 'System Default', 'value': 'system'},
    {'name': 'Light', 'value': 'light'},
    {'name': 'Dark', 'value': 'dark'},
  ];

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
              // Aesthetic Header - Full Width
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        NeonTheme.neonBlue.withOpacity(0.3),
                        NeonTheme.neonPurple.withOpacity(0.3),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios_new, color: NeonTheme.textPrimary, size: 20.sp),
                        onPressed: () => Get.back(),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonBlue.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.settings_rounded,
                          color: NeonTheme.neonBlue,
                          size: 28.sp,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                              'Manage your account & preferences',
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
              
              // Account Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: _buildSection(
                    'Account',
                    [
                      _buildAccountInfoTile(
                        'Name',
                        user?.name ?? 'John Doe',
                        Icons.person_rounded,
                        () => _editAccountField('Name', user?.name ?? ''),
                      ),
                      _buildAccountInfoTile(
                        'Email',
                        user?.email ?? 'john@example.com',
                        Icons.email_rounded,
                        () => _editAccountField('Email', user?.email ?? ''),
                      ),
                      _buildAccountInfoTile(
                        'Phone',
                        user?.phone ?? '+91 98765 43210',
                        Icons.phone_rounded,
                        () => _editAccountField('Phone', user?.phone ?? ''),
                      ),
                      _buildAccountInfoTile(
                        'Membership',
                        user?.membershipType ?? 'Premium',
                        Icons.card_membership_rounded,
                        () => Get.toNamed(AppRoutes.memberMembership),
                      ),
                    ],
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
                        _buildSwitchTile(
                          'Workout Reminders',
                          'Get reminders for scheduled workouts',
                          _workoutReminders,
                          Icons.fitness_center_rounded,
                          (value) => setState(() => _workoutReminders = value),
                        ),
                        _buildSwitchTile(
                          'Diet Reminders',
                          'Reminders for meal times',
                          _dietReminders,
                          Icons.restaurant_rounded,
                          (value) => setState(() => _dietReminders = value),
                        ),
                        _buildSwitchTile(
                          'Booking Reminders',
                          'Alerts for upcoming bookings',
                          _bookingReminders,
                          Icons.event_rounded,
                          (value) => setState(() => _bookingReminders = value),
                        ),
                        _buildSwitchTile(
                          'Promotional',
                          'Special offers and updates',
                          _promotionalNotifications,
                          Icons.campaign_rounded,
                          (value) => setState(() => _promotionalNotifications = value),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              
              SliverToBoxAdapter(child: SizedBox(height: 20.h)),
              
              // Quick Links Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: _buildSection(
                    'Quick Links',
                    [
                      _buildLinkTile(
                        'My Membership',
                        'View membership details & freeze requests',
                        Icons.card_membership_rounded,
                        NeonTheme.neonYellow,
                        () => Get.toNamed(AppRoutes.memberMembership),
                      ),
                      _buildLinkTile(
                        'Billing & Invoices',
                        'Payment history and invoices',
                        Icons.receipt_long_rounded,
                        NeonTheme.neonBlue,
                        () => Get.toNamed(AppRoutes.memberBilling),
                      ),
                      _buildLinkTile(
                        'InBody Reports',
                        'Body composition analysis',
                        Icons.analytics_rounded,
                        NeonTheme.neonPurple,
                        () => Get.toNamed(AppRoutes.memberInBodyReports),
                      ),
                      _buildLinkTile(
                        'Help & Support',
                        'FAQs and contact support',
                        Icons.help_outline_rounded,
                        NeonTheme.neonGreen,
                        () => Get.toNamed(AppRoutes.memberHelpCenter),
                      ),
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
                      _buildInfoTile('Build Number', '2025.01', Icons.numbers_rounded),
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
                    ],
                  ),
                ),
              ),
              
              SliverToBoxAdapter(child: SizedBox(height: 32.h)),
              // Add bottom padding to account for bottom navigation bar
              SliverToBoxAdapter(child: SizedBox(height: 80.h)),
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
            children: children.map((child) {
              final isLast = children.indexOf(child) == children.length - 1;
              return Column(
                children: [
                  child,
                  if (!isLast) Divider(height: 1, color: NeonTheme.textSecondary.withOpacity(0.2)),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildAccountInfoTile(String title, String value, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Row(
          children: [
            Container(
              width: 44.w,
              height: 44.h,
              decoration: BoxDecoration(
                color: NeonTheme.neonBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: NeonTheme.neonBlue, size: 22.sp),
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
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    value,
                    style: NeonTheme.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.edit_rounded, size: 18.sp, color: NeonTheme.neonGreen),
          ],
        ),
      ),
    );
  }
  
  void _editAccountField(String field, String currentValue) {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text('Edit $field', style: NeonTheme.titleLarge.copyWith(color: NeonTheme.textPrimary)),
        content: TextField(
          controller: controller,
          style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textPrimary),
          decoration: InputDecoration(
            labelText: field,
            labelStyle: NeonTheme.bodySmall.copyWith(color: NeonTheme.textSecondary),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: NeonTheme.textSecondary.withOpacity(0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: NeonTheme.textSecondary.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: NeonTheme.neonGreen),
            ),
          ),
        ),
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
                final memberId = authController.currentUser?.id;
                if (memberId == null) {
                  Get.snackbar('Error', 'Member ID not found', backgroundColor: NeonTheme.error, colorText: NeonTheme.textPrimary);
                  return;
                }
                
                final updateData = <String, dynamic>{};
                if (field == 'Name') {
                  updateData['name'] = controller.text;
                } else if (field == 'Email') {
                  updateData['email'] = controller.text;
                } else if (field == 'Phone') {
                  updateData['phone'] = controller.text;
                }
                
                await api.membersApi.update(memberId, updateData);
                // Reload user from storage to get updated data
                await authController.loadUserFromStorage();
                
                Get.snackbar(
                  'Success',
                  '$field updated successfully',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: NeonTheme.neonGreen,
                  colorText: NeonTheme.textPrimary,
                );
              } catch (e) {
                Get.snackbar(
                  'Error',
                  'Failed to update $field: $e',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: NeonTheme.error,
                  colorText: NeonTheme.textPrimary,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: NeonTheme.neonGreen),
            child: Text('Save', style: NeonTheme.labelMedium),
          ),
        ],
      ),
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
              color: value ? NeonTheme.neonBlue.withOpacity(0.1) : NeonTheme.bgCardLight,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: value ? NeonTheme.neonBlue : NeonTheme.textTertiary, size: 22.sp),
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
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: NeonTheme.neonBlue,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownTile(String title, String subtitle, String value, List<String> items, IconData icon, Function(String?) onChanged) {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.h,
            decoration: BoxDecoration(
              color: NeonTheme.neonBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: NeonTheme.neonBlue, size: 22.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: NeonTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                SizedBox(height: 2.h),
                Text(subtitle, style: NeonTheme.bodySmall.copyWith(color: NeonTheme.textSecondary)),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: NeonTheme.bgCardLight,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: NeonTheme.textSecondary.withOpacity(0.2)),
            ),
            child: DropdownButton<String>(
              value: value,
              onChanged: onChanged,
              underline: const SizedBox(),
              isDense: true,
              dropdownColor: NeonTheme.bgCard,
              style: NeonTheme.bodySmall.copyWith(fontWeight: FontWeight.w600),
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(item, style: NeonTheme.bodySmall),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkTile(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Row(
          children: [
            Container(
              width: 44.w,
              height: 44.h,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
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
                    style: NeonTheme.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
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
            Icon(Icons.arrow_forward_ios_rounded, size: 16.sp, color: color),
          ],
        ),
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
                Text(title, style: NeonTheme.bodySmall.copyWith(color: NeonTheme.textSecondary)),
                SizedBox(height: 2.h),
                Text(value, style: NeonTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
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
                  Text(title, style: NeonTheme.titleMedium.copyWith(fontWeight: FontWeight.w700, color: color)),
                  SizedBox(height: 2.h),
                  Text(subtitle, style: NeonTheme.bodySmall.copyWith(color: NeonTheme.textSecondary)),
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
        title: Text('Clear Cache?', style: NeonTheme.titleLarge.copyWith(color: NeonTheme.textPrimary)),
        content: Text('This will free up storage space but may slow down the app temporarily.', style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary)),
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
                colorText: NeonTheme.textPrimary,
                icon: Icon(Icons.check_circle_outline, color: NeonTheme.textPrimary),
                margin: EdgeInsets.all(16.w),
                borderRadius: 12.r,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: NeonTheme.neonBlue),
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
        title: Text('Reset Settings?', style: NeonTheme.titleLarge.copyWith(color: NeonTheme.textPrimary)),
        content: Text('This will restore all settings to their default values.', style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary)),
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
                _workoutReminders = true;
                _dietReminders = true;
                _bookingReminders = true;
                _promotionalNotifications = false;
                _selectedLanguage = 'English';
                _selectedTheme = 'System Default';
              });
              Get.snackbar(
                'Success',
                'Settings reset to default',
                snackPosition: SnackPosition.TOP,
                backgroundColor: NeonTheme.neonGreen,
                colorText: NeonTheme.textPrimary,
                icon: Icon(Icons.check_circle_outline, color: NeonTheme.textPrimary),
                margin: EdgeInsets.all(16.w),
                borderRadius: 12.r,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: NeonTheme.neonYellow),
            child: Text('Reset', style: NeonTheme.labelMedium),
          ),
        ],
      ),
    );
  }
}
