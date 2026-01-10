import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/widgets/premium_card.dart';

class SuperAdminDashboardPage extends StatefulWidget {
  const SuperAdminDashboardPage({super.key});

  @override
  State<SuperAdminDashboardPage> createState() => _SuperAdminDashboardPageState();
}

class _SuperAdminDashboardPageState extends State<SuperAdminDashboardPage> {
  bool _loading = true;
  String _selectedLocation = 'all';
  bool _showLocationDropdown = false;
  
  // Location data
  List<Map<String, dynamic>> _locations = [];
  
  // Overall stats
  int _totalLocations = 0;
  int _totalMembers = 0;
  int _totalActiveMembers = 0;
  int _totalTodayAttendance = 0;
  double _totalMonthlyRevenue = 0.0;
  int _totalStaff = 0;
  int _newEnquiries = 0;
  int _pendingFollowups = 0;
  int _expiringMemberships = 0;
  
  // Location-specific stats
  List<LocationStats> _locationStats = [];
  
  // Sales stats
  Map<String, dynamic>? _salesStats;
  List<Map<String, dynamic>> _topPerformers = [];
  List<Map<String, dynamic>> _locationSalesStats = [];
  
  // Recent activity
  List<ActivityItem> _recentActivity = [];
  
  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    if (!mounted) return;
    setState(() => _loading = true);
    
    // Reset stats to prevent showing stale data
    setState(() {
      _totalLocations = 0;
      _totalMembers = 0;
      _totalActiveMembers = 0;
      _totalTodayAttendance = 0;
      _totalMonthlyRevenue = 0.0;
      _totalStaff = 0;
      _newEnquiries = 0;
      _pendingFollowups = 0;
      _expiringMemberships = 0;
      _locations = [];
      _locationStats = [];
      _salesStats = null;
      _topPerformers = [];
      _locationSalesStats = [];
      _recentActivity = [];
    });
    
    try {
      // Try superadmin overview endpoint first
      try {
        final overviewResponse = await api.dashboardApi.getSuperadminOverview();
        final overviewData = overviewResponse['data'] ?? overviewResponse;
        
        if (overviewData is Map && overviewData['locations'] != null && (overviewData['locations'] as List).isNotEmpty) {
          _processOverviewData(Map<String, dynamic>.from(overviewData));
          await _fetchSalesStats();
          if (_selectedLocation != 'all') {
            await _fetchRecentActivity();
          }
          print('✅ Superadmin dashboard stats loaded successfully');
          if (mounted) {
            setState(() => _loading = false);
          }
          return;
        }
      } catch (e) {
        print('⚠️ Superadmin overview endpoint not available, using fallback: $e');
      }
      
      // Fallback to legacy method
      await _fetchWithFallback();
      await _fetchSalesStats();
      if (_selectedLocation != 'all') {
        await _fetchRecentActivity();
      }
      print('✅ Superadmin dashboard stats loaded successfully (fallback method)');
    } catch (e, stackTrace) {
      print('❌ Error fetching superadmin data: $e');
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
    final locationsData = List<Map<String, dynamic>>.from(data['locations'] ?? []);
    final overallData = data['overall'] ?? {};
    
    // Set locations
    _locations = locationsData.map((loc) {
      return {
        'id': loc['locationId'] ?? loc['id'],
        'name': loc['locationName'] ?? loc['name'],
        'city': loc['city'],
      };
    }).toList();
    
    // Set location stats
    _locationStats = locationsData.map((loc) {
      return LocationStats(
        locationId: loc['locationId'] ?? loc['id'],
        locationName: loc['locationName'] ?? loc['name'],
        totalMembers: loc['totalMembers'] ?? 0,
        activeMembers: loc['activeMembers'] ?? 0,
        todayAttendance: loc['todayAttendance'] ?? 0,
        monthlyRevenue: (loc['monthlyRevenue'] ?? 0).toDouble(),
        totalStaff: loc['totalStaff'] ?? 0,
        newEnquiries: loc['newEnquiries'] ?? 0,
        pendingFollowups: loc['pendingFollowups'] ?? 0,
        expiringMemberships: loc['expiringMemberships'] ?? 0,
      );
    }).toList();
    
    // Set overall stats
    _totalLocations = overallData['totalLocations'] ?? locationsData.length;
    _totalMembers = overallData['totalMembers'] ?? 0;
    _totalActiveMembers = overallData['totalActiveMembers'] ?? 0;
    _totalTodayAttendance = overallData['totalTodayAttendance'] ?? 0;
    _totalMonthlyRevenue = (overallData['totalMonthlyRevenue'] ?? 0).toDouble();
    _totalStaff = overallData['totalStaff'] ?? 0;
    _newEnquiries = overallData['newEnquiries'] ?? 0;
    _pendingFollowups = overallData['pendingFollowups'] ?? 0;
    _expiringMemberships = overallData['expiringMemberships'] ?? 0;
  }

