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
  
  // Recent Data
  List<Map<String, dynamic>> _recentMembers = [];
  List<Map<String, dynamic>> _recentPayments = [];
  List<Map<String, dynamic>> _recentEnquiries = [];
  List<Map<String, dynamic>> _recentActivity = [];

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
      _recentMembers = [];
      _recentPayments = [];
      _recentEnquiries = [];
      _recentActivity = [];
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
        
        // Get recent enquiries (sorted by date, latest first)
        final recentEnquiries = [...enquiriesList]
          ..sort((a, b) {
            final dateA = DateTime.tryParse(a['created_at']?.toString() ?? a['createdAt']?.toString() ?? '') ?? DateTime(2000);
            final dateB = DateTime.tryParse(b['created_at']?.toString() ?? b['createdAt']?.toString() ?? '') ?? DateTime(2000);
            return dateB.compareTo(dateA);
          });
        
        setState(() {
          _newEnquiries = newCount;
          _recentEnquiries = recentEnquiries.take(5).toList();
        });
      } catch (e) {
        print('❌ Error parsing enquiries: $e');
      }
      
      // Get recent members (sorted by date, latest first)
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
        
        final recentMembers = [...membersList]
          ..sort((a, b) {
            final dateA = DateTime.tryParse(a['created_at']?.toString() ?? a['createdAt']?.toString() ?? '') ?? DateTime(2000);
            final dateB = DateTime.tryParse(b['created_at']?.toString() ?? b['createdAt']?.toString() ?? '') ?? DateTime(2000);
            return dateB.compareTo(dateA);
          });
        
        setState(() {
          _recentMembers = recentMembers.take(5).toList();
        });
      } catch (e) {
        print('❌ Error parsing recent members: $e');
      }
      
      // Get recent payments (sorted by date, latest first)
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
        
        final recentPayments = [...paymentsList]
          ..sort((a, b) {
            final dateA = DateTime.tryParse(a['payment_date']?.toString() ?? a['created_at']?.toString() ?? a['createdAt']?.toString() ?? '') ?? DateTime(2000);
            final dateB = DateTime.tryParse(b['payment_date']?.toString() ?? b['created_at']?.toString() ?? b['createdAt']?.toString() ?? '') ?? DateTime(2000);
            return dateB.compareTo(dateA);
          });
        
        setState(() {
          _recentPayments = recentPayments.take(5).toList();
        });
      } catch (e) {
        print('❌ Error parsing recent payments: $e');
      }
      
      // Build recent activity feed
      try {
        final List<Map<String, dynamic>> activities = [];
        
        // Add recent members
        for (var member in _recentMembers.take(3)) {
          final memberName = '${member['first_name'] ?? ''} ${member['last_name'] ?? ''}'.trim();
          if (memberName.isNotEmpty) {
            final date = member['created_at'] ?? member['createdAt'];
            activities.add({
              'text': 'New member registered: $memberName',
              'time': _formatTimeAgo(date?.toString()),
              'type': 'member',
              'icon': Icons.person_add_rounded,
              'color': NeonTheme.neonGreen,
            });
          }
        }
        
        // Add recent payments
        for (var payment in _recentPayments.take(3)) {
          final amount = payment['amount'] ?? payment['total_amount'] ?? 0;
          final date = payment['payment_date'] ?? payment['created_at'] ?? payment['createdAt'];
          activities.add({
            'text': 'Payment received: ₹${amount.toString()}',
            'time': _formatTimeAgo(date?.toString()),
            'type': 'payment',
            'icon': Icons.payment_rounded,
            'color': NeonTheme.neonBlue,
          });
        }
        
        // Add recent enquiries
        for (var enquiry in _recentEnquiries.take(3)) {
          final name = enquiry['name'] ?? '${enquiry['first_name'] ?? ''} ${enquiry['last_name'] ?? ''}'.trim();
          final date = enquiry['created_at'] ?? enquiry['createdAt'];
          activities.add({
            'text': 'New enquiry: $name',
            'time': _formatTimeAgo(date?.toString()),
            'type': 'enquiry',
            'icon': Icons.phone_rounded,
            'color': NeonTheme.neonRed,
          });
        }
        
        // Sort by time (most recent first)
        activities.sort((a, b) {
          // Simple sort - most recent activities first
          return 0; // Already sorted by source
        });
        
        setState(() {
          _recentActivity = activities.take(10).toList();
        });
      } catch (e) {
        print('❌ Error building activity feed: $e');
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
                        _buildActionCard('Freeze', Icons.pause_circle_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.adminMembershipFreeze)),
                        _buildActionCard('Nutrition', Icons.restaurant_menu_rounded, NeonTheme.neonPink, () => Get.toNamed(AppRoutes.adminNutritionPlans)),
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
            // Recent Members & Payments Section
            if (_recentMembers.isNotEmpty || _recentPayments.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    children: [
                      if (_recentMembers.isNotEmpty)
                        Expanded(
                          child: _buildRecentSection(
                            'Recent Members',
                            Icons.people_rounded,
                            NeonTheme.neonGreen,
                            _recentMembers,
                            (member) => '${member['first_name'] ?? ''} ${member['last_name'] ?? ''}'.trim(),
                            (member) => member['phone']?.toString() ?? member['phone_number']?.toString() ?? 'N/A',
                            () => Get.toNamed(AppRoutes.adminMembers),
                          ),
                        ),
                      if (_recentMembers.isNotEmpty && _recentPayments.isNotEmpty)
                        SizedBox(width: 12.w),
                      if (_recentPayments.isNotEmpty)
                        Expanded(
                          child: _buildRecentSection(
                            'Recent Payments',
                            Icons.payment_rounded,
                            NeonTheme.neonBlue,
                            _recentPayments,
                            (payment) => '₹${(payment['amount'] ?? payment['total_amount'] ?? 0).toString()}',
                            (payment) => payment['member_name']?.toString() ?? 'N/A',
                            () => Get.toNamed(AppRoutes.adminPayments),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            if (_recentMembers.isNotEmpty || _recentPayments.isNotEmpty)
              SliverToBoxAdapter(child: SizedBox(height: NeonTheme.spacing2XL)),
            // Enhanced Recent Activity
            if (_recentActivity.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          TextButton(
                            onPressed: () {
                              // Could navigate to full activity log if exists
                            },
                            child: Text(
                              'View All',
                              style: TextStyle(
                                color: NeonTheme.neonBlue,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: NeonTheme.spacingMD),
                      ..._recentActivity.map((activity) => Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: _buildActivityItem(
                          activity['text'] ?? '',
                          activity['time'] ?? '',
                          activity['icon'] ?? Icons.info_rounded,
                          activity['color'] ?? NeonTheme.neonBlue,
                        ),
                      )),
                    ],
                  ),
                ),
              ),
            if (_recentActivity.isNotEmpty)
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

  String _formatTimeAgo(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'Unknown time';
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date);
      
      if (diff.inSeconds < 60) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  Widget _buildRecentSection(
    String title,
    IconData icon,
    Color color,
    List<Map<String, dynamic>> items,
    String Function(Map<String, dynamic>) getTitle,
    String Function(Map<String, dynamic>) getSubtitle,
    VoidCallback onViewAll,
  ) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 20.sp),
                  SizedBox(width: 8.w),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: onViewAll,
                child: Text(
                  'View All',
                  style: TextStyle(
                    color: color,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          if (items.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Center(
                child: Text(
                  'No items',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            )
          else
            ...items.map((item) => Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: GestureDetector(
                onTap: () {
                  // Navigate to detail page if needed
                },
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: color.withOpacity(0.2), width: 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(icon, color: color, size: 20.sp),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              getTitle(item),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              getSubtitle(item),
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12.sp,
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
            )),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String text, String time, IconData icon, Color color) {
    return PremiumCard(
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, color: color, size: 18.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  time,
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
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
