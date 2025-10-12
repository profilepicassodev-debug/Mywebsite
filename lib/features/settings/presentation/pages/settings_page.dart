import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/models/user_role.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  final AuthController _authController = Get.find<AuthController>();
  
  // Settings state
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  String _selectedLanguage = 'English';
  String _selectedTheme = 'Light';

  final List<Map<String, dynamic>> _languages = [
    {'name': 'English', 'code': 'en'},
    {'name': 'Hindi', 'code': 'hi'},
    {'name': 'Marathi', 'code': 'mr'},
    {'name': 'Spanish', 'code': 'es'},
  ];

  final List<Map<String, dynamic>> _themes = [
    {'name': 'Light', 'code': 'light'},
    {'name': 'Dark', 'code': 'dark'},
    {'name': 'System', 'code': 'system'},
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Settings',
          style: GoogleFonts.poppins(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(
            Icons.arrow_back,
            color: AppTheme.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Profile Section
              _buildUserProfileSection(),
              SizedBox(height: 30.h),
              
              // Account Settings
              _buildSectionHeader('Account Settings'),
              SizedBox(height: 16.h),
              _buildSettingsOption(
                'Personal Information',
                Icons.person,
                AppTheme.primaryColor,
                () => _showPersonalInfoDialog(),
              ),
              _buildSettingsOption(
                'Change Password',
                Icons.lock,
                AppTheme.secondaryColor,
                () => _showChangePasswordDialog(),
              ),
              _buildSettingsOption(
                'Privacy Settings',
                Icons.shield,
                AppTheme.accentColor,
                () => _showPrivacySettingsDialog(),
              ),
              
              SizedBox(height: 30.h),
              
              // App Settings
              _buildSectionHeader('App Settings'),
              SizedBox(height: 16.h),
              _buildToggleOption(
                'Notifications',
                Icons.notifications,
                AppTheme.warningColor,
                _notificationsEnabled,
                (value) => setState(() => _notificationsEnabled = value),
              ),
              _buildToggleOption(
                'Dark Mode',
                Icons.dark_mode,
                AppTheme.infoColor,
                _darkModeEnabled,
                (value) => setState(() => _darkModeEnabled = value),
              ),
              _buildToggleOption(
                'Sound',
                Icons.volume_up,
                AppTheme.successColor,
                _soundEnabled,
                (value) => setState(() => _soundEnabled = value),
              ),
              _buildToggleOption(
                'Vibration',
                Icons.vibration,
                AppTheme.primaryColor,
                _vibrationEnabled,
                (value) => setState(() => _vibrationEnabled = value),
              ),
              _buildDropdownOption(
                'Language',
                Icons.language,
                AppTheme.secondaryColor,
                _selectedLanguage,
                _languages.map((lang) => lang['name'] as String).toList(),
                (value) => setState(() => _selectedLanguage = value),
              ),
              _buildDropdownOption(
                'Theme',
                Icons.palette,
                AppTheme.accentColor,
                _selectedTheme,
                _themes.map((theme) => theme['name'] as String).toList(),
                (value) => setState(() => _selectedTheme = value),
              ),
              
              SizedBox(height: 30.h),
              
              // Business Settings (Admin Only)
              if (_authController.currentUser?.role.name == 'admin') ...[
                _buildSectionHeader('Business Settings'),
                SizedBox(height: 16.h),
                _buildSettingsOption(
                  'Employee Management',
                  Icons.people,
                  AppTheme.primaryColor,
                  () => _showEmployeeManagementDialog(),
                ),
                _buildSettingsOption(
                  'Accessory Item Management',
                  Icons.inventory,
                  AppTheme.secondaryColor,
                  () => _showAccessoryManagementDialog(),
                ),
                _buildSettingsOption(
                  'System Configuration',
                  Icons.settings,
                  AppTheme.accentColor,
                  () => _showSystemConfigDialog(),
                ),
                _buildSettingsOption(
                  'Backup & Restore',
                  Icons.backup,
                  AppTheme.warningColor,
                  () => _showBackupDialog(),
                ),
                SizedBox(height: 30.h),
              ],
              
              // Support
              _buildSectionHeader('Support'),
              SizedBox(height: 16.h),
              _buildSettingsOption(
                'Help Center',
                Icons.help,
                AppTheme.infoColor,
                () => _showHelpCenter(),
              ),
              _buildSettingsOption(
                'Contact Support',
                Icons.headset,
                AppTheme.primaryColor,
                () => _showContactSupport(),
              ),
              _buildSettingsOption(
                'Report Bug',
                Icons.bug_report,
                AppTheme.warningColor,
                () => _showReportBug(),
              ),
              _buildSettingsOption(
                'About App',
                Icons.info,
                AppTheme.textSecondary,
                () => _showAboutApp(),
              ),
              
              SizedBox(height: 30.h),
              
              // Danger Zone
              _buildSectionHeader('Danger Zone', isDanger: true),
              SizedBox(height: 16.h),
              _buildSettingsOption(
                'Logout',
                Icons.logout,
                AppTheme.warningColor,
                () => _showLogoutDialog(),
              ),
              if (_authController.currentUser?.role.name == 'admin')
                _buildSettingsOption(
                  'Delete Account',
                  Icons.delete_forever,
                  AppTheme.errorColor,
                  () => _showDeleteAccountDialog(),
                ),
              
              SizedBox(height: 30.h),
              
              // App Version
              Center(
                child: Text(
                  'TheXL Gym App v1.0.0',
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              
              SizedBox(height: 30.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserProfileSection() {
    final user = _authController.currentUser;
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryColor,
            AppTheme.secondaryColor,
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60.w,
            height: 60.w,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(30.r),
            ),
            child: Icon(
              Icons.person,
              color: Colors.white,
              size: 30.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.name ?? 'Unknown User',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  user?.email ?? 'No email',
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                SizedBox(height: 4.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    user?.role.displayName ?? 'Unknown Role',
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showEditProfileDialog(),
            icon: Icon(
              Icons.edit,
              color: Colors.white,
              size: 20.sp,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: const Duration(milliseconds: 600)).slideY(begin: -0.3);
  }

  Widget _buildSectionHeader(String title, {bool isDanger = false}) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
        color: isDanger ? AppTheme.errorColor : AppTheme.textPrimary,
      ),
    ).animate().fadeIn(duration: const Duration(milliseconds: 800)).slideX(begin: -0.3);
  }

  Widget _buildSettingsOption(String title, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.r),
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 50.w,
                  height: 50.w,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                  child: Icon(icon, color: color, size: 24.sp),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey[400],
                  size: 16.sp,
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: const Duration(milliseconds: 1000)).slideX(begin: 0.3);
  }

  Widget _buildToggleOption(String title, IconData icon, Color color, bool value, Function(bool) onChanged) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50.w,
              height: 50.w,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(25.r),
              ),
              child: Icon(icon, color: color, size: 24.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: AppTheme.primaryColor,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: const Duration(milliseconds: 1000)).slideX(begin: 0.3);
  }

  Widget _buildDropdownOption(String title, IconData icon, Color color, String value, List<String> options, Function(String) onChanged) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50.w,
              height: 50.w,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(25.r),
              ),
              child: Icon(icon, color: color, size: 24.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            DropdownButton<String>(
              value: value,
              onChanged: (newValue) => onChanged(newValue!),
              items: options.map((option) => DropdownMenuItem(
                value: option,
                child: Text(option),
              )).toList(),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: const Duration(milliseconds: 1000)).slideX(begin: 0.3);
  }

  // Dialog methods
  void _showPersonalInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Personal Information'),
        content: Text('Personal information settings will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Change Password'),
        content: Text('Password change functionality will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showPrivacySettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Privacy Settings'),
        content: Text('Privacy settings will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showEmployeeManagementDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Employee Management'),
        content: Text('Employee management functionality will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showAccessoryManagementDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Accessory Item Management'),
        content: Text('Accessory item management functionality will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSystemConfigDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('System Configuration'),
        content: Text('System configuration settings will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showBackupDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Backup & Restore'),
        content: Text('Backup and restore functionality will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Profile'),
        content: Text('Profile editing functionality will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showHelpCenter() {
    Get.snackbar(
      'Help Center',
      'Help center will be implemented here',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppTheme.infoColor,
      colorText: Colors.white,
    );
  }

  void _showContactSupport() {
    Get.snackbar(
      'Contact Support',
      'Contact support functionality will be implemented here',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppTheme.primaryColor,
      colorText: Colors.white,
    );
  }

  void _showReportBug() {
    Get.snackbar(
      'Report Bug',
      'Bug reporting functionality will be implemented here',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppTheme.warningColor,
      colorText: Colors.white,
    );
  }

  void _showAboutApp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('About TheXL Gym App'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: 1.0.0'),
            SizedBox(height: 8),
            Text('Developed by: TheXL Gym Team'),
            SizedBox(height: 8),
            Text('A comprehensive fitness center management solution.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout'),
        content: Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              _authController.logout();
            },
            child: Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Account'),
        content: Text('Are you sure you want to delete your account? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                'Account Deletion',
                'Account deletion functionality will be implemented here',
                snackPosition: SnackPosition.TOP,
                backgroundColor: AppTheme.errorColor,
                colorText: Colors.white,
              );
            },
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }
}