  Future<void> _fetchWithFallback() async {
    try {
      // Fetch all data in parallel for better performance
      final results = await Future.wait([
        api.locationsApi.getAll().catchError((e) {
          print('⚠️ Locations API error: $e');
          return <dynamic>[];
        }),
        api.membersApi.getCount().catchError((e) {
          print('⚠️ Members count API error: $e');
          return <String, dynamic>{'count': 0};
        }),
        api.membersApi.getAll(params: {'limit': '10000', 'page': '1'}).catchError((e) {
          print('⚠️ Members API error: $e');
          return <dynamic>[];
        }),
        api.dashboardApi.getStats().catchError((e) {
          print('⚠️ Dashboard stats API error: $e');
          return <String, dynamic>{};
        }),
        api.staffApi.getAll().catchError((e) {
          print('⚠️ Staff API error: $e');
          return <dynamic>[];
        }),
        api.frontDeskApi.getEnquiries().catchError((e) {
          print('⚠️ Enquiries API error: $e');
          return <dynamic>[];
        }),
      ]);

      // Parse locations
      List<Map<String, dynamic>> locationsList = [];
      if (results[0] is List) {
        locationsList = List<Map<String, dynamic>>.from(results[0]);
      } else if (results[0] is Map) {
        final data = (results[0] as Map)['data'];
        if (data is List) {
          locationsList = List<Map<String, dynamic>>.from(data);
        } else if (data is Map && (data as Map)['data'] is List) {
          locationsList = List<Map<String, dynamic>>.from((data as Map)['data']);
        }
      }
      _locations = locationsList;
      
      // Parse members count
      final membersCountRes = results[1] as Map<String, dynamic>;
      final totalMembersCount = membersCountRes['count'] ?? 0;
      
      // Parse all members
      List<Map<String, dynamic>> allMembers = [];
      if (results[2] is List) {
        allMembers = List<Map<String, dynamic>>.from(results[2]);
      } else if (results[2] is Map) {
        final data = (results[2] as Map)['data'];
        if (data is List) {
          allMembers = List<Map<String, dynamic>>.from(data);
        } else if (data is Map && (data as Map)['data'] is List) {
          allMembers = List<Map<String, dynamic>>.from((data as Map)['data']);
        }
      }
      
      // Parse dashboard stats
      final dashboardStats = results[3] as Map<String, dynamic>;
      
      // Parse users/staff
      List<Map<String, dynamic>> allUsers = [];
      if (results[4] is List) {
        allUsers = List<Map<String, dynamic>>.from(results[4]);
      } else if (results[4] is Map) {
        final data = (results[4] as Map)['data'];
        if (data is List) {
          allUsers = List<Map<String, dynamic>>.from(data);
        } else if (data is Map && (data as Map)['data'] is List) {
          allUsers = List<Map<String, dynamic>>.from((data as Map)['data']);
        }
      }
      
      // Parse enquiries
      List<Map<String, dynamic>> allEnquiries = [];
      if (results[5] is List) {
        allEnquiries = List<Map<String, dynamic>>.from(results[5]);
      } else if (results[5] is Map) {
        final data = (results[5] as Map)['data'];
        if (data is List) {
          allEnquiries = List<Map<String, dynamic>>.from(data);
        } else if (data is Map && (data as Map)['data'] is List) {
          allEnquiries = List<Map<String, dynamic>>.from((data as Map)['data']);
        }
      }
    
    // Calculate location stats
    _locationStats = locationsList.map((location) {
      final locationId = location['id'];
      final locationMembers = allMembers.where((m) => m['location_id'] == locationId).toList();
      final locationUsers = allUsers.where((u) => u['location_id'] == locationId).toList();
      final locationEnquiries = allEnquiries.where((e) => e['location_id'] == locationId).toList();
      
      return LocationStats(
        locationId: locationId,
        locationName: location['name'] ?? '',
        totalMembers: locationMembers.length,
        activeMembers: locationMembers.where((m) => (m['status'] ?? m['membership_status']) == 'active').length,
        todayAttendance: (dashboardStats['today_member_checkins'] ?? 0) ~/ locationsList.length,
        monthlyRevenue: locationMembers.fold<double>(0.0, (sum, m) => sum + ((m['amount'] ?? m['monthlyPayment'] ?? m['monthly_payment'] ?? 0) as num).toDouble()),
        totalStaff: locationUsers.where((u) => u['role'] != 'member').length,
        newEnquiries: locationEnquiries.where((e) => e['status'] == 'new').length,
        pendingFollowups: locationEnquiries.where((e) => e['status'] == 'followup' || e['status'] == 'follow_up').length,
        expiringMemberships: locationMembers.where((m) {
          final expiry = m['end_date'] ?? m['membership_expiry'] ?? m['membershipExpiry'];
          if (expiry == null) return false;
          final expiryDate = DateTime.tryParse(expiry.toString());
          if (expiryDate == null) return false;
          final now = DateTime.now();
          final thirtyDaysFromNow = now.add(const Duration(days: 30));
          return expiryDate.isAfter(now) && expiryDate.isBefore(thirtyDaysFromNow);
        }).length,
      );
    }).toList();
    
    // Set overall stats
    _totalLocations = locationsList.length;
    _totalMembers = totalMembersCount > 0 ? totalMembersCount : allMembers.length;
    _totalActiveMembers = _locationStats.fold(0, (sum, s) => sum + s.activeMembers);
    _totalTodayAttendance = dashboardStats['today_member_checkins'] ?? 0;
    _totalMonthlyRevenue = _locationStats.fold<double>(0.0, (sum, s) => sum + s.monthlyRevenue);
    _totalStaff = _locationStats.fold(0, (sum, s) => sum + s.totalStaff);
    _newEnquiries = _locationStats.fold(0, (sum, s) => sum + s.newEnquiries);
    _pendingFollowups = dashboardStats['pending_followups'] ?? _locationStats.fold(0, (sum, s) => sum + s.pendingFollowups);
    _expiringMemberships = _locationStats.fold(0, (sum, s) => sum + s.expiringMemberships);
    } catch (e) {
      print('❌ Error in _fetchWithFallback: $e');
      // Set default values on error
      setState(() {
        _totalLocations = 0;
        _totalMembers = 0;
        _totalActiveMembers = 0;
        _totalTodayAttendance = 0;
        _totalMonthlyRevenue = 0.0;
        _totalStaff = 0;
        _newEnquiries = 0;
        _pendingFollowups = 0;
        _expiringMemberships = 0;
        _locationStats = [];
      });
    }
  }

