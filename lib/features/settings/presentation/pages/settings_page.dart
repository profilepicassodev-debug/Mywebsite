import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../core/theme/app_theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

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
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account Settings
              Text(
                'Account Settings',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 16.h),
              
              _buildSettingsOption(
                'Personal Information',
                FontAwesomeIcons.user,
                AppTheme.primaryColor,
                () {},
              ),
              _buildSettingsOption(
                'Change Password',
                FontAwesomeIcons.lock,
                AppTheme.secondaryColor,
                () {},
              ),
              _buildSettingsOption(
                'Privacy Settings',
                FontAwesomeIcons.shield,
                AppTheme.accentColor,
                () {},
              ),
              
              SizedBox(height: 30.h),
              
              // App Settings
              Text(
                'App Settings',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 16.h),
              
              _buildSettingsOption(
                'Notifications',
                FontAwesomeIcons.bell,
                AppTheme.warningColor,
                () {},
              ),
              _buildSettingsOption(
                'Theme',
                FontAwesomeIcons.palette,
                AppTheme.infoColor,
                () {},
              ),
              _buildSettingsOption(
                'Language',
                FontAwesomeIcons.language,
                AppTheme.successColor,
                () {},
              ),
              
              SizedBox(height: 30.h),
              
              // Support
              Text(
                'Support',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 16.h),
              
              _buildSettingsOption(
                'Help Center',
                FontAwesomeIcons.questionCircle,
                AppTheme.infoColor,
                () {},
              ),
              _buildSettingsOption(
                'Contact Support',
                FontAwesomeIcons.headset,
                AppTheme.primaryColor,
                () {},
              ),
              _buildSettingsOption(
                'About App',
                FontAwesomeIcons.infoCircle,
                AppTheme.textSecondary,
                () {},
              ),
              
              SizedBox(height: 30.h),
              
              // Danger Zone
              Text(
                'Danger Zone',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.errorColor,
                ),
              ),
              SizedBox(height: 16.h),
              
              _buildSettingsOption(
                'Delete Account',
                FontAwesomeIcons.trash,
                AppTheme.errorColor,
                () {},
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
                  color: Colors.black.withOpacity(0.05),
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
                    color: color.withOpacity(0.1),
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
    );
  }
}
