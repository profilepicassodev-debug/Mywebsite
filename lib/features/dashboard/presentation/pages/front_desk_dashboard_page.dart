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
  
  // Performance & Sales
  Map<String, dynamic>? _performance;
  Map<String, dynamic>? _salesStats;
  List<Map<String, dynamic>> _topPerformers = [];
  
  // Recent Data
  List<Map<String, dynamic>> _recentEnquiries = [];
  List<Map<String, dynamic>> _upcomingClasses = [];
  List<Map<String, dynamic>> _recentActivity = [];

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
      _performance = null;
      _salesStats = null;
      _topPerformers = [];
      _recentEnquiries = [];
      _upcomingClasses = [];
      _recentActivity = [];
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
    
    // Fetch additional data: Sales Stats, Recent Enquiries, Classes
    try {
      final today = DateTime.now();
      final month = today.month;
      final year = today.year;
      
      final additionalResults = await Future.wait([
        // Sales Stats
        api.frontDeskApi.getOverallSalesStats(params: {'period_type': 'monthly', 'month': month.toString(), 'year': year.toString()}).catchError((e) {
          print('⚠️ Sales stats API error: $e');
          return <String, dynamic>{};
        }),
        // Top Performers
        api.frontDeskApi.getTopPerformers(params: {'period_type': 'monthly', 'month': month.toString(), 'year': year.toString(), 'limit': '10'}).catchError((e) {
          print('⚠️ Top performers API error: $e');
          return <String, dynamic>{};
        }),
        // Classes for today
        api.classesApi.getAll(params: {'date': '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}'}).catchError((e) {
          print('⚠️ Classes API error: $e');
          return <dynamic>[];
        }),
      ]);
      
      // Process sales stats
      if (additionalResults[0] is Map && (additionalResults[0] as Map).isNotEmpty) {
        setState(() {
          _salesStats = Map<String, dynamic>.from(additionalResults[0] as Map);
        });
      }
      
      // Process top performers
      final performersData = additionalResults[1];
      if (performersData is Map) {
        final data = performersData['top_performers'] ?? performersData['data'];
        List<Map<String, dynamic>> performersList = [];
        if (data is List) {
          performersList = List<Map<String, dynamic>>.from(data);
        }
        setState(() {
          _topPerformers = performersList;
        });
      }
      
      // Process classes
      final classesResponse = additionalResults[2];
      List<Map<String, dynamic>> classesList = [];
      if (classesResponse is List) {
        classesList = List<Map<String, dynamic>>.from(classesResponse);
      } else if (classesResponse is Map) {
        final data = classesResponse['data'];
        if (data is List) {
          classesList = List<Map<String, dynamic>>.from(data);
        }
      }
      
      // Sort classes by time
      classesList.sort((a, b) {
        final timeA = a['start_time']?.toString() ?? a['time']?.toString() ?? '';
        final timeB = b['start_time']?.toString() ?? b['time']?.toString() ?? '';
        return timeA.compareTo(timeB);
      });
      
      setState(() {
        _upcomingClasses = classesList.take(5).toList();
      });
      
      // Calculate performance from existing data
      final enquiriesResponse = results[2];
      List<Map<String, dynamic>> enquiriesList = [];
      if (enquiriesResponse is List) {
        enquiriesList = List<Map<String, dynamic>>.from(enquiriesResponse);
      } else if (enquiriesResponse is Map) {
        final data = enquiriesResponse['data'];
        if (data is List) {
          enquiriesList = List<Map<String, dynamic>>.from(data);
        }
      }
      
      // Count monthly enquiries and members
      final firstDayOfMonth = DateTime(today.year, today.month, 1);
      int monthlyEnquiries = 0;
      int monthlyMembers = 0;
      double monthlyRevenue = 0.0;
      
      for (var enquiry in enquiriesList) {
        final createdAt = enquiry['created_at']?.toString() ?? '';
        if (createdAt.isNotEmpty) {
          try {
            final date = DateTime.parse(createdAt);
            if (date.isAfter(firstDayOfMonth.subtract(const Duration(days: 1)))) {
              monthlyEnquiries++;
            }
          } catch (e) {
            // Skip invalid dates
          }
        }
      }
      
      final membersResponse = results[5];
      List<Map<String, dynamic>> membersList = [];
      if (membersResponse is List) {
        membersList = List<Map<String, dynamic>>.from(membersResponse);
      } else if (membersResponse is Map) {
        final data = membersResponse['data'];
        if (data is List) {
          membersList = List<Map<String, dynamic>>.from(data);
        }
      }
      
      for (var member in membersList) {
        final createdAt = member['created_at']?.toString() ?? '';
        if (createdAt.isNotEmpty) {
          try {
            final date = DateTime.parse(createdAt);
            if (date.isAfter(firstDayOfMonth.subtract(const Duration(days: 1)))) {
              monthlyMembers++;
            }
          } catch (e) {
            // Skip invalid dates
          }
        }
      }
      
      final paymentsResponse = results[3];
      List<Map<String, dynamic>> paymentsList = [];
      if (paymentsResponse is List) {
        paymentsList = List<Map<String, dynamic>>.from(paymentsResponse);
      } else if (paymentsResponse is Map) {
        final data = paymentsResponse['data'];
        if (data is List) {
          paymentsList = List<Map<String, dynamic>>.from(data);
        }
      }
      
      for (var payment in paymentsList) {
        final paymentDate = payment['payment_date']?.toString() ?? payment['created_at']?.toString() ?? '';
        if (paymentDate.isNotEmpty) {
          try {
            final date = DateTime.parse(paymentDate);
            if (date.isAfter(firstDayOfMonth.subtract(const Duration(days: 1)))) {
              final amount = payment['amount'] ?? payment['total_amount'] ?? 0.0;
              monthlyRevenue += amount is int ? amount.toDouble() : (amount is double ? amount : 0.0);
            }
          } catch (e) {
            // Skip invalid dates
          }
        }
      }
      
      // Set performance (with default targets if not available)
      setState(() {
        _performance = {
          'stats': {
            'enquiries_created': monthlyEnquiries,
            'members_registered': monthlyMembers,
            'revenue': monthlyRevenue,
          },
          'targets': {
            'enquiries_target': 50, // Default target
            'members_target': 20, // Default target
            'revenue_target': 100000.0, // Default target
          },
        };
      });
      
      // Sort enquiries by date (most recent first)
      enquiriesList.sort((a, b) {
        final dateA = DateTime.tryParse(a['created_at']?.toString() ?? '') ?? DateTime(2000);
        final dateB = DateTime.tryParse(b['created_at']?.toString() ?? '') ?? DateTime(2000);
        return dateB.compareTo(dateA);
      });
      
      setState(() {
        _recentEnquiries = enquiriesList.take(5).toList();
      });
      
      // Build recent activity feed
      _buildRecentActivity();
    } catch (e) {
      print('❌ Error fetching additional front desk data: $e');
    }
  }
  
  void _buildRecentActivity() {
    final List<Map<String, dynamic>> activities = [];
    
    // Add recent enquiries
    for (var enquiry in _recentEnquiries.take(3)) {
      final name = enquiry['name'] ?? '${enquiry['first_name'] ?? ''} ${enquiry['last_name'] ?? ''}'.trim();
      final date = enquiry['created_at'];
      activities.add({
        'text': 'New enquiry: $name',
        'time': _formatTimeAgo(date?.toString()),
        'type': 'enquiry',
        'icon': Icons.phone_rounded,
        'color': NeonTheme.neonRed,
      });
    }
    
    // Add recent registrations
    if (_todayRegistrations > 0) {
      activities.add({
        'text': '$_todayRegistrations new member${_todayRegistrations > 1 ? 's' : ''} registered today',
        'time': 'Today',
        'type': 'registration',
        'icon': Icons.person_add_rounded,
        'color': NeonTheme.neonGreen,
      });
    }
    
    // Add check-ins
    if (_todayCheckins > 0) {
      activities.add({
        'text': '$_todayCheckins check-in${_todayCheckins > 1 ? 's' : ''} today',
        'time': 'Today',
        'type': 'checkin',
        'icon': Icons.login_rounded,
        'color': NeonTheme.neonBlue,
      });
    }
    
    setState(() {
      _recentActivity = activities.take(10).toList();
    });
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
              // Performance Dashboard Section
              if (_performance != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PremiumSectionHeader(
                          title: 'Performance Dashboard',
                          subtitle: 'Monthly targets & achievements',
                        ),
                        SizedBox(height: 12.h),
                        _buildPerformanceSection(),
                      ],
                    ),
                  ),
                ),
              if (_performance != null) SliverToBoxAdapter(child: SizedBox(height: 24.h)),
              // Sales Stats Section
              if (_salesStats != null || _topPerformers.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PremiumSectionHeader(
                          title: 'Sales Statistics',
                          subtitle: 'Revenue & performance metrics',
                        ),
                        SizedBox(height: 12.h),
                        _buildSalesStatsSection(),
                      ],
                    ),
                  ),
                ),
              if (_salesStats != null || _topPerformers.isNotEmpty) SliverToBoxAdapter(child: SizedBox(height: 24.h)),
              // Recent Enquiries Section
              if (_recentEnquiries.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            PremiumSectionHeader(
                              title: 'Recent Enquiries',
                              subtitle: 'Latest enquiries',
                            ),
                            TextButton(
                              onPressed: () => Get.toNamed(AppRoutes.frontDeskEnquiries),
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
                        SizedBox(height: 12.h),
                        _buildRecentEnquiriesList(),
                      ],
                    ),
                  ),
                ),
              if (_recentEnquiries.isNotEmpty) SliverToBoxAdapter(child: SizedBox(height: 24.h)),
              // Upcoming Classes Section
              if (_upcomingClasses.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PremiumSectionHeader(
                          title: 'Upcoming Classes',
                          subtitle: 'Today\'s scheduled classes',
                        ),
                        SizedBox(height: 12.h),
                        _buildUpcomingClassesList(),
                      ],
                    ),
                  ),
                ),
              if (_upcomingClasses.isNotEmpty) SliverToBoxAdapter(child: SizedBox(height: 24.h)),
              // Recent Activity Section
              if (_recentActivity.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PremiumSectionHeader(
                          title: 'Recent Activity',
                          subtitle: 'Latest updates',
                        ),
                        SizedBox(height: 12.h),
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
              if (_recentActivity.isNotEmpty) SliverToBoxAdapter(child: SizedBox(height: 24.h)),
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
  
  Widget _buildPerformanceSection() {
    if (_performance == null) return SizedBox.shrink();
    
    final stats = _performance!['stats'] ?? _performance!;
    final targets = _performance!['targets'] ?? {};
    
    final enquiriesCreated = stats['enquiries_created'] ?? 0;
    final membersRegistered = stats['members_registered'] ?? 0;
    final revenue = (stats['revenue'] ?? 0).toDouble();
    
    final enquiriesTarget = targets['enquiries_target'] ?? targets['enquiries'] ?? 50;
    final membersTarget = targets['members_target'] ?? targets['members'] ?? 20;
    final revenueTarget = (targets['revenue_target'] ?? targets['revenue'] ?? 100000).toDouble();
    
    return Column(
      children: [
        _buildPerformanceCard('Enquiries Created', enquiriesCreated, enquiriesTarget, Icons.phone_rounded, NeonTheme.neonBlue),
        SizedBox(height: 12.h),
        _buildPerformanceCard('Members Registered', membersRegistered, membersTarget, Icons.person_add_rounded, NeonTheme.neonGreen),
        SizedBox(height: 12.h),
        _buildPerformanceCard('Revenue', revenue, revenueTarget, Icons.currency_rupee_rounded, NeonTheme.neonYellow, isCurrency: true),
      ],
    );
  }
  
  Widget _buildPerformanceCard(String title, num current, num target, IconData icon, Color color, {bool isCurrency = false}) {
    final percentage = target > 0 ? (current / target * 100).clamp(0.0, 100.0) : 0.0;
    final displayCurrent = isCurrency ? '₹${current.toStringAsFixed(0)}' : current.toString();
    final displayTarget = isCurrency ? '₹${target.toStringAsFixed(0)}' : target.toString();
    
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
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Text(
                displayCurrent,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'Target: $displayTarget',
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.white70,
            ),
          ),
          SizedBox(height: 8.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8.h,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            '${percentage.toStringAsFixed(1)}% of target',
            style: TextStyle(
              fontSize: 11.sp,
              color: Colors.white54,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSalesStatsSection() {
    return Column(
      children: [
        if (_salesStats != null)
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Overall Sales',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        'Revenue',
                        '₹${(_salesStats!['revenue'] ?? 0).toString()}',
                        Icons.currency_rupee_rounded,
                        NeonTheme.neonGreen,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _buildStatItem(
                        'Enquiries',
                        '${_salesStats!['enquiries_created'] ?? 0}',
                        Icons.phone_rounded,
                        NeonTheme.neonBlue,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        'Members',
                        '${_salesStats!['members_registered'] ?? 0}',
                        Icons.person_add_rounded,
                        NeonTheme.neonYellow,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _buildStatItem(
                        'Conversion',
                        '${_salesStats!['conversion_rate'] ?? 0}%',
                        Icons.trending_up_rounded,
                        NeonTheme.neonPink,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        if (_topPerformers.isNotEmpty) ...[
          SizedBox(height: 12.h),
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Top Performers',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 12.h),
                ..._topPerformers.take(5).map((performer) => Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Row(
                    children: [
                      Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: BoxDecoration(
                          color: NeonTheme.neonBlue.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(Icons.person_rounded, color: NeonTheme.neonBlue, size: 20.sp),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              performer['name'] ?? performer['staff_name'] ?? 'Unknown',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Revenue: ₹${performer['revenue'] ?? 0}',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          ),
        ],
      ],
    );
  }
  
  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20.sp),
          SizedBox(height: 8.h),
          Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildRecentEnquiriesList() {
    return Column(
      children: _recentEnquiries.map<Widget>((enquiry) => Padding(
        padding: EdgeInsets.only(bottom: 8.h),
        child: GestureDetector(
          onTap: () {
            // Navigate to enquiry detail
            Get.toNamed(AppRoutes.frontDeskEnquiries);
          },
          child: PremiumCard(
            child: Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: NeonTheme.neonRed.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(Icons.phone_rounded, color: NeonTheme.neonRed, size: 20.sp),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        enquiry['name'] ?? '${enquiry['first_name'] ?? ''} ${enquiry['last_name'] ?? ''}'.trim() ?? 'Unknown',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        enquiry['phone'] ?? enquiry['phone_number'] ?? 'N/A',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: _getStatusColor(enquiry['status']?.toString()).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    enquiry['status']?.toString().toUpperCase() ?? 'NEW',
                    style: TextStyle(
                      color: _getStatusColor(enquiry['status']?.toString()),
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      )).toList(),
    );
  }
  
  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'converted':
        return Colors.green;
      case 'followup':
      case 'follow_up':
        return Colors.orange;
      case 'new':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
  
  Widget _buildUpcomingClassesList() {
    return Column(
      children: _upcomingClasses.map<Widget>((classItem) => Padding(
        padding: EdgeInsets.only(bottom: 8.h),
        child: PremiumCard(
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: NeonTheme.neonBlue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(Icons.fitness_center_rounded, color: NeonTheme.neonBlue, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      classItem['class_name'] ?? classItem['name'] ?? 'Unknown Class',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded, size: 12.sp, color: Colors.white70),
                        SizedBox(width: 4.w),
                        Text(
                          classItem['start_time'] ?? classItem['time'] ?? 'N/A',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12.sp,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Icon(Icons.person_rounded, size: 12.sp, color: Colors.white70),
                        SizedBox(width: 4.w),
                        Text(
                          '${classItem['current_enrollment'] ?? classItem['booked'] ?? 0}/${classItem['max_capacity'] ?? classItem['capacity'] ?? 20}',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      )).toList(),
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
}