  Future<void> _fetchSalesStats() async {
    try {
      final today = DateTime.now();
      final params = {
        'period_type': 'monthly',
        'month': (today.month).toString(),
        'year': today.year.toString(),
        if (_selectedLocation != 'all') 'location_id': _selectedLocation,
      };
      
      Map<String, dynamic>? overallRes;
      Map<String, dynamic>? topPerformersRes;
      Map<String, dynamic>? locationStatsRes;
      
      // Try primary endpoints first
      try {
        overallRes = await api.frontDeskApi.getOverallSalesStats(params: params);
        print('✅ Sales stats loaded successfully');
      } catch (e) {
        print('❌ Sales stats endpoint failed: $e');
        // Fallback: calculate from payments and enquiries
        try {
          final paymentsResponse = await api.paymentsApi.getAll(params: {
            'month': today.month.toString(),
            'year': today.year.toString(),
          });
          final enquiriesResponse = await api.frontDeskApi.getEnquiries(params: params);
          
          List<Map<String, dynamic>> paymentsList = [];
          List<Map<String, dynamic>> enquiriesList = [];
          
          // Handle payments response
          if (paymentsResponse is List) {
            paymentsList = List<Map<String, dynamic>>.from((paymentsResponse as List).map((e) => e as Map<String, dynamic>));
          } else if (paymentsResponse is Map) {
            final paymentsMap = Map<String, dynamic>.from(paymentsResponse as Map);
            final paymentsData = paymentsMap['data'];
            if (paymentsData != null && paymentsData is List) {
              paymentsList = List<Map<String, dynamic>>.from((paymentsData as List).map((e) => e as Map<String, dynamic>));
            }
          }
          
          // Handle enquiries response
          if (enquiriesResponse is List) {
            enquiriesList = List<Map<String, dynamic>>.from((enquiriesResponse as List).map((e) => e as Map<String, dynamic>));
          } else if (enquiriesResponse is Map) {
            final enquiriesMap = Map<String, dynamic>.from(enquiriesResponse as Map);
            final enquiriesData = enquiriesMap['data'];
            if (enquiriesData != null && enquiriesData is List) {
              enquiriesList = List<Map<String, dynamic>>.from((enquiriesData as List).map((e) => e as Map<String, dynamic>));
            }
          }
          
          final totalRevenue = paymentsList.fold<double>(0.0, (sum, p) => sum + ((p['amount'] ?? p['total_amount'] ?? 0) as num).toDouble());
          final totalEnquiries = enquiriesList.length;
          final convertedEnquiries = paymentsList.length;
          
          overallRes = {
            'enquiries_created': totalEnquiries,
            'members_registered': convertedEnquiries,
            'enquiries_converted': convertedEnquiries,
            'total_revenue': totalRevenue,
            'conversion_rate': totalEnquiries > 0 ? ((convertedEnquiries / totalEnquiries) * 100).toStringAsFixed(1) : '0',
          };
        } catch (fallbackError) {
          print('❌ Fallback calculation failed: $fallbackError');
          overallRes = null;
        }
      }
      
      try {
        topPerformersRes = await api.frontDeskApi.getTopPerformers(params: params);
      } catch (e) {
        print('❌ Top performers endpoint failed: $e');
        topPerformersRes = null;
      }
      
      if (_selectedLocation == 'all') {
        try {
          locationStatsRes = await api.frontDeskApi.getLocationSalesStats(params: params);
        } catch (e) {
          print('❌ Location sales stats endpoint failed: $e');
          locationStatsRes = null;
        }
      }
      
      if (overallRes != null) {
        _salesStats = overallRes is Map ? overallRes : (overallRes['data'] ?? {});
        setState(() {});
      }
      
      if (topPerformersRes != null) {
        final data = topPerformersRes is Map ? topPerformersRes : (topPerformersRes['data'] ?? {});
        _topPerformers = List<Map<String, dynamic>>.from(data['top_performers'] ?? data['performers'] ?? []);
        setState(() {});
      }
      
      if (locationStatsRes != null) {
        final data = locationStatsRes is Map ? locationStatsRes : (locationStatsRes['data'] ?? {});
        _locationSalesStats = List<Map<String, dynamic>>.from(data['location_stats'] ?? data['locations'] ?? []);
        setState(() {});
      }
    } catch (e) {
      print('❌ Error fetching sales stats: $e');
    }
  }

