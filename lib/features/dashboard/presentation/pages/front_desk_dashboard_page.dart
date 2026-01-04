import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/utils/realtime_refresh_mixin.dart';

class FrontDeskDashboardPage extends StatefulWidget {
  const FrontDeskDashboardPage({super.key});

  @override
  State<FrontDeskDashboardPage> createState() => _FrontDeskDashboardPageState();
}

class _FrontDeskDashboardPageState extends State<FrontDeskDashboardPage> 
    with SingleTickerProviderStateMixin, RealtimeRefreshMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  
  // Stats
  bool _loading = true;
  int _todayCheckins = 0;
  int _todayRegistrations = 0;
  double _todayCollected = 0.0;
  int _todayBookings = 0;
  int _todayEnquiries = 0;
  int _pendingFollowups = 0;
  int _currentlyInGym = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
    // Start real-time auto-refresh (fetches immediately, then every 10 seconds)
    startAutoRefresh();
  }
  
  // Override fetchData from RealtimeRefreshMixin
  @override
  Future<void> fetchData() async {
    return _fetchStats();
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
      _todayCheckins = 0;
      _todayRegistrations = 0;
      _todayCollected = 0.0;
      _todayBookings = 0;
      _todayEnquiries = 0;
      _pendingFollowups = 0;
      _currentlyInGym = 0;
    });
    
    try {
      // Try frontdesk overview endpoint first
      try {
        final overviewResponse = await api.dashboardApi.getFrontdeskOverview();
        final overviewData = overviewResponse['data'] ?? overviewResponse;
        
        if (overviewData is Map) {
          _processOverviewData(Map<String, dynamic>.from(overviewData));
          print('✅ Front desk dashboard stats loaded successfully');
          if (mounted) {
            setState(() => _loading = false);
          }
          return;
        }
      } catch (e) {
        print('⚠️ Front desk overview endpoint not available, using fallback: $e');
      }
      
      // Fallback to legacy method
      await _fetchWithFallback();
      print('✅ Front desk dashboard stats loaded successfully (fallback method)');
    } catch (e, stackTrace) {
      print('❌ Error fetching front desk stats: $e');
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

  void _processOverviewData(Map<String, dynamic> data) {
    setState(() {
      _todayCheckins = data['todayCheckins'] ?? 0;
      _currentlyInGym = data['currentlyInGym'] ?? 0;
      _todayRegistrations = data['todayRegistrations'] ?? 0;
      _todayCollected = (data['todayCollected'] ?? 0).toDouble();
      _todayBookings = data['todayBookings'] ?? 0;
      _todayEnquiries = data['todayEnquiries'] ?? 0;
      _pendingFollowups = data['pendingFollowups'] ?? 0;
    });
  }

  Future<void> _fetchWithFallback() async {
    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    
    // Fetch all data in parallel for better performance
    final results = await Future.wait([
      // Dashboard stats
      api.dashboardApi.getStats().catchError((e) {
        print('⚠️ Dashboard stats API error: $e');
        return <String, dynamic>{};
      }),
      // Attendance
      api.attendanceApi.getAll(params: {'date': todayStr}).catchError((e) {
        print('⚠️ Attendance API error: $e');
        return <dynamic>[];
      }),
      // Enquiries
      api.frontDeskApi.getEnquiries().catchError((e) {
        print('⚠️ Enquiries API error: $e');
        return <dynamic>[];
      }),
      // Payments
      api.paymentsApi.getAll().catchError((e) {
        print('⚠️ Payments API error: $e');
        return <dynamic>[];
      }),
      // Bookings
      api.bookingsApi.getAll().catchError((e) {
        print('⚠️ Bookings API error: $e');
        return <dynamic>[];
      }),
      // Members
      api.membersApi.getAll(params: {'limit': '10000', 'page': '1'}).catchError((e) {
        print('⚠️ Members API error: $e');
        return <dynamic>[];
      }),
    ]);

    // Parse dashboard stats
    try {
      final dashboardStats = results[0];
      if (dashboardStats is Map) {
        setState(() {
          _todayCheckins = dashboardStats['today_member_checkins'] ?? dashboardStats['today_checkins'] ?? 0;
          _pendingFollowups = dashboardStats['pending_followups'] ?? 0;
        });
      }
    } catch (e) {
      print('❌ Error parsing dashboard stats: $e');
    }

    // Parse attendance - calculate check-ins and currently in gym
    try {
      final attendanceResponse = results[1];
      List<dynamic> attendanceList = [];
      if (attendanceResponse is List) {
        attendanceList = attendanceResponse;
      } else if (attendanceResponse is Map) {
        final data = attendanceResponse['data'];
        if (data is List) {
          attendanceList = data;
        } else if (data is Map && data['data'] is List) {
          attendanceList = data['data'];
        }
      }
      
      int checkinsCount = 0;
      int inGymCount = 0;
      for (var att in attendanceList) {
        if (att is Map) {
          final date = att['date']?.toString() ?? att['created_at']?.toString() ?? '';
          if (date.contains(todayStr)) {
            checkinsCount++;
            final checkOut = att['check_out'];
            if (checkOut == null || checkOut.toString().isEmpty) {
              inGymCount++;
            }
          }
        }
      }
      setState(() {
        _todayCheckins = checkinsCount;
        _currentlyInGym = inGymCount;
      });
    } catch (e) {
      print('❌ Error parsing attendance: $e');
    }

    // Parse enquiries - count today's enquiries
    try {
      final enquiriesResponse = results[2];
      List<dynamic> enquiriesList = [];
      if (enquiriesResponse is List) {
        enquiriesList = enquiriesResponse;
      } else if (enquiriesResponse is Map) {
        final data = enquiriesResponse['data'];
        if (data is List) {
          enquiriesList = data;
        } else if (data is Map && data['data'] is List) {
          enquiriesList = data['data'];
        }
      }
      
      int todayEnquiriesCount = 0;
      int pendingFollowupsCount = 0;
      for (var enquiry in enquiriesList) {
        if (enquiry is Map) {
          final createdAt = enquiry['created_at']?.toString() ?? '';
          if (createdAt.contains(todayStr)) {
            todayEnquiriesCount++;
          }
          final status = (enquiry['status'] ?? '').toString().toLowerCase();
          if (status == 'followup' || status == 'follow_up' || status == 'pending') {
            pendingFollowupsCount++;
          }
        }
      }
      setState(() {
        _todayEnquiries = todayEnquiriesCount;
        _pendingFollowups = pendingFollowupsCount;
      });
    } catch (e) {
      print('❌ Error parsing enquiries: $e');
    }

    // Parse payments - calculate today's collected amount
    try {
      final paymentsResponse = results[3];
      List<dynamic> paymentsList = [];
      if (paymentsResponse is List) {
        paymentsList = paymentsResponse;
      } else if (paymentsResponse is Map) {
        final data = paymentsResponse['data'];
        if (data is List) {
          paymentsList = data;
        } else if (data is Map && data['data'] is List) {
          paymentsList = data['data'];
        }
      }
      
      double collected = 0.0;
      for (var payment in paymentsList) {
        if (payment is Map) {
          final paymentDate = payment['created_at']?.toString() ?? payment['date']?.toString() ?? '';
          if (paymentDate.contains(todayStr)) {
            final amount = payment['amount'] ?? payment['total_amount'] ?? 0.0;
            collected += amount is int ? amount.toDouble() : (amount is double ? amount : 0.0);
          }
        }
      }
      setState(() {
        _todayCollected = collected;
      });
    } catch (e) {
      print('❌ Error parsing payments: $e');
    }

    // Parse bookings - count today's bookings
    try {
      final bookingsResponse = results[4];
      List<dynamic> bookingsList = [];
      if (bookingsResponse is List) {
        bookingsList = bookingsResponse;
      } else if (bookingsResponse is Map) {
        final data = bookingsResponse['data'];
        if (data is List) {
          bookingsList = data;
        } else if (data is Map && data['data'] is List) {
          bookingsList = data['data'];
        }
      }
      
      int todayBookingsCount = 0;
      for (var booking in bookingsList) {
        if (booking is Map) {
          final bookingDate = booking['date']?.toString() ?? booking['booking_date']?.toString() ?? booking['created_at']?.toString() ?? '';
          if (bookingDate.contains(todayStr)) {
            todayBookingsCount++;
          }
        }
      }
      setState(() {
        _todayBookings = todayBookingsCount;
      });
    } catch (e) {
      print('❌ Error parsing bookings: $e');
    }

    // Parse members - count today's registrations
    try {
      final membersResponse = results[5];
      List<dynamic> membersList = [];
      if (membersResponse is List) {
        membersList = membersResponse;
      } else if (membersResponse is Map) {
        final data = membersResponse['data'];
        if (data is List) {
          membersList = data;
        } else if (data is Map && data['data'] is List) {
          membersList = data['data'];
        }
      }
      
      int todayRegCount = 0;
      for (var member in membersList) {
        if (member is Map) {
          final createdAt = member['created_at']?.toString() ?? member['join_date']?.toString() ?? '';
          if (createdAt.contains(todayStr)) {
            todayRegCount++;
          }
        }
      }
      setState(() {
        _todayRegistrations = todayRegCount;
      });
    } catch (e) {
      print('❌ Error parsing members: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser;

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
              return Icon(Icons.fitness_center, color: NeonTheme.neonBlue, size: 32.sp);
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
            Text(
              user?.name ?? 'Front Desk',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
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
                      child: Text('Logout', style: TextStyle(color: NeonTheme.error)),
                    ),
                  ],
                ),
              );
            },
            icon: Icon(Icons.logout_rounded, color: NeonTheme.error, size: 24.sp),
            tooltip: 'Logout',
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchStats,
          color: NeonTheme.neonBlue,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
              SliverToBoxAdapter(child: SizedBox(height: 16.h)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PremiumSectionHeader(
                        title: 'Today\'s Activity',
                        subtitle: 'Daily operations overview',
                      ),
                      SizedBox(height: 12.h),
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
                          : Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: _buildStatCard('Check-ins', '$_todayCheckins', Icons.login_rounded, NeonTheme.neonBlue)),
                                    SizedBox(width: 10.w),
                                    Expanded(child: _buildStatCard('In Gym', '$_currentlyInGym', Icons.person_rounded, NeonTheme.neonPurple)),
                                  ],
                                ),
                                SizedBox(height: 10.h),
                                Row(
                                  children: [
                                    Expanded(child: _buildStatCard('New Members', '$_todayRegistrations', Icons.person_add_rounded, NeonTheme.neonGreen)),
                                    SizedBox(width: 10.w),
                                    Expanded(child: _buildStatCard('Enquiries', '$_todayEnquiries', Icons.phone_rounded, NeonTheme.error)),
                                  ],
                                ),
                                SizedBox(height: 10.h),
                                Row(
                                  children: [
                                    Expanded(child: _buildStatCard('Collected', _todayCollected >= 100000 ? '₹${(_todayCollected / 100000).toStringAsFixed(1)}L' : _todayCollected >= 1000 ? '₹${(_todayCollected / 1000).toStringAsFixed(1)}K' : '₹${_todayCollected.toStringAsFixed(0)}', Icons.currency_rupee_rounded, NeonTheme.neonYellow)),
                                    SizedBox(width: 10.w),
                                    Expanded(child: _buildStatCard('Bookings', '$_todayBookings', Icons.event_rounded, NeonTheme.warning)),
                                  ],
                                ),
                                if (_pendingFollowups > 0) ...[
                                  SizedBox(height: 10.h),
                                  Row(
                                    children: [
                                      Expanded(child: _buildStatCard('Pending Followups', '$_pendingFollowups', Icons.notifications_active_rounded, NeonTheme.warning)),
                                      SizedBox(width: 10.w),
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: _fetchStats,
                                          child: _buildStatCard('Refresh', '↻', Icons.refresh_rounded, NeonTheme.info),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(height: 20.h)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PremiumSectionHeader(
                        title: 'Quick Actions',
                        subtitle: 'Navigate to key features',
                      ),
                      SizedBox(height: 12.h),
                      // Primary Actions - New Member & New Enquiry
                      Row(
                        children: [
                          Expanded(child: _buildPrimaryActionCard('New Member', Icons.person_add_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.frontDeskRegistrationNew))),
                          SizedBox(width: 10.w),
                          Expanded(child: _buildPrimaryActionCard('New Enquiry', Icons.assignment_rounded, NeonTheme.error, () => Get.toNamed(AppRoutes.frontDeskEnquiries))),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      // Secondary Actions
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 10.h,
                        childAspectRatio: 3.0,
                        children: [
                          _buildActionCard('Attendance (eSSL)', Icons.check_circle_rounded, NeonTheme.neonGreen, () => Get.toNamed(AppRoutes.frontDeskAttendance)),
                          _buildActionCard('Manage Enquiries', Icons.list_alt_rounded, NeonTheme.neonOrange, () => Get.toNamed(AppRoutes.frontDeskEnquiries)),
                          _buildActionCard('Slot Bookings', Icons.calendar_today_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.frontDeskBookings)),
                          _buildActionCard('View All Members', Icons.people_rounded, NeonTheme.info, () => Get.toNamed(AppRoutes.adminMembers)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(height: 24.h)),
              ],
            ),
          ),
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

  Widget _buildPrimaryActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color, color.withOpacity(0.8)]),
          borderRadius: BorderRadius.circular(20.r),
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
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: Colors.white, size: 24.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15.sp,
                  color: Colors.white,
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
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(16.r),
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
            SizedBox(width: 8.w),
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
}
