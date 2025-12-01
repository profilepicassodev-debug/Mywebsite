import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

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
    
    return GlassScaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Header
              SliverAppBar(
                expandedHeight: 140.h,
                floating: false,
                pinned: true,
                backgroundColor: AppTheme.primaryBlue,
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: true,
                  titlePadding: EdgeInsetsDirectional.only(bottom: 16.h),
                  title: Text(
                    'Settings',
                    style: AppTheme.titleLarge.copyWith(
                      color: AppTheme.pureWhite,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                    ),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: EdgeInsets.only(top: 70.h, left: 20.w, right: 20.w),
                        child: Text(
                          'Customize your experience',
                          textAlign: TextAlign.center,
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.pureWhite.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                leading: IconButton(
                  onPressed: () => Get.back(),
                  icon: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: AppTheme.pureWhite.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    ),
                    child: Icon(Icons.arrow_back_ios_new, color: AppTheme.pureWhite, size: 18.sp),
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
                        () {},
                      ),
                      _buildAccountInfoTile(
                        'Email',
                        user?.email ?? 'john@example.com',
                        Icons.email_rounded,
                () {},
              ),
                      _buildAccountInfoTile(
                        'Phone',
                        user?.phone ?? '+91 98765 43210',
                        Icons.phone_rounded,
                () {},
              ),
                      _buildAccountInfoTile(
                        'Membership',
                        user?.membershipType ?? 'Premium',
                        Icons.card_membership_rounded,
                () {},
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
              
              // Preferences Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: _buildSection(
                    'Preferences',
                    [
                      _buildDropdownTile(
                        'Language',
                        'Choose your preferred language',
                        _selectedLanguage,
                        _languages.map((lang) => lang['name'] as String).toList(),
                        Icons.language_rounded,
                        (value) => setState(() => _selectedLanguage = value!),
                      ),
                      _buildDropdownTile(
                        'Theme',
                        'App appearance',
                        _selectedTheme,
                        _themes.map((theme) => theme['name'] as String).toList(),
                        Icons.palette_rounded,
                        (value) => setState(() => _selectedTheme = value!),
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
                        AppTheme.info,
                        _handleClearCache,
                      ),
                      SizedBox(height: 12.h),
                      _buildActionButton(
                        'Reset Settings',
                        'Restore default settings',
                        Icons.restore_rounded,
                        AppTheme.warning,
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
            style: AppTheme.titleMedium.copyWith(
              fontWeight: FontWeight.w800,
              color: AppTheme.darkGray,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.pureWhite,
            borderRadius: BorderRadius.circular(AppTheme.radiusXL),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Column(
            children: children.map((child) {
              final isLast = children.indexOf(child) == children.length - 1;
              return Column(
                children: [
                  child,
                  if (!isLast) const Divider(height: 1),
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
                color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
              child: Icon(icon, color: AppTheme.primaryBlue, size: 22.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
                  SizedBox(height: 2.h),
                  Text(value, style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Icon(Icons.edit_rounded, size: 18.sp, color: AppTheme.mediumGray),
          ],
        ),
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
              color: value ? AppTheme.primaryBlue.withValues(alpha: 0.1) : AppTheme.lightGray,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Icon(icon, color: value ? AppTheme.primaryBlue : AppTheme.darkGray, size: 22.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w600)),
                SizedBox(height: 2.h),
                Text(subtitle, style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.primaryBlue,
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
              color: AppTheme.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Icon(icon, color: AppTheme.primaryBlue, size: 22.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w600)),
                SizedBox(height: 2.h),
                Text(subtitle, style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppTheme.offWhite,
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              border: Border.all(color: AppTheme.lightGray),
            ),
            child: DropdownButton<String>(
              value: value,
              onChanged: onChanged,
              underline: const SizedBox(),
              isDense: true,
              style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w600),
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
            ),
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
              color: AppTheme.lightGray,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Icon(icon, color: AppTheme.darkGray, size: 22.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
                SizedBox(height: 2.h),
                Text(value, style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w600)),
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
      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: AppTheme.pureWhite,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          boxShadow: AppTheme.cardShadow,
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
            ),
            child: Row(
              children: [
                Container(
              width: 48.w,
              height: 48.h,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  ),
                  child: Icon(icon, color: color, size: 24.sp),
                ),
                SizedBox(width: 16.w),
                Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w700, color: color)),
                  SizedBox(height: 2.h),
                  Text(subtitle, style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXL)),
        title: const Text('Clear Cache?'),
        content: const Text('This will free up storage space but may slow down the app temporarily.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Get.snackbar(
                'Success',
                'Cache cleared successfully',
                snackPosition: SnackPosition.TOP,
                backgroundColor: AppTheme.success,
                colorText: AppTheme.pureWhite,
                icon: const Icon(Icons.check_circle_outline, color: AppTheme.pureWhite),
                margin: EdgeInsets.all(16.w),
                borderRadius: AppTheme.radiusMD,
              );
            },
            child: const Text('Clear'),
                ),
              ],
            ),
    );
  }

  void _handleResetSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXL)),
        title: const Text('Reset Settings?'),
        content: const Text('This will restore all settings to their default values.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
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
                backgroundColor: AppTheme.success,
                colorText: AppTheme.pureWhite,
                icon: const Icon(Icons.check_circle_outline, color: AppTheme.pureWhite),
                margin: EdgeInsets.all(16.w),
                borderRadius: AppTheme.radiusMD,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.warning),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