  Future<void> _fetchRecentActivity() async {
    if (_selectedLocation == 'all') {
      setState(() => _recentActivity = []);
      return;
    }
    
    try {
      final locationParams = {'location_id': _selectedLocation};
      
      List<dynamic> membersRes = [];
      List<dynamic> paymentsRes = [];
      List<dynamic> enquiriesRes = [];
      List<dynamic> attendanceRes = [];
      
      try {
        membersRes = await api.membersApi.getAll(params: {'limit': '10000', 'page': '1', ...locationParams});
      } catch (e) {
        membersRes = [];
      }
      
      try {
        paymentsRes = await api.paymentsApi.getAll(params: {'dateFrom': DateTime.now().subtract(const Duration(days: 7)).toIso8601String().split('T')[0], ...locationParams});
      } catch (e) {
        paymentsRes = [];
      }
      
      try {
        enquiriesRes = await api.frontDeskApi.getEnquiries(params: locationParams);
      } catch (e) {
        enquiriesRes = [];
      }
      
      try {
        attendanceRes = await api.attendanceApi.getAll(params: {'date': DateTime.now().toIso8601String().split('T')[0], ...locationParams});
      } catch (e) {
        attendanceRes = [];
      }
      
      List<Map<String, dynamic>> members = membersRes is List ? List<Map<String, dynamic>>.from(membersRes) : [];
      List<Map<String, dynamic>> payments = paymentsRes is List ? List<Map<String, dynamic>>.from(paymentsRes) : [];
      List<Map<String, dynamic>> enquiries = enquiriesRes is List ? List<Map<String, dynamic>>.from(enquiriesRes) : [];
      
      final activities = <ActivityItem>[];
      
      // Recent members
      members.sort((a, b) {
        final dateA = DateTime.tryParse((a['created_at'] ?? a['createdAt'] ?? '').toString()) ?? DateTime(0);
        final dateB = DateTime.tryParse((b['created_at'] ?? b['createdAt'] ?? '').toString()) ?? DateTime(0);
        return dateB.compareTo(dateA);
      });
      
      for (var member in members.take(3)) {
        final name = '${member['first_name'] ?? ''} ${member['last_name'] ?? ''}'.trim();
        activities.add(ActivityItem(
          text: 'New member registered: ${name.isNotEmpty ? name : 'Unknown Member'}',
          time: _formatTimeAgo(member['created_at'] ?? member['createdAt']),
        ));
      }
      
      // Recent payments
      final completedPayments = payments.where((p) => p['status'] == 'completed').toList();
      completedPayments.sort((a, b) {
        final dateA = DateTime.tryParse((a['payment_date'] ?? a['created_at'] ?? a['createdAt'] ?? '').toString()) ?? DateTime(0);
        final dateB = DateTime.tryParse((b['payment_date'] ?? b['created_at'] ?? b['createdAt'] ?? '').toString()) ?? DateTime(0);
        return dateB.compareTo(dateA);
      });
      
      for (var payment in completedPayments.take(2)) {
        final amount = (payment['amount'] ?? payment['total_amount'] ?? 0).toString();
        activities.add(ActivityItem(
          text: 'Payment received: ₹${double.tryParse(amount)?.toStringAsFixed(0) ?? amount}',
          time: _formatTimeAgo(payment['payment_date'] ?? payment['created_at'] ?? payment['createdAt']),
        ));
      }
      
      activities.sort((a, b) => b.time.compareTo(a.time));
      setState(() => _recentActivity = activities.take(5).toList());
    } catch (e) {
      print('Error fetching recent activity: $e');
      setState(() => _recentActivity = []);
    }
  }

  String _formatTimeAgo(dynamic dateStr) {
    if (dateStr == null) return 'Unknown time';
    try {
      final date = DateTime.tryParse(dateStr.toString());
      if (date == null) return 'Unknown time';
      
      final now = DateTime.now();
      final diff = now.difference(date);
      
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
      if (diff.inHours < 24) return '${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago';
      if (diff.inDays < 7) return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
      return date.toString().split(' ')[0];
    } catch (e) {
      return 'Unknown time';
    }
  }

  LocationStats? get _currentStats {
    if (_selectedLocation == 'all') return null;
    try {
      return _locationStats.firstWhere((s) => s.locationId == _selectedLocation);
    } catch (e) {
      return null;
    }
  }

