import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/providers/auth_controller.dart';
import 'superadmin_dashboard_page.dart';
import '../../../admin/presentation/pages/members_page.dart' as admin_members;
import '../../../admin/presentation/pages/classes_page.dart' as admin_classes;
import '../../../admin/presentation/pages/payments_page.dart' as admin_payments;
import '../../../admin/presentation/pages/users_page.dart' as admin_users;
import '../../../admin/presentation/pages/reports_page.dart' as admin_reports;
import '../../../admin/presentation/pages/settings_page.dart' as admin_settings;

/// Main superadmin page with bottom navigation matching web sidebar
class SuperAdminMainPage extends StatefulWidget {
  const SuperAdminMainPage({super.key});

  @override
  State<SuperAdminMainPage> createState() => _SuperAdminMainPageState();
}

class _SuperAdminMainPageState extends State<SuperAdminMainPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const SuperAdminDashboardPage(),
    const admin_members.AdminMembersPage(),
    const admin_classes.AdminClassesPage(),
    const admin_payments.AdminPaymentsPage(),
    const admin_users.UsersPage(), // Staff/Users management
    const admin_reports.AdminReportsPage(),
    const admin_settings.AdminSettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Row(
          children: [
            Image.asset(
              'assets/videos/TheXlGymlogo.png',
              width: 40.w,
              height: 40.w,
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.fitness_center, color: NeonTheme.neonBlue, size: 32.sp);
              },
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'TheXL Gym',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    authController.currentUser?.name ?? 'Super Admin',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.white.withOpacity(0.6),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Get.dialog(
                AlertDialog(
                  backgroundColor: const Color(0xFF1A1A1A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  title: Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  content: Text(
                    'Are you sure you want to logout?',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 16.sp,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 16.sp,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Get.back();
                        authController.logout();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.error,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'Logout',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
            icon: Icon(
              Icons.logout_rounded,
              color: NeonTheme.error,
              size: 24.sp,
            ),
            tooltip: 'Logout',
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF0A0A0A),
              const Color(0xFF000000),
            ],
          ),
          border: Border(
            top: BorderSide(
              color: NeonTheme.neonBlue.withOpacity(0.2),
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.dashboard_rounded, 'Dashboard'),
                _buildNavItem(1, Icons.people_rounded, 'Members'),
                _buildNavItem(2, Icons.calendar_today_rounded, 'Classes'),
                _buildNavItem(3, Icons.payment_rounded, 'Payments'),
                _buildNavItem(4, Icons.badge_rounded, 'Staff'),
                _buildNavItem(5, Icons.analytics_rounded, 'Reports'),
                _buildNavItem(6, Icons.settings_rounded, 'Settings'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isActive = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        borderRadius: BorderRadius.circular(12.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
          decoration: BoxDecoration(
            gradient: isActive
                ? LinearGradient(
                    colors: [NeonTheme.neonBlue, NeonTheme.neonPurple],
                  )
                : null,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: NeonTheme.neonBlue.withOpacity(0.4),
                      blurRadius: 8,
                      offset: Offset(0, 4.h),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20.sp,
                color: isActive ? Colors.white : Colors.white.withOpacity(0.5),
              ),
              SizedBox(height: 4.h),
              Text(
                label,
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.white.withOpacity(0.5),
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 9.sp,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

