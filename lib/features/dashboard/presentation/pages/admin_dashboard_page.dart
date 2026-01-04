import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../admin/presentation/pages/members_page.dart' as admin_members;
import '../../../admin/presentation/pages/settings_page.dart' as admin_settings;
import '../../../admin/presentation/pages/reports_page.dart' as admin_reports;

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const AdminHomePage(),
    const admin_members.AdminMembersPage(),
    const admin_reports.AdminReportsPage(),
    const admin_settings.AdminSettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        titleSpacing: 0,
        leadingWidth: 80.w,
        leading: Padding(
          padding: EdgeInsets.only(left: 16.w),
          child: Image.asset(
            'assets/videos/TheXlGymlogo.png',
            width: 40.w,
            height: 40.w,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(Icons.fitness_center, color: NeonTheme.neonGreen, size: 32.sp);
            },
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TheXL Gym',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Obx(() {
              return Text(
                authController.currentUser?.name ?? 'Admin',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.white.withOpacity(0.7),
                ),
              );
            }),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Get.dialog(
                AlertDialog(
                  backgroundColor: NeonTheme.bgCard,
                  title: Text('Logout', style: TextStyle(color: Colors.white)),
                  content: Text('Are you sure you want to logout?', style: TextStyle(color: NeonTheme.textSecondary)),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text('Cancel', style: TextStyle(color: NeonTheme.textSecondary)),
                    ),
                    TextButton(
                      onPressed: () {
                        Get.back();
                        authController.logout();
                      },
                      child: Text('Logout', style: TextStyle(color: NeonTheme.neonRed)),
                    ),
                  ],
                ),
              );
            },
            icon: Icon(Icons.logout_rounded, color: NeonTheme.neonRed, size: 24.sp),
            tooltip: 'Logout',
          ),
          SizedBox(width: NeonTheme.spacingSM),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          border: Border(top: BorderSide(color: NeonTheme.bgCardLight, width: 1)),
        ),
        child: SafeArea(
          child: Container(
            height: 60.h,
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.dashboard_rounded, Icons.dashboard_outlined, 'Dashboard'),
                _buildNavItem(1, Icons.people_rounded, Icons.people_outline_rounded, 'Members'),
                _buildNavItem(2, Icons.analytics_rounded, Icons.analytics_outlined, 'Reports'),
                _buildNavItem(3, Icons.settings_rounded, Icons.settings_outlined, 'Settings'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final isActive = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: isActive ? NeonTheme.neonGreen.withOpacity(0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isActive ? activeIcon : inactiveIcon,
                size: 22.sp,
                color: isActive ? NeonTheme.neonGreen : NeonTheme.textSecondary,
              ),
              SizedBox(height: NeonTheme.spacingXS),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                  color: isActive ? NeonTheme.neonGreen : NeonTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  
  // Stats
  bool _loading = true;
  int _totalMembers = 0;
  int _activeMembers = 0;
  int _todayAttendance = 0;
  double _monthlyRevenue = 0.0;
  int _newEnquiries = 0;
  int _pendingFollowups = 0;
  int _totalStaff = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
    _fetchStats();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _fetchStats() async {
    if (!mounted) return;
    setState(() => _loading = true);
    
    // Reset stats to prevent showing stale data
    setState(() {
      _totalMembers = 0;
      _activeMembers = 0;
      _todayAttendance = 0;
      _monthlyRevenue = 0.0;
      _newEnquiries = 0;
      _pendingFollowups = 0;
      _totalStaff = 0;
    });
    
    try {
      // Fetch dashboard stats
      try {
        final dashboardStats = await api.dashboardApi.getStats();
        if (dashboardStats is Map) {
          setState(() {
            _todayAttendance = dashboardStats['today_member_checkins'] ?? dashboardStats['today_checkins'] ?? 0;
            _activeMembers = dashboardStats['active_members_7days'] ?? dashboardStats['active_members'] ?? 0;
            _pendingFollowups = dashboardStats['pending_followups'] ?? 0;
          });
        }
      } catch (e) {
        print('⚠️ Dashboard stats API error: $e');
        // Continue with other API calls
      }

      // Fetch members count - use parallel requests
      final results = await Future.wait([
        // Members
        api.membersApi.getAll(params: {'limit': '10000', 'page': '1'}).catchError((e) {
          print('⚠️ Members API error: $e');
          return <Map<String, dynamic>>[];
        }),
        // Staff
        api.staffApi.getAll().catchError((e) {
          print('⚠️ Staff API error: $e');
          return <Map<String, dynamic>>[];
        }),
        // Payments
        api.paymentsApi.getAll().catchError((e) {
          print('⚠️ Payments API error: $e');
          return <Map<String, dynamic>>[];
        }),
        // Enquiries
        api.enquiriesApi.getAll().catchError((e) {
          print('⚠️ Enquiries API error: $e');
          return <Map<String, dynamic>>[];
        }),
      ]);

      // Parse members
      try {
        final membersResponse = results[0];
        List<Map<String, dynamic>> membersList = [];
        if (membersResponse is List) {
          membersList = List<Map<String, dynamic>>.from(membersResponse);
        } else if (membersResponse is Map) {
          final data = membersResponse['data'];
          if (data is List) {
            membersList = List<Map<String, dynamic>>.from(data);
          } else if (data is Map && data['data'] is List) {
            membersList = List<Map<String, dynamic>>.from(data['data']);
          }
        }
        
        // Calculate active members (status = 'active' or membership_status = 'active')
        final activeCount = membersList.where((m) {
          final status = (m['status'] ?? '').toString().toLowerCase();
          final membershipStatus = (m['membership_status'] ?? '').toString().toLowerCase();
          return status == 'active' || membershipStatus == 'active';
        }).length;
        
        setState(() {
          _totalMembers = membersList.length;
          _activeMembers = activeCount;
        });
      } catch (e) {
        print('❌ Error parsing members: $e');
      }

      // Parse staff
      try {
        final staffResponse = results[1];
        List<Map<String, dynamic>> staffList = [];
        if (staffResponse is List) {
          staffList = List<Map<String, dynamic>>.from(staffResponse);
        } else if (staffResponse is Map) {
          final data = staffResponse['data'];
          if (data is List) {
            staffList = List<Map<String, dynamic>>.from(data);
          } else if (data is Map && data['data'] is List) {
            staffList = List<Map<String, dynamic>>.from(data['data']);
          }
        }
        setState(() {
          _totalStaff = staffList.length;
        });
      } catch (e) {
        print('❌ Error parsing staff: $e');
      }

      // Parse payments and calculate monthly revenue
      try {
        final paymentsResponse = results[2];
        List<Map<String, dynamic>> paymentsList = [];
        if (paymentsResponse is List) {
          paymentsList = List<Map<String, dynamic>>.from(paymentsResponse);
        } else if (paymentsResponse is Map) {
          final data = paymentsResponse['data'];
          if (data is List) {
            paymentsList = List<Map<String, dynamic>>.from(data);
          } else if (data is Map && data['data'] is List) {
            paymentsList = List<Map<String, dynamic>>.from(data['data']);
          }
        }
        
        // Filter for current month and calculate revenue
        final today = DateTime.now();
        final firstDayOfMonth = DateTime(today.year, today.month, 1);
        double revenue = 0.0;
        for (var payment in paymentsList) {
          final paymentDate = payment['created_at'] ?? payment['date'] ?? payment['payment_date'];
          if (paymentDate != null) {
            try {
              final date = DateTime.parse(paymentDate.toString());
              if (date.isAfter(firstDayOfMonth.subtract(const Duration(days: 1)))) {
                final amount = payment['amount'] ?? payment['total_amount'] ?? 0.0;
                revenue += amount is int ? amount.toDouble() : (amount is double ? amount : 0.0);
              }
            } catch (e) {
              // Skip invalid dates
            }
          }
        }
        setState(() {
          _monthlyRevenue = revenue;
        });
      } catch (e) {
        print('❌ Error parsing payments: $e');
      }

      // Parse enquiries
      try {
        final enquiriesResponse = results[3];
        List<Map<String, dynamic>> enquiriesList = [];
        if (enquiriesResponse is List) {
          enquiriesList = List<Map<String, dynamic>>.from(enquiriesResponse);
        } else if (enquiriesResponse is Map) {
          final data = enquiriesResponse['data'];
          if (data is List) {
            enquiriesList = List<Map<String, dynamic>>.from(data);
          } else if (data is Map && data['data'] is List) {
            enquiriesList = List<Map<String, dynamic>>.from(data['data']);
          }
        }
        
        // Count new enquiries (status = 'new')
        final newCount = enquiriesList.where((e) {
          final status = (e['status'] ?? '').toString().toLowerCase();
          return status == 'new';
        }).length;
        
        setState(() {
          _newEnquiries = newCount;
        });
      } catch (e) {
        print('❌ Error parsing enquiries: $e');
      }
      
      print('✅ Admin dashboard stats loaded successfully');
    } catch (e, stackTrace) {
      print('❌ Error fetching admin stats: $e');
      print('Stack trace: $stackTrace');
      if (mounted) {
        Get.snackbar(
          'Error',
          'Failed to load dashboard data. Please check your connection and try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.error.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: RefreshIndicator(
        onRefresh: _fetchStats,
        color: NeonTheme.neonGreen,
        backgroundColor: NeonTheme.bgCard,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                margin: EdgeInsets.all(20.w),
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      NeonTheme.neonBlue.withOpacity(0.2),
                      NeonTheme.neonGreen.withOpacity(0.15),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.3), width: 1),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56.w,
                      height: 56.w,
                      decoration: BoxDecoration(
                        color: NeonTheme.neonBlue.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Icon(Icons.admin_panel_settings_rounded, size: 28.sp, color: NeonTheme.neonBlue),
                    ),
                    SizedBox(width: NeonTheme.spacingMD),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ADMIN DASHBOARD',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 18.sp,
                              letterSpacing: 1.5,
                            ),
                          ),
                          SizedBox(height: NeonTheme.spacingXS),
                          Text(
                            'Manage Everything',
                            style: TextStyle(
                              color: NeonTheme.textSecondary,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.toNamed(AppRoutes.adminReports),
                      icon: Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonGreen.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(Icons.analytics_rounded, color: NeonTheme.neonGreen, size: 22.sp),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OVERVIEW',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16.sp,
                        color: Colors.white,
                        letterSpacing: 2.0,
                      ),
                    ),
                    SizedBox(height: NeonTheme.spacingLG),
                    _loading
                        ? Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.h),
                            child: Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                                strokeWidth: 3,
                              ),
                            ),
                          )
                        : GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            crossAxisSpacing: 12.w,
                            mainAxisSpacing: 12.h,
                            childAspectRatio: 1.4,
                            children: [
                              _buildStatCard('Total Members', '$_totalMembers', Icons.people_rounded, NeonTheme.neonBlue),
                              _buildStatCard('Active Members', '$_activeMembers', Icons.check_circle_rounded, NeonTheme.neonGreen),
                              _buildStatCard('Today Attendance', '$_todayAttendance', Icons.calendar_today_rounded, NeonTheme.neonYellow),
                              _buildStatCard('Staff', '$_totalStaff', Icons.badge_rounded, NeonTheme.neonOrange),
                              _buildStatCard(
                                'Monthly Revenue',
                                _monthlyRevenue >= 100000
                                    ? '₹${(_monthlyRevenue / 100000).toStringAsFixed(1)}L'
                                    : _monthlyRevenue >= 1000
                                        ? '₹${(_monthlyRevenue / 1000).toStringAsFixed(1)}K'
                                        : '₹${_monthlyRevenue.toStringAsFixed(0)}',
                                Icons.currency_rupee_rounded,
                                NeonTheme.neonGreen,
                              ),
                              _buildStatCard('New Enquiries', '$_newEnquiries', Icons.phone_rounded, NeonTheme.neonRed),
                              _buildStatCard('Pending Followups', '$_pendingFollowups', Icons.notifications_active_rounded, NeonTheme.neonYellow),
                              GestureDetector(
                                onTap: _fetchStats,
                                child: _buildStatCard('Refresh', '↻', Icons.refresh_rounded, NeonTheme.neonBlue),
                              ),
                            ],
                          ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: NeonTheme.spacing2XL)),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'QUICK ACTIONS',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16.sp,
                        color: Colors.white,
                        letterSpacing: 2.0,
                      ),
                    ),
                    SizedBox(height: NeonTheme.spacingLG),
                    // Primary Actions - New Member & New Enquiry
                    Row(
                      children: [
                        Expanded(child: _buildPrimaryActionCard('New Member', Icons.person_add_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.frontDeskRegistrations))),
                        SizedBox(width: NeonTheme.spacingMD),
                        Expanded(child: _buildPrimaryActionCard('New Enquiry', Icons.assignment_rounded, NeonTheme.neonRed, () => Get.toNamed(AppRoutes.frontDeskEnquiries))),
                      ],
                    ),
                    SizedBox(height: NeonTheme.spacingLG),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12.w,
                      mainAxisSpacing: 12.h,
                      childAspectRatio: 2.8,
                      children: [
                        _buildActionCard('Locations', Icons.location_on_rounded, NeonTheme.neonPurple, () => Get.toNamed(AppRoutes.adminLocations)),
                        _buildActionCard('Plans', Icons.card_membership_rounded, NeonTheme.neonGreen, () => Get.toNamed(AppRoutes.adminMembershipPlans)),
                        _buildActionCard('Equipment', Icons.fitness_center_rounded, NeonTheme.neonYellow, () => Get.toNamed(AppRoutes.adminEquipment)),
                        _buildActionCard('Staff', Icons.badge_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.adminStaff)),
                        _buildActionCard('Payments', Icons.payment_rounded, NeonTheme.neonGreen, () => Get.toNamed(AppRoutes.adminPayments)),
                        _buildActionCard('Users', Icons.people_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.adminUsers)),
                        _buildActionCard('Enquiries', Icons.assignment_rounded, NeonTheme.neonRed, () => Get.toNamed(AppRoutes.adminEnquiries)),
                        _buildActionCard('Audit Trail', Icons.history_rounded, NeonTheme.neonOrange, () => Get.toNamed(AppRoutes.adminAuditTrail)),
                        _buildActionCard('InBody', Icons.monitor_weight_rounded, NeonTheme.neonPink, () => Get.toNamed(AppRoutes.adminInBody)),
                        _buildActionCard('eSSL', Icons.fingerprint_rounded, NeonTheme.neonOrange, () => Get.toNamed(AppRoutes.adminEssl)),
                        _buildActionCard('Announcements', Icons.notifications_rounded, NeonTheme.neonPurple, () => Get.toNamed(AppRoutes.adminAnnouncements)),
                        _buildActionCard('Analytics', Icons.analytics_rounded, NeonTheme.neonGreen, () => Get.toNamed(AppRoutes.adminAnalytics)),
                        _buildActionCard('Classes', Icons.class_rounded, NeonTheme.neonYellow, () => Get.toNamed(AppRoutes.adminClasses)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: NeonTheme.spacing2XL)),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RECENT ACTIVITY',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16.sp,
                        color: Colors.white,
                        letterSpacing: 2.0,
                      ),
                    ),
                    SizedBox(height: NeonTheme.spacingLG),
                    _loading
                        ? Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.h),
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                                strokeWidth: 3,
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              if (_newEnquiries > 0)
                                _buildActivityCard(
                                  'New Enquiries',
                                  '$_newEnquiries new enquiry${_newEnquiries > 1 ? 'ies' : ''} need attention',
                                  Icons.phone_rounded,
                                  NeonTheme.neonRed,
                                ),
                              if (_pendingFollowups > 0) ...[
                                SizedBox(height: NeonTheme.spacingMD),
                                _buildActivityCard(
                                  'Pending Followups',
                                  '$_pendingFollowups followup${_pendingFollowups > 1 ? 's' : ''} pending',
                                  Icons.notifications_active_rounded,
                                  NeonTheme.neonYellow,
                                ),
                              ],
                              if (_todayAttendance > 0) ...[
                                SizedBox(height: NeonTheme.spacingMD),
                                _buildActivityCard(
                                  'Today\'s Attendance',
                                  '$_todayAttendance member${_todayAttendance > 1 ? 's' : ''} checked in today',
                                  Icons.check_circle_rounded,
                                  NeonTheme.neonGreen,
                                ),
                              ],
                              if (_newEnquiries == 0 && _pendingFollowups == 0 && _todayAttendance == 0)
                                _buildActivityCard(
                                  'All Clear',
                                  'No pending actions',
                                  Icons.check_circle_rounded,
                                  NeonTheme.neonGreen,
                                ),
                            ],
                          ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: NeonTheme.spacing2XL)),
            // Add bottom padding to account for bottom navigation bar
            SliverToBoxAdapter(child: SizedBox(height: 80.h)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return PremiumStatCard(
      title: title,
      value: value,
      icon: icon,
      accentColor: color,
    );
  }

  Widget _buildStatCardOld(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(icon, color: color, size: 20.sp),
              ),
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontSize: 9.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white.withOpacity(0.5),
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          SizedBox(height: NeonTheme.spacingMD),
          Text(
            value,
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, color.withOpacity(0.8)],
          ),
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.4), blurRadius: 12.r, offset: Offset(0, 4.h)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, color: Colors.white, size: 22.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14.sp,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: color.withOpacity(0.2), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, color: color, size: 18.sp),
            ),
            SizedBox(width: NeonTheme.spacingSM),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.sp,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(String title, String subtitle, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(width: NeonTheme.spacingMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.sp,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: NeonTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