  String get _currentLocationName {
    if (_selectedLocation == 'all') return 'All Locations';
    try {
      final location = _locations.firstWhere((l) => l['id'] == _selectedLocation);
      return location['name'] ?? 'All Locations';
    } catch (e) {
      return 'All Locations';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Get.find<AuthController>().currentUser;
    
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                  strokeWidth: 3,
                ),
              )
            : RefreshIndicator(
                onRefresh: _fetchData,
                color: NeonTheme.neonGreen,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                  // Aesthetic Header - Full Width (Member Design System Style)
                  SliverToBoxAdapter(
                    child: Container(
                      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(12.w),
                                decoration: BoxDecoration(
                                  color: NeonTheme.neonPurple.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Icon(
                                  Icons.dashboard_rounded,
                                  color: NeonTheme.neonPurple,
                                  size: 28.sp,
                                ),
                              ),
                              SizedBox(width: 16.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'SUPERADMIN DASHBOARD',
                                      style: NeonTheme.headlineSmall.copyWith(
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.w900,
                                        height: 1.2,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      'Welcome, ${user?.name?.split(' ').first ?? 'Admin'}',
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
                          SizedBox(height: 20.h),
                          // Location Selector - Premium pill
                          GestureDetector(
                            onTap: () => setState(() => _showLocationDropdown = !_showLocationDropdown),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 14.h,
                              ),
                              decoration: BoxDecoration(
                                color: NeonTheme.bgCard,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: NeonTheme.bgCardLight),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _selectedLocation == 'all' ? Icons.public_rounded : Icons.location_on_rounded,
                                    color: NeonTheme.neonGreen,
                                    size: 20.sp,
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Text(
                                      _currentLocationName,
                                      style: NeonTheme.titleMedium.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    _showLocationDropdown ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                                    color: NeonTheme.textSecondary,
                                    size: 20.sp,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          // Dropdown Menu - Clean
                          if (_showLocationDropdown) ...[
                            SizedBox(height: 12.h),
                            Container(
                              constraints: BoxConstraints(maxHeight: 300.h),
                              decoration: BoxDecoration(
                                color: NeonTheme.bgCard,
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(color: NeonTheme.bgCardLight),
                              ),
                              child: ListView(
                                shrinkWrap: true,
                                children: [
                                  _buildLocationOption('all', 'All Locations', Icons.public_rounded),
                                  ...(_locations.map((loc) => _buildLocationOption(
                                    loc['id'],
                                    loc['name'],
                                    Icons.location_on_rounded,
                                    city: loc['city'],
                                  ))),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  
                  // Stats Grid
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.1,
                        crossAxisSpacing: NeonTheme.spacingLG,
                        mainAxisSpacing: NeonTheme.spacingLG,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (_selectedLocation == 'all') {
                            // Show 6 stats when "all" is selected
                            final stats = [
                              _StatData('Locations', _totalLocations.toString(), 'Active branches', Icons.location_city_rounded, NeonTheme.neonPurple),
                              _StatData('Members', _totalMembers.toString(), '$_totalActiveMembers active', Icons.people_rounded, NeonTheme.neonBlue),
                              _StatData('Attendance', _totalTodayAttendance.toString(), 'Today', Icons.check_circle_rounded, NeonTheme.neonGreen),
                              _StatData('Revenue', '₹${(_totalMonthlyRevenue / 1000).toStringAsFixed(0)}K', 'Monthly', Icons.trending_up_rounded, NeonTheme.neonYellow),
                              _StatData('Enquiries', _newEnquiries.toString(), 'New leads', Icons.phone_rounded, NeonTheme.neonOrange),
                              _StatData('Staff', _totalStaff.toString(), 'Active', Icons.badge_rounded, NeonTheme.neonPink),
                            ];
                            if (index < stats.length) {
                              return _buildStatCard(stats[index]);
                            }
                          } else {
                            // Show 5 stats when specific location is selected
                            final current = _currentStats;
                            if (current == null) return SizedBox.shrink();
                            
                            final stats = [
                              _StatData('Members', current.totalMembers.toString(), '${current.activeMembers} active', Icons.people_rounded, NeonTheme.neonBlue),
                              _StatData('Attendance', current.todayAttendance.toString(), 'Today', Icons.check_circle_rounded, NeonTheme.neonGreen),
                              _StatData('Revenue', '₹${(current.monthlyRevenue / 1000).toStringAsFixed(0)}K', 'Monthly', Icons.trending_up_rounded, NeonTheme.neonYellow),
                              _StatData('Enquiries', current.newEnquiries.toString(), 'New', Icons.phone_rounded, NeonTheme.neonOrange),
                              _StatData('Staff', current.totalStaff.toString(), 'Active', Icons.badge_rounded, NeonTheme.neonPink),
                            ];
                            if (index < stats.length) {
                              return _buildStatCard(stats[index]);
                            }
                          }
                          return SizedBox.shrink();
                        },
                        childCount: _selectedLocation == 'all' ? 6 : 5,
                      ),
                    ),
                  ),
                  
                  SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                  
                  // Sales Performance Section
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(NeonTheme.spacingMD),
                                decoration: BoxDecoration(
                                  color: NeonTheme.neonYellow.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(color: NeonTheme.neonYellow.withOpacity(0.3), width: 1),
                                ),
                                child: Icon(Icons.trending_up_rounded, color: NeonTheme.neonYellow, size: 20.sp),
                              ),
                              SizedBox(width: NeonTheme.spacingMD),
                              Text(
                                'Sales Performance',
                                style: TextStyle(
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: NeonTheme.spacingXL),
                          
                          // Performance Cards - 2x2 grid
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            crossAxisSpacing: 16.w,
                            mainAxisSpacing: 16.h,
                            childAspectRatio: 1.15,
                            children: [
                              _buildPerformanceCard(
                                'Enquiries',
                                _salesStats?['enquiries_created'] ?? 0,
                                Icons.phone_rounded,
                                NeonTheme.neonBlue,
                              ),
                              _buildPerformanceCard(
                                'Members',
                                _salesStats?['members_registered'] ?? 0,
                                Icons.person_add_rounded,
                                NeonTheme.neonGreen,
                              ),
                              _buildPerformanceCard(
                                'Conversions',
                                _salesStats?['enquiries_converted'] ?? 0,
                                Icons.trending_up_rounded,
                                NeonTheme.neonPurple,
                                isCurrency: false,
                              ),
                              _buildPerformanceCard(
                                'Revenue',
                                _salesStats?['total_revenue'] ?? 0,
                                Icons.currency_rupee_rounded,
                                NeonTheme.neonYellow,
                                isCurrency: true,
                              ),
                            ],
                          ),
                          
                          // Conversion Rate
                          if (_salesStats?['conversion_rate'] != null) ...[
                            SizedBox(height: NeonTheme.spacingXL),
                            Container(
                              padding: EdgeInsets.all(NeonTheme.spacingXL),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [NeonTheme.neonGreen.withOpacity(0.2), NeonTheme.neonBlue.withOpacity(0.1)],
                                ),
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(color: NeonTheme.neonGreen.withOpacity(0.3), width: 1),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.percent_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                                  SizedBox(width: NeonTheme.spacingMD),
                                  Expanded(
                                    child: Text(
                                      'Overall Conversion Rate: ${_salesStats!['conversion_rate']}%',
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          
                          SizedBox(height: 24.h),
                          
                          // Top Performers and Location Sales Stats
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildTopPerformersCard(),
                              ),
                              SizedBox(width: NeonTheme.spacingLG),
                              Expanded(
                                child: _buildLocationSalesStatsCard(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                  
                  // Location Performance / Quick Actions
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: _selectedLocation == 'all'
                          ? _buildLocationPerformanceCards()
                          : _buildQuickActions(),
                    ),
                  ),
                  
                  SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                  
                  // Quick Actions / Recent Activity
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: _selectedLocation == 'all'
                          ? _buildQuickActionsSidebar()
                          : _buildRecentActivity(),
                    ),
                  ),
                  
                  SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                  
                  // Alerts Section
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(NeonTheme.spacingMD),
                                decoration: BoxDecoration(
                                  color: NeonTheme.warning.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(color: NeonTheme.warning.withOpacity(0.3), width: 1),
                                ),
                                child: Icon(Icons.notifications_active_rounded, color: NeonTheme.warning, size: 20.sp),
                              ),
                              SizedBox(width: NeonTheme.spacingMD),
                              Text(
                                'Alerts & Notifications',
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: NeonTheme.spacingLG),
                          Row(
                            children: [
                          Expanded(
                            child: _buildAlertCard(
                              _expiringMemberships,
                              'Expiring in 30 days',
                              Icons.access_time_rounded,
                              NeonTheme.warning,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _buildAlertCard(
                              _pendingFollowups,
                              'Pending Follow-ups',
                              Icons.notifications_active_rounded,
                              NeonTheme.error,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _buildAlertCard(
                              12,
                              'Growth this month',
                              Icons.trending_up_rounded,
                              NeonTheme.success,
                              isPercentage: true,
                            ),
                          ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Bottom padding for navigation bar
                  SliverToBoxAdapter(child: SizedBox(height: NeonTheme.spacing5XL)),
                  ],
                ),
              ),
      ),
    );
  }
  
  Widget _buildPerformanceCard(String title, dynamic value, IconData icon, Color color, {bool isCurrency = false}) {
    final displayValue = isCurrency 
        ? '₹${(value is num ? value.toDouble() : 0.0).toStringAsFixed(0)}'
        : value.toString();
    
    return PremiumCard(
      padding: EdgeInsets.all(NeonTheme.spacingXL),
      borderRadius: 20.0,
      accentColor: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Icon at top
          Container(
            padding: EdgeInsets.all(NeonTheme.spacingMD),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          Spacer(),
          // Value
          Text(
            displayValue,
            style: TextStyle(
              fontSize: 32.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -1.0,
              height: 1.0,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: NeonTheme.spacingSM),
          // Label
          Text(
            title,
            style: NeonTheme.titleSmall.copyWith(
              color: NeonTheme.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
  
  Widget _buildTopPerformersCard() {
    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 20.0,
      accentColor: NeonTheme.neonBlue,
      enableGlow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: NeonTheme.neonBlue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.3), width: 1),
                ),
                child: Icon(Icons.trending_up_rounded, color: NeonTheme.neonBlue, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Text(
                'Top Performers',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          if (_topPerformers.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingXL),
              child: Text(
                'No performance data available',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.white.withOpacity(0.5),
                ),
                textAlign: TextAlign.center,
              ),
            )
          else
            ...(_topPerformers.take(5).map((performer) {
              final index = _topPerformers.indexOf(performer);
              return Padding(
                padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
                child: Container(
                  padding: EdgeInsets.all(NeonTheme.spacingMD),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: index == 0 
                                ? [NeonTheme.warning, NeonTheme.warning.withOpacity(0.7)]
                                : index == 1
                                    ? [NeonTheme.textSecondary, NeonTheme.textSecondary.withOpacity(0.7)]
                                    : [NeonTheme.neonBlue, NeonTheme.neonPurple],
                          ),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              performer['name'] ?? 'Unknown',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              performer['location_name'] ?? '',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: Colors.white.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '₹${(performer['revenue'] ?? 0).toString()}',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${performer['members_registered'] ?? 0} members',
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            })),
        ],
      ),
    );
  }
  
  Widget _buildLocationSalesStatsCard() {
    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 20.0,
      accentColor: NeonTheme.neonPurple,
      enableGlow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: NeonTheme.neonPurple.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: NeonTheme.neonPurple.withOpacity(0.3), width: 1),
                ),
                child: Icon(Icons.location_on_rounded, color: NeonTheme.neonPurple, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Text(
                'Location Sales',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          if (_locationSalesStats.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingXL),
              child: Text(
                'No location data available',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.white.withOpacity(0.5),
                ),
                textAlign: TextAlign.center,
              ),
            )
          else
            ...(_locationSalesStats.map((location) {
              return Padding(
                padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
                child: Container(
                  padding: EdgeInsets.all(NeonTheme.spacingMD),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              location['location_name'] ?? '',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            '₹${(location['revenue'] ?? 0).toString()}',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w900,
                              color: NeonTheme.neonBlue,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: NeonTheme.spacingSM),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              Text(
                                'Enquiries',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: Colors.white.withOpacity(0.6),
                                ),
                              ),
                              Text(
                                '${location['enquiries_created'] ?? 0}',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                'Members',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: Colors.white.withOpacity(0.6),
                                ),
                              ),
                              Text(
                                '${location['members_registered'] ?? 0}',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                'Conversion',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: Colors.white.withOpacity(0.6),
                                ),
                              ),
                              Text(
                                '${location['conversion_rate'] ?? 0}%',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            })),
        ],
      ),
    );
  }
  
  Widget _buildLocationPerformanceCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Locations',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: 16.h),
        if (_locationStats.isEmpty)
          PremiumCard(
            padding: EdgeInsets.all(NeonTheme.spacing4XL),
            borderRadius: 20.0,
            accentColor: NeonTheme.neonPurple,
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.location_city_rounded, size: 60.sp, color: NeonTheme.textTertiary),
                  SizedBox(height: 16.h),
                  Text(
                    'No locations',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: NeonTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 1.1,
            ),
            itemCount: _locationStats.length,
            itemBuilder: (context, index) {
              final stat = _locationStats[index];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedLocation = stat.locationId;
                  });
                  _fetchSalesStats();
                  _fetchRecentActivity();
                },
                child: PremiumCard(
                  padding: EdgeInsets.all(20.w),
                  borderRadius: 20.0,
                  accentColor: NeonTheme.neonPurple,
                  enableGlow: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(8.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonPurple.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Icon(Icons.location_on_rounded, color: NeonTheme.neonPurple, size: 18.sp),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              stat.locationName,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Expanded(
                        child: GridView.count(
                          crossAxisCount: 2,
                          mainAxisSpacing: 6.h,
                          crossAxisSpacing: 6.w,
                          physics: const NeverScrollableScrollPhysics(),
                          childAspectRatio: 1.3,
                          children: [
                            _buildMiniStat('Members', stat.totalMembers.toString(), NeonTheme.neonBlue),
                            _buildMiniStat('Today', stat.todayAttendance.toString(), NeonTheme.neonGreen),
                            _buildMiniStat('Revenue', '₹${(stat.monthlyRevenue / 1000).toStringAsFixed(0)}K', NeonTheme.neonYellow),
                            _buildMiniStat('Staff', stat.totalStaff.toString(), NeonTheme.neonPurple),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
  
  Widget _buildMiniStat(String label, String value, Color color) {
    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.sp,
              color: Colors.white.withOpacity(0.6),
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  Widget _buildQuickActions() {
    final actions = [
      {'label': 'Members', 'icon': Icons.people_rounded, 'route': AppRoutes.adminMembers, 'color': NeonTheme.neonGreen},
      {'label': 'Enquiries', 'icon': Icons.phone_rounded, 'route': AppRoutes.adminEnquiries, 'color': NeonTheme.neonOrange},
      {'label': 'Users', 'icon': Icons.person_rounded, 'route': AppRoutes.adminUsers, 'color': NeonTheme.neonBlue},
      {'label': 'Locations', 'icon': Icons.location_city_rounded, 'route': AppRoutes.adminLocations, 'color': NeonTheme.neonPurple},
      {'label': 'Payments', 'icon': Icons.payment_rounded, 'route': AppRoutes.adminPayments, 'color': NeonTheme.neonYellow},
      {'label': 'Reports', 'icon': Icons.analytics_rounded, 'route': AppRoutes.adminReports, 'color': NeonTheme.info},
      {'label': 'Plans', 'icon': Icons.card_membership_rounded, 'route': AppRoutes.adminMembershipPlans, 'color': NeonTheme.neonPink},
      {'label': 'Equipment', 'icon': Icons.fitness_center_rounded, 'route': AppRoutes.adminEquipment, 'color': NeonTheme.warning},
      {'label': 'Settings', 'icon': Icons.settings_rounded, 'route': AppRoutes.adminSettings, 'color': NeonTheme.textSecondary},
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: 16.h),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12.w,
            mainAxisSpacing: 12.h,
            childAspectRatio: 1.0,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return PremiumCard(
              padding: EdgeInsets.all(16.w),
              borderRadius: 20.0,
              accentColor: action['color'] as Color,
              enableGlow: true,
              onTap: () => Get.toNamed(action['route'] as String),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: (action['color'] as Color).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Icon(action['icon'] as IconData, color: action['color'] as Color, size: 28.sp),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      action['label'] as String,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
            );
          },
        ),
      ],
    );
  }
  
  Widget _buildQuickActionsSidebar() {
    final actions = [
      {'label': 'New Member', 'icon': Icons.person_add_rounded, 'route': AppRoutes.adminMembers, 'color': NeonTheme.neonGreen},
      {'label': 'New Enquiry', 'icon': Icons.assignment_rounded, 'route': AppRoutes.adminEnquiries, 'color': NeonTheme.error},
      {'label': 'Users', 'icon': Icons.person_rounded, 'route': AppRoutes.adminUsers, 'color': NeonTheme.neonBlue},
      {'label': 'Locations', 'icon': Icons.business_rounded, 'route': AppRoutes.adminLocations, 'color': NeonTheme.neonPurple},
      {'label': 'Reports', 'icon': Icons.analytics_rounded, 'route': AppRoutes.adminReports, 'color': NeonTheme.info},
      {'label': 'Settings', 'icon': Icons.settings_rounded, 'route': AppRoutes.adminSettings, 'color': NeonTheme.textSecondary},
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: NeonTheme.neonPurple.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: NeonTheme.neonPurple.withOpacity(0.3), width: 1),
              ),
              child: Icon(Icons.credit_card_rounded, color: NeonTheme.neonPurple, size: 20.sp),
            ),
            SizedBox(width: 12.w),
            Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        ...(actions.map((action) {
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: PremiumCard(
              padding: EdgeInsets.all(14.w),
              borderRadius: 16.0,
              accentColor: action['color'] as Color,
              enableGlow: true,
              onTap: () => Get.toNamed(action['route'] as String),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [(action['color'] as Color).withOpacity(0.3), (action['color'] as Color).withOpacity(0.2)],
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: (action['color'] as Color).withOpacity(0.2),
                            blurRadius: 8,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                      ),
                      child: Icon(action['icon'] as IconData, color: action['color'] as Color, size: 20.sp),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        action['label'] as String,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
              ),
            ),
          );
        })),
      ],
    );
  }
  
  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: NeonTheme.neonBlue.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.3), width: 1),
              ),
              child: Icon(Icons.access_time_rounded, color: NeonTheme.neonBlue, size: 20.sp),
            ),
            SizedBox(width: 12.w),
            Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        if (_recentActivity.isEmpty)
          PremiumCard(
            padding: EdgeInsets.all(NeonTheme.spacing4XL),
            borderRadius: 20.0,
            accentColor: NeonTheme.neonBlue,
            child: Text(
              'No recent activity',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.white.withOpacity(0.5),
              ),
              textAlign: TextAlign.center,
            ),
          )
        else
          ...(_recentActivity.map((activity) {
            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: PremiumCard(
                padding: EdgeInsets.all(14.w),
                borderRadius: 12.0,
                accentColor: NeonTheme.neonBlue,
                child: Row(
                  children: [
                    Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [NeonTheme.neonBlue, NeonTheme.neonPurple],
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activity.text,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            activity.time,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.white.withOpacity(0.5),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          })),
      ],
    );
  }
  
  Widget _buildAlertCard(int value, String label, IconData icon, Color color, {bool isPercentage = false}) {
    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 20.0,
      accentColor: color,
      enableGlow: true,
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: color.withOpacity(0.3), width: 1),
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPercentage ? '+$value%' : value.toString(),
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.white.withOpacity(0.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildOperationsButton(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [NeonTheme.neonBlue.withOpacity(0.3), NeonTheme.neonPurple.withOpacity(0.2)],
          ),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.4), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: NeonTheme.neonBlue, size: 16.sp),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationOption(String id, String name, IconData icon, {String? city}) {
    final isSelected = _selectedLocation == id;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedLocation = id;
          _showLocationDropdown = false;
        });
        _fetchSalesStats();
        if (id != 'all') {
          _fetchRecentActivity();
        } else {
          setState(() => _recentActivity = []);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: isSelected ? NeonTheme.neonGreen.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: isSelected ? NeonTheme.neonGreen.withOpacity(0.2) : NeonTheme.bgCardLight,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, color: isSelected ? NeonTheme.neonGreen : NeonTheme.textSecondary, size: 18.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  if (city != null)
                    Text(
                      city,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: NeonTheme.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: NeonTheme.neonGreen, size: 20.sp),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(_StatData stat) {
    return PremiumStatCard(
      title: stat.label,
      value: stat.value,
      icon: stat.icon,
      accentColor: stat.color,
      subtitle: stat.subtitle,
    );
  }
  
}

class LocationStats {
  final String locationId;
  final String locationName;
  final int totalMembers;
  final int activeMembers;
  final int todayAttendance;
  final double monthlyRevenue;
  final int totalStaff;
  final int newEnquiries;
  final int pendingFollowups;
  final int expiringMemberships;

  LocationStats({
    required this.locationId,
    required this.locationName,
    required this.totalMembers,
    required this.activeMembers,
    required this.todayAttendance,
    required this.monthlyRevenue,
    required this.totalStaff,
    required this.newEnquiries,
    required this.pendingFollowups,
    required this.expiringMemberships,
  });
}

class ActivityItem {
  final String text;
  final String time;

  ActivityItem({required this.text, required this.time});
}

class _StatData {
  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  _StatData(this.label, this.value, this.subtitle, this.icon, this.color);
}

