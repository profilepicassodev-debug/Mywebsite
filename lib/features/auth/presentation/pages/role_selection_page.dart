import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/constants/app_constants.dart';
import 'login_page.dart';

class RoleSelectionPage extends StatefulWidget {
  const RoleSelectionPage({super.key});

  @override
  State<RoleSelectionPage> createState() => _RoleSelectionPageState();
}

class _RoleSelectionPageState extends State<RoleSelectionPage> {
  String? _selectedRole;

  final List<Map<String, dynamic>> _roles = [
    {
      'id': 'member',
      'title': 'Member',
      'description': 'Access your workouts, diet plans, and progress tracking',
      'icon': FontAwesomeIcons.user,
      'color': const Color(0xFF6C5CE7),
    },
    {
      'id': 'trainer',
      'title': 'Trainer',
      'description': 'Manage your clients and create workout plans',
      'icon': FontAwesomeIcons.dumbbell,
      'color': const Color(0xFF00D4AA),
    },
    {
      'id': 'nutritionist',
      'title': 'Nutritionist',
      'description': 'Create and manage diet plans for members',
      'icon': FontAwesomeIcons.appleWhole,
      'color': const Color(0xFFFF6B6B),
    },
    {
      'id': 'front_desk',
      'title': 'Front Desk',
      'description': 'Handle memberships, bookings, and payments',
      'icon': FontAwesomeIcons.desktop,
      'color': const Color(0xFF3498DB),
    },
    {
      'id': 'admin',
      'title': 'Admin',
      'description': 'Full access to all system features and reports',
      'icon': FontAwesomeIcons.userShield,
      'color': const Color(0xFF9B59B6),
    },
    {
      'id': 'cafe',
      'title': 'Café Staff',
      'description': 'Manage meal orders and nutrition tracking',
      'icon': FontAwesomeIcons.coffee,
      'color': const Color(0xFFE67E22),
    },
  ];

  void _handleRoleSelection(String role) {
    setState(() {
      _selectedRole = role;
    });
  }

  void _proceedWithRole() {
    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a role'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Navigate to login with selected role
    Get.to(() => LoginPage());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6C5CE7),
              Color(0xFF00D4AA),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 40.h),
                
                // Back Button
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                
                // Header
                Column(
                  children: [
                    Container(
                      width: 80.w,
                      height: 80.w,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.fitness_center,
                        size: 40.sp,
                        color: const Color(0xFF6C5CE7),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      'Select Your Role',
                      style: GoogleFonts.poppins(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Choose how you want to use TheXL Gym',
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        color: Colors.white.withOpacity(0.8),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.3, end: 0),
                
                SizedBox(height: 40.h),
                
                // Role Selection Cards
                ...List.generate(_roles.length, (index) {
                  final role = _roles[index];
                  final isSelected = _selectedRole == role['id'];
                  
                  return Container(
                    margin: EdgeInsets.only(bottom: 16.h),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _handleRoleSelection(role['id']),
                        borderRadius: BorderRadius.circular(16.r),
                        child: Container(
                          padding: EdgeInsets.all(20.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: isSelected 
                                  ? role['color'] 
                                  : Colors.grey[300]!,
                              width: isSelected ? 2 : 1,
                            ),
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
                              // Icon
                              Container(
                                width: 50.w,
                                height: 50.w,
                                decoration: BoxDecoration(
                                  color: role['color'].withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Icon(
                                  role['icon'],
                                  color: role['color'],
                                  size: 24.sp,
                                ),
                              ),
                              
                              SizedBox(width: 16.w),
                              
                              // Content
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      role['title'],
                                      style: GoogleFonts.poppins(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[800],
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      role['description'],
                                      style: GoogleFonts.poppins(
                                        fontSize: 14.sp,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              
                              // Selection Indicator
                              Container(
                                width: 24.w,
                                height: 24.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected 
                                        ? role['color'] 
                                        : Colors.grey[400]!,
                                    width: 2,
                                  ),
                                  color: isSelected 
                                      ? role['color'] 
                                      : Colors.transparent,
                                ),
                                child: isSelected
                                    ? Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 16.sp,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ).animate().fadeIn(
                    duration: 600.ms,
                    delay: (index * 100).ms,
                  ).slideX(begin: 0.3, end: 0);
                }),
                
                SizedBox(height: 32.h),
                
                // Proceed Button
                ElevatedButton(
                  onPressed: _proceedWithRole,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF6C5CE7),
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Continue',
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ).animate().fadeIn(duration: 800.ms, delay: 600.ms).slideY(begin: 0.3, end: 0),
                
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
