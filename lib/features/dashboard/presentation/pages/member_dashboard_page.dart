import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../member/presentation/pages/my_attendance_page.dart';
import '../../../member/presentation/pages/my_workouts_page.dart';
import '../../../member/presentation/pages/my_membership_page.dart';
import '../../../member/presentation/pages/my_diet_plans_page.dart';
import '../../../member/presentation/pages/my_bookings_page.dart';
import '../../../member/presentation/pages/member_store_page.dart';
import '../../../member/presentation/pages/member_cafe_page.dart';
import '../../../profile/presentation/pages/profile_page.dart' show ProfilePage;
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../../core/widgets/premium_card.dart';

class MemberDashboardPage extends StatefulWidget {
  const MemberDashboardPage({super.key});

  @override
  State<MemberDashboardPage> createState() => _MemberDashboardPageState();
}

class _MemberDashboardPageState extends State<MemberDashboardPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: IndexedStack(
        index: _getStackIndex(_currentIndex),
        children: [
          DashboardHomePage(),
          MyBookingsPage(),
          MemberStorePage(),
          MemberCafePage(),
          MyDietPlansPage(),
          ProfilePage(),
          SettingsPage(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05), width: 1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.home_rounded, 'Home', 0),
                _buildNavItem(Icons.calendar_today_rounded, 'Booking', 1),
                _buildNavItem(Icons.shopping_bag_rounded, 'Store', 2),
                _buildNavItem(Icons.restaurant_rounded, 'Cafe', 3),
                _buildNavItem(Icons.restaurant_menu_rounded, 'Diet', 4),
                _buildNavItem(Icons.settings_rounded, 'Settings', 5),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int _getStackIndex(int navIndex) {
    // Map navigation index to stack index
    // Navigation: Stack
    // 0: Home -> 0
    // 1: Booking -> 1
    // 2: Store -> 2
    // 3: Cafe -> 3
    // 4: Diet -> 4
    // 5: Settings -> 6 (SettingsPage is at index 6, ProfilePage at 5 is not in nav)
    if (navIndex <= 4) return navIndex;
    if (navIndex == 5) return 6; // Settings -> SettingsPage
    return 0; // Default to home
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _currentIndex = index);
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: isSelected ? NeonTheme.neonGreen.withOpacity(0.2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                  border: isSelected 
                      ? Border.all(color: NeonTheme.neonGreen.withOpacity(0.5), width: 1)
                      : null,
                ),
                child: Icon(
                  icon,
                  color: isSelected ? NeonTheme.neonGreen : NeonTheme.textTertiary,
                  size: 22.sp,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                label,
                style: NeonTheme.labelSmall.copyWith(
                  fontSize: 10.sp,
                  color: isSelected ? NeonTheme.neonGreen : NeonTheme.textTertiary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBannerCard(Map<String, dynamic> banner) {
    return GestureDetector(
      onTap: () {
        if (banner['action'] == 'shop') {
          Get.toNamed(AppRoutes.memberStore);
        } else if (banner['action'] == 'book') {
          Get.toNamed(AppRoutes.memberBookings);
        } else {
          Get.snackbar('Info', 'Event details coming soon');
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Image
              Image.asset(
                banner['image'] ?? 'assets/images/gym-workout-1100x733.jpg',
                fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: NeonTheme.bgCard,
                    child: Icon(Icons.image_not_supported, 
                      size: 48.sp, color: NeonTheme.textTertiary),
                  );
                },
              ),
              // Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.black.withOpacity(0.4),
                    ],
                  ),
                ),
              ),
              // Content
              Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.min,
          children: [
                    // Offer Badge
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [NeonTheme.neonGreen, NeonTheme.neonYellow],
                        ),
                        borderRadius: BorderRadius.circular(100.r),
                        boxShadow: [
                          BoxShadow(
                            color: NeonTheme.neonGreen.withOpacity(0.5),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        banner['offer'] ?? 'Special Offer',
                        style: NeonTheme.labelMedium.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Spacer(),
                    // Title and Description
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            banner['title'] ?? 'Special Offer',
                            style: NeonTheme.headlineMedium.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.2,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.5),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            banner['description'] ?? 'Check out our latest offers',
                            style: NeonTheme.bodyMedium.copyWith(
                              fontSize: 13.sp,
                              color: Colors.white.withOpacity(0.9),
                              height: 1.3,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.5),
                                  blurRadius: 6,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============ DASHBOARD HOME PAGE ============
class DashboardHomePage extends StatefulWidget {
  const DashboardHomePage({super.key});

  @override
  State<DashboardHomePage> createState() => _DashboardHomePageState();
}

class _DashboardHomePageState extends State<DashboardHomePage> with SingleTickerProviderStateMixin {
  final RxMap<String, dynamic> _stats = <String, dynamic>{}.obs;
  final RxList<dynamic> _recentBookings = <dynamic>[].obs;
  final RxList<dynamic> _upcomingWorkouts = <dynamic>[].obs;
  final RxList<dynamic> _weeklyProgress = <dynamic>[].obs;
  final RxMap<String, dynamic> _monthlyStats = <String, dynamic>{}.obs;
  final RxList<dynamic> _notifications = <dynamic>[].obs;
  final RxList<dynamic> _videos = <dynamic>[].obs;
  final RxInt _unreadNotifications = 0.obs;
  final RxBool _isLoading = true.obs;
  late AnimationController _animationController;
  final PageController _bannerController = PageController();
  int _currentBannerIndex = 0;
  Timer? _bannerTimer;
  Timer? _notificationRefreshTimer;
  
  // Banner data
  final List<Map<String, dynamic>> _banners = [
    {
      'id': '1',
      'title': 'Premium Supplements',
      'description': 'Get 30% OFF on all protein supplements',
      'offer': '30% OFF',
      'image': 'assets/images/man-training-gym.jpg',
      'action': 'shop',
    },
    {
      'id': '2',
      'title': 'New Year Special',
      'description': 'Join our fitness challenge and win exciting prizes',
      'offer': 'Challenge',
      'image': 'assets/images/full-body-image-sporty-brunette-female-doing-squats-with-barbell-gym-club.jpg',
      'action': 'event',
    },
    {
      'id': '3',
      'title': 'Gym Merchandise',
      'description': 'Shop premium gym wear and accessories',
      'offer': 'New Collection',
      'image': 'assets/images/man-exercising-with-kettlebell-full-shot.jpg',
      'action': 'shop',
    },
    {
      'id': '4',
      'title': 'Personal Training',
      'description': 'Book your first PT session and get 20% discount',
      'offer': '20% OFF',
      'image': 'assets/images/man-training-gym-side-view.jpg',
      'action': 'book',
    },
  ];
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fetchDashboardData();
    _startBannerTimer();
    _startNotificationPolling();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _bannerController.dispose();
    _bannerTimer?.cancel();
    _notificationRefreshTimer?.cancel();
    super.dispose();
  }

  void _startBannerTimer() {
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_bannerController.hasClients) {
        _currentBannerIndex = (_currentBannerIndex + 1) % _banners.length;
        _bannerController.animateToPage(
          _currentBannerIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _startNotificationPolling() {
    // Poll for new notifications every 30 seconds
    _notificationRefreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _fetchNotifications();
    });
  }

  Future<void> _fetchDashboardData() async {
    _isLoading.value = true;
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      
      if (memberId == null) {
        Get.snackbar('Error', 'Member ID not found');
        return;
      }

      // Fetch notifications (filtered by user_id automatically via backend auth)
      try {
        final notificationsResponse = await api.notificationsApi.getAll(
          params: {'limit': '50'},
        );
        List<dynamic> notificationsList = [];
        if (notificationsResponse is List) {
          notificationsList = notificationsResponse;
        } else if (notificationsResponse is Map) {
          final data = (notificationsResponse as Map)['data'];
          if (data is List) {
            notificationsList = data;
          }
        }
        _notifications.value = notificationsList;
        _unreadNotifications.value = notificationsList.where((n) => n['read'] != true && (n['read_at'] == null || n['read_at'] == '')).length;
      } catch (e) {
        _notifications.value = [];
        _unreadNotifications.value = 0;
      }

      // Fetch stats from API
      List<dynamic> attendanceList = [];
      try {
        final attendanceResponse = await api.attendanceApi.getAll(
          params: {'member_id': memberId, 'limit': '100'},
        );
        if (attendanceResponse is List) {
          attendanceList = (attendanceResponse as List).map((e) => e as Map<String, dynamic>).toList();
        } else if (attendanceResponse is Map) {
          final data = (attendanceResponse as Map<String, dynamic>)['data'];
          if (data != null && data is List) {
            attendanceList = (data as List).map((e) => e as Map<String, dynamic>).toList();
          }
        }
        
        // Calculate stats
        final now = DateTime.now();
        final thisMonthCount = attendanceList.where((a) {
          final date = a['check_in_time'] ?? a['created_at'];
          if (date == null) return false;
          try {
            final checkInDate = DateTime.parse(date.toString());
            return checkInDate.year == now.year && checkInDate.month == now.month;
          } catch (e) {
            return false;
          }
        }).length;

        _stats.value = {
          'total_workouts': _upcomingWorkouts.length,
          'days_active': thisMonthCount,
          'progress': 85.0,
        };
      } catch (e) {
        attendanceList = [];
        _stats.value = {
          'total_workouts': 0,
          'days_active': 0,
          'progress': 0.0,
        };
      }

      // Fetch recent bookings
      try {
        final bookingsResponse = await api.frontDeskApi.getBookings(
          params: {'member_id': memberId, 'limit': '5', 'status': 'upcoming'},
        );
        List<dynamic> bookingsList = [];
        if (bookingsResponse is List) {
          bookingsList = (bookingsResponse as List).map((e) => e as Map<String, dynamic>).toList();
        } else if (bookingsResponse is Map) {
          final data = (bookingsResponse as Map<String, dynamic>)['data'];
          if (data != null && data is List) {
            bookingsList = (data as List).map((e) => e as Map<String, dynamic>).toList();
          }
        }
        _recentBookings.value = bookingsList;
      } catch (e) {
        _recentBookings.value = [];
      }

      // Fetch upcoming workouts
      try {
        final workoutsResponse = await api.frontDeskApi.getWorkoutCards(
          params: {'member_id': memberId, 'status': 'active'},
        );
        List<dynamic> workoutsList = [];
        if (workoutsResponse is List) {
          workoutsList = (workoutsResponse as List).map((e) => e as Map<String, dynamic>).toList();
        } else if (workoutsResponse is Map) {
          final data = (workoutsResponse as Map<String, dynamic>)['data'];
          if (data != null && data is List) {
            workoutsList = (data as List).map((e) => e as Map<String, dynamic>).toList();
          }
        }
        _upcomingWorkouts.value = workoutsList.take(3).toList();
        
        // Calculate total sessions used
        int totalSessionsUsed = 0;
        int totalSessions = 0;
        for (var workout in workoutsList) {
          totalSessionsUsed += (workout['sessions_used'] ?? 0) as int;
          totalSessions += (workout['total_sessions'] ?? 0) as int;
        }
        final overallProgress = totalSessions > 0 ? (totalSessionsUsed / totalSessions * 100) : 0.0;
        
        // Update stats with workout count and progress
        _stats.value = {
          ..._stats,
          'total_workouts': workoutsList.length,
          'progress': overallProgress,
        };
      } catch (e) {
        _upcomingWorkouts.value = [];
      }

      // Fetch weekly progress (last 7 days attendance)
      try {
        final now = DateTime.now();
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        final weekEnd = weekStart.add(const Duration(days: 6));
        
        final weeklyAttendance = attendanceList.where((a) {
          final date = a['check_in_time'] ?? a['created_at'];
          if (date == null) return false;
          try {
            final checkInDate = DateTime.parse(date.toString());
            return checkInDate.isAfter(weekStart.subtract(const Duration(days: 1))) &&
                   checkInDate.isBefore(weekEnd.add(const Duration(days: 1)));
          } catch (e) {
            return false;
          }
        }).toList();
        
        // Build weekly progress data
        List<Map<String, dynamic>> weeklyData = [];
        for (int i = 0; i < 7; i++) {
          final day = weekStart.add(Duration(days: i));
          final dayAttendance = weeklyAttendance.where((a) {
            final date = a['check_in_time'] ?? a['created_at'];
            if (date == null) return false;
            try {
              final checkInDate = DateTime.parse(date.toString());
              return checkInDate.year == day.year &&
                     checkInDate.month == day.month &&
                     checkInDate.day == day.day;
            } catch (e) {
              return false;
            }
          }).toList();
          
          weeklyData.add({
            'day': DateFormat('E').format(day).toUpperCase(),
            'date': day.day,
            'hasActivity': dayAttendance.isNotEmpty,
            'count': dayAttendance.length,
            'progress': dayAttendance.isNotEmpty ? 1.0 : 0.0,
          });
        }
        _weeklyProgress.value = weeklyData;
      } catch (e) {
        _weeklyProgress.value = [];
      }

      // Calculate monthly stats
      try {
        final now = DateTime.now();
        final monthStart = DateTime(now.year, now.month, 1);
        final monthAttendance = attendanceList.where((a) {
          final date = a['check_in_time'] ?? a['created_at'];
          if (date == null) return false;
          try {
            final checkInDate = DateTime.parse(date.toString());
            return checkInDate.isAfter(monthStart.subtract(const Duration(days: 1)));
          } catch (e) {
            return false;
          }
        }).toList();
        
        // Estimate calories and workout time from attendance
        final estimatedCalories = monthAttendance.length * 300; // Rough estimate
        final estimatedMinutes = monthAttendance.length * 60; // Rough estimate
        
        _monthlyStats.value = {
          'workouts': monthAttendance.length,
          'calories': estimatedCalories,
          'minutes': estimatedMinutes,
        };
      } catch (e) {
        _monthlyStats.value = {
          'workouts': 0,
          'calories': 0,
          'minutes': 0,
        };
      }

      // Fetch videos (placeholder - you can add actual video API later)
      _videos.value = [
        {'id': '1', 'title': 'HIIT Cardio Blast', 'duration': '25:00', 'thumbnail': 'assets/images/man-training-gym.jpg'},
        {'id': '2', 'title': 'Strength Training Basics', 'duration': '45:00', 'thumbnail': 'assets/images/man-exercising-with-kettlebell-full-shot.jpg'},
        {'id': '3', 'title': 'Yoga Flow', 'duration': '30:00', 'thumbnail': 'assets/images/woman-jumping-with-rope-gym.jpg'},
      ];
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch dashboard data: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _markNotificationAsRead(String id) async {
    try {
      await api.notificationsApi.markAsRead(id);
      // Update local notification state immediately
      final index = _notifications.indexWhere((n) => (n['id'] ?? n['_id']) == id);
      if (index != -1) {
        _notifications[index] = {
          ..._notifications[index],
          'read': true,
          'read_at': DateTime.now().toIso8601String(),
        };
        _unreadNotifications.value = _notifications.where((n) => n['read'] != true && (n['read_at'] == null || n['read_at'] == '')).length;
      }
      // Refresh to get latest data
      await _fetchNotifications();
    } catch (e) {
      Get.snackbar('Error', 'Failed to mark notification as read');
    }
  }

  Future<void> _fetchNotifications() async {
    try {
      final notificationsResponse = await api.notificationsApi.getAll(
        params: {'limit': '50'},
      );
      List<dynamic> notificationsList = [];
      if (notificationsResponse is List) {
        notificationsList = notificationsResponse;
      } else if (notificationsResponse is Map) {
        final data = (notificationsResponse as Map)['data'];
        if (data is List) {
          notificationsList = data;
        }
      }
      _notifications.value = notificationsList;
      _unreadNotifications.value = notificationsList.where((n) => n['read'] != true && (n['read_at'] == null || n['read_at'] == '')).length;
    } catch (e) {
      // Silently fail to avoid interrupting user experience
      debugPrint('Error fetching notifications: $e');
    }
  }

  Future<void> _clearAllNotifications() async {
    try {
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          backgroundColor: NeonTheme.bgCard,
          title: Text(
            'Clear All Notifications',
            style: NeonTheme.titleLarge.copyWith(
              color: NeonTheme.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'Are you sure you want to clear all notifications? This action cannot be undone.',
            style: NeonTheme.bodyMedium.copyWith(
              color: NeonTheme.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: Text(
                'Cancel',
                style: TextStyle(color: NeonTheme.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: NeonTheme.neonRed,
                foregroundColor: Colors.white,
              ),
              child: Text(
                'Clear All',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await api.notificationsApi.clearAll();
        _notifications.value = [];
        _unreadNotifications.value = 0;
        Get.snackbar(
          'Success',
          'All notifications cleared',
          backgroundColor: NeonTheme.neonGreen,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to clear notifications: $e');
    }
  }

  void _handleNotificationTap(Map<String, dynamic> notification) async {
    final notificationId = notification['id'] ?? notification['_id'];
    if (notificationId == null) return;

    // Mark as read if not already read
    final isRead = notification['read'] == true || (notification['read_at'] != null && notification['read_at'].toString().isNotEmpty);
    if (!isRead) {
      await _markNotificationAsRead(notificationId.toString());
    }

    // Navigate based on action_url
    final actionUrl = notification['action_url'] ?? notification['actionUrl'];
    if (actionUrl != null && actionUrl.toString().isNotEmpty) {
      // Close notification sheet first
      Get.back();
      
      // Handle member-specific routes
      String route = actionUrl.toString();
      
      // Map backend action URLs to app routes
      if (route.startsWith('/member/')) {
        // Direct member route
        Get.toNamed(route);
      } else if (route.startsWith('/cafe') || route.contains('cafe')) {
        // Cafe-related notifications
        Get.toNamed(AppRoutes.memberCafe);
      } else if (route.startsWith('/bookings') || route.contains('booking')) {
        // Booking-related notifications
        Get.toNamed(AppRoutes.memberBookings);
        
        // If there's a booking ID in related_entity_id, navigate to detail
        final relatedEntityId = notification['related_entity_id'] ?? notification['relatedEntityId'];
        if (relatedEntityId != null && relatedEntityId.toString().isNotEmpty) {
          // Small delay to ensure bookings page is loaded
          await Future.delayed(const Duration(milliseconds: 300));
          Get.toNamed(AppRoutes.memberBookingDetail, arguments: {'id': relatedEntityId});
        }
      } else if (route.startsWith('/payments') || route.contains('payment')) {
        // Payment-related notifications
        Get.toNamed(AppRoutes.memberBilling);
        
        // If there's a payment ID in related_entity_id, navigate to detail
        final relatedEntityId = notification['related_entity_id'] ?? notification['relatedEntityId'];
        if (relatedEntityId != null && relatedEntityId.toString().isNotEmpty) {
          await Future.delayed(const Duration(milliseconds: 300));
          Get.toNamed(AppRoutes.memberPaymentDetail, arguments: {'id': relatedEntityId});
        }
      } else if (route.startsWith('/diet') || route.contains('diet') || route.contains('nutrition')) {
        // Diet plan notifications
        Get.toNamed(AppRoutes.memberDietPlans);
      } else if (route.startsWith('/workout') || route.contains('workout')) {
        // Workout-related notifications
        Get.toNamed(AppRoutes.memberWorkouts);
      } else {
        // Default: stay on dashboard or navigate to home
        debugPrint('Unknown notification route: $route');
      }
    } else {
      // No action URL, just close the sheet
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser;
    
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _fetchDashboardData,
        color: NeonTheme.neonGreen,
        backgroundColor: NeonTheme.bgCard,
        child: CustomScrollView(
      physics: const BouncingScrollPhysics(),
          slivers: [
            // Header Section
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                    // Greeting
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                              Text(
                                DateFormat('EEEE, dd MMMM').format(DateTime.now()),
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: NeonTheme.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                'Hello, ${user?.name?.split(' ').first ?? 'Member'} 👋',
                                style: NeonTheme.headlineMedium.copyWith(
                                  fontSize: 26.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Notification Badge - Dynamic
                        Obx(() => GestureDetector(
                          onTap: () {
                            // Show notifications sheet
                            _showNotificationsSheet();
                          },
                          child: Stack(
                            children: [
                              Container(
                                padding: EdgeInsets.all(12.w),
                                decoration: BoxDecoration(
                                  color: NeonTheme.bgCard,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                                ),
                                child: Icon(
                                  Icons.notifications_outlined,
                                  color: NeonTheme.textPrimary,
                                  size: 24.sp,
                                ),
                              ),
                              if (_unreadNotifications.value > 0)
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    padding: EdgeInsets.all(4.w),
                                    decoration: BoxDecoration(
                                      color: NeonTheme.neonPink,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: NeonTheme.bgCard, width: 2),
                                    ),
                                    child: Text(
                                      _unreadNotifications.value > 99 ? '99+' : '${_unreadNotifications.value}',
                                      style: TextStyle(
                                        fontSize: 8.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        )),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Banner Carousel - Moved above stat cards
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Highlights & Offers',
                      style: NeonTheme.headlineSmall.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    SizedBox(
                      height: 180.h,
                      child: Stack(
                        children: [
                          PageView.builder(
                            controller: _bannerController,
                            onPageChanged: (index) {
                              setState(() {
                                _currentBannerIndex = index;
                              });
                            },
                            itemCount: _banners.length,
                            itemBuilder: (context, index) {
                              final banner = _banners[index];
                              return _buildBannerCard(banner);
                            },
                          ),
                          // Page Indicators
                          Positioned(
                            bottom: 12.h,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                _banners.length,
                                (index) => Container(
                                  width: _currentBannerIndex == index ? 24.w : 8.w,
                                  height: 8.h,
                                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                                  decoration: BoxDecoration(
                                    color: _currentBannerIndex == index
                                        ? NeonTheme.neonGreen
                                        : Colors.white.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                ),
                              ),
                          ),
                        ),
                      ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Current Programs Section - Moved below carousel
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                          'Current',
                          style: NeonTheme.bodySmall.copyWith(
                            fontSize: 12.sp,
                            color: NeonTheme.textSecondary,
                          ),
                            ),
                            SizedBox(height: 4.h),
                        Obx(() => Text(
                          '${_upcomingWorkouts.length} active program${_upcomingWorkouts.length != 1 ? 's' : ''}',
                          style: NeonTheme.headlineSmall.copyWith(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        )),
                      ],
                    ),
                    Row(
                      children: [
                        Container(
                          width: 32.w,
                          height: 32.w,
                          decoration: BoxDecoration(
                            color: NeonTheme.neonPurple.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.sports_gymnastics, 
                            color: NeonTheme.neonPurple, size: 18.sp),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          width: 32.w,
                          height: 32.w,
                          decoration: BoxDecoration(
                            color: NeonTheme.neonGreen.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.directions_run_rounded,
                            color: NeonTheme.neonGreen, size: 18.sp),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          width: 32.w,
                          height: 32.w,
                          decoration: BoxDecoration(
                            color: NeonTheme.neonPink.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.local_fire_department_rounded,
                            color: NeonTheme.neonPink, size: 18.sp),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Monthly Progress Circles - Animated
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                child: Obx(() {
                  final workouts = _monthlyStats['workouts'] ?? 0;
                  final calories = _monthlyStats['calories'] ?? 0;
                  final minutes = _monthlyStats['minutes'] ?? 0;
                  final progress = (_stats['progress'] ?? 0) as num;
                  
                  // Calculate progress percentages (normalize to 0-1)
                  final workoutsProgress = workouts > 0 ? (workouts / 30).clamp(0.0, 1.0) : 0.0;
                  final caloriesProgress = calories > 0 ? (calories / 20000).clamp(0.0, 1.0) : 0.0;
                  final overallProgress = (progress / 100).clamp(0.0, 1.0);
                  
                  return Row(
                    children: [
                      Expanded(
                        child: _buildAnimatedProgressCircle(
                          icon: Icons.sports_gymnastics,
                          value: '$workouts',
                          label: 'Workouts',
                          progress: workoutsProgress,
                          color: NeonTheme.neonPink,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: _buildAnimatedProgressCircle(
                          icon: Icons.local_fire_department_rounded,
                          value: calories >= 1000 ? '${(calories / 1000).toStringAsFixed(1)}k' : '$calories',
                          label: 'Calories',
                          progress: caloriesProgress,
                          color: NeonTheme.neonOrange,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: _buildAnimatedProgressCircle(
                          icon: Icons.timer_rounded,
                          value: minutes >= 60 ? '${(minutes / 60).toStringAsFixed(1)}h' : '${minutes}m',
                          label: 'Workout Time',
                          progress: overallProgress,
                          color: NeonTheme.neonGreen,
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
            
            // Weekly Progress Section - Enhanced
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Weekly Progress',
                          style: NeonTheme.headlineSmall.copyWith(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        Obx(() {
                          if (_weeklyProgress.isEmpty) return const SizedBox.shrink();
                          final weekStart = DateTime.now().subtract(Duration(days: DateTime.now().weekday - 1));
                          final weekEnd = weekStart.add(const Duration(days: 6));
                          return Text(
                            '${DateFormat('dd MMM').format(weekStart)} - ${DateFormat('dd MMM').format(weekEnd)}',
                            style: NeonTheme.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          );
                        }),
                      ],
                    ),
            SizedBox(height: 16.h),
                    Obx(() => _buildEnhancedWeeklyProgress()),
                  ],
                ),
              ),
            ),
            
            // SPIVI Section
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SPIVI',
                      style: NeonTheme.headlineSmall.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    GestureDetector(
                      onTap: () => Get.toNamed(AppRoutes.memberSpiviDetail),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20.r),
                            boxShadow: [
                              BoxShadow(
                              color: NeonTheme.neonGreen.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 2,
                                offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: PremiumCard(
                          padding: EdgeInsets.zero,
                          accentColor: NeonTheme.neonGreen,
                          enableGlow: true,
                          borderRadius: 20,
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(20.r),
                                child: Image.asset(
                                  'assets/images/adult-athlete-active-athletic-aerobics.jpg',
                                  width: double.infinity,
                                  height: 200.h,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 200.h,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            NeonTheme.neonGreen.withOpacity(0.2),
                                            NeonTheme.neonBlue.withOpacity(0.2),
                                          ],
                                        ),
                                      ),
                                      child: Icon(Icons.directions_bike_rounded, size: 64.sp, color: NeonTheme.neonGreen),
                                    );
                                  },
                                ),
                              ),
                              Container(
                                height: 200.h,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Padding(
                                  padding: EdgeInsets.all(20.w),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(8.w),
                                            decoration: BoxDecoration(
                                              color: NeonTheme.neonGreen.withOpacity(0.3),
                                              borderRadius: BorderRadius.circular(8.r),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: NeonTheme.neonGreen.withOpacity(0.5),
                                                  blurRadius: 8,
                                                  spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Icon(
                                              Icons.directions_bike_rounded,
                                              color: NeonTheme.neonGreen,
                            size: 24.sp,
                          ),
                                          ),
                                          SizedBox(width: 12.w),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'INDOOR CYCLING',
                                                  style: NeonTheme.headlineSmall.copyWith(
                                                    fontSize: 18.sp,
                                                    fontWeight: FontWeight.w900,
                                                    color: Colors.white,
                                                    shadows: [
                                                      Shadow(
                                                        color: Colors.black.withOpacity(0.5),
                                                        blurRadius: 4,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(height: 4.h),
                                                Text(
                                                  'Track your cycling performance',
                                                  style: NeonTheme.bodySmall.copyWith(
                                                    fontSize: 12.sp,
                                                    color: Colors.white.withOpacity(0.9),
                                                  ),
                    ),
                  ],
                ),
              ),
                                        ],
                                      ),
                                      SizedBox(height: 16.h),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _buildSpiviMetricCard('553', 'Total Points', Icons.emoji_events_rounded),
                                          ),
                                          SizedBox(width: 12.w),
                                          Expanded(
                                            child: _buildSpiviMetricCard('159', 'Max Power', Icons.bolt_rounded),
                                          ),
                                          SizedBox(width: 12.w),
                                          Expanded(
                                            child: _buildSpiviMetricCard('13.9', 'Distance', Icons.straighten_rounded),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Programs Section
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Current Programs',
                          style: NeonTheme.headlineSmall.copyWith(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        TextButton(
                          onPressed: () => Get.toNamed(AppRoutes.memberWorkouts),
                          child: Text(
                            'View All',
                            style: NeonTheme.labelMedium.copyWith(
                              fontSize: 14.sp,
                              color: NeonTheme.neonGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
            SizedBox(height: 16.h),
                    Obx(() {
                      if (_upcomingWorkouts.isEmpty) {
                        return Container(
                          padding: EdgeInsets.all(40.w),
                          decoration: NeonTheme.modernCard(),
                          child: Column(
                            children: [
                              Icon(Icons.sports_gymnastics,
                                size: 48.sp, color: NeonTheme.textTertiary),
                              SizedBox(height: 16.h),
                              Text(
                                'No active programs',
                                style: NeonTheme.bodyMedium.copyWith(
                                  fontSize: 14.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                            ],
      ),
    );
  }
                      return Column(
                        children: _upcomingWorkouts.map((workout) => 
                          Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: _buildProgramCard(workout),
                          ),
                        ).toList(),
                      );
                    }),
                  ],
                ),
              ),
            ),
            
            // Video Gallery Section
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 32.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
      children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Video Gallery',
                          style: NeonTheme.headlineSmall.copyWith(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Get.snackbar('Info', 'Video gallery coming soon');
                          },
                          child: Text(
                            'View All',
                            style: NeonTheme.labelMedium.copyWith(
                              fontSize: 14.sp,
                              color: NeonTheme.neonGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Obx(() {
                      if (_videos.isEmpty) {
                        return Container(
                          padding: EdgeInsets.all(40.w),
                          decoration: NeonTheme.modernCard(),
                          child: Column(
                            children: [
                              Icon(Icons.video_library_outlined,
                                size: 48.sp, color: NeonTheme.textTertiary),
                              SizedBox(height: 16.h),
                              Text(
                                'No videos available',
                                style: NeonTheme.bodyMedium.copyWith(
                                  fontSize: 14.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                            ],
      ),
    );
  }
                      return SizedBox(
                        height: 220.h,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _videos.length,
                          itemBuilder: (context, index) {
                            final video = _videos[index];
                            return Container(
                              width: 160.w,
                              height: 220.h,
                              margin: EdgeInsets.only(right: 12.w),
                              decoration: NeonTheme.modernCard(
                                borderRadius: 16,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Fixed height image container
                                  Container(
                                    height: 120.h,
                                    width: double.infinity,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
                                      child: Image.asset(
                                        video['thumbnail'] ?? 'assets/images/gym-workout-1100x733.jpg',
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: 120.h,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            height: 120.h,
                                            color: NeonTheme.bgCardLight,
                                            child: Icon(Icons.video_library, 
                                              size: 40.sp, color: NeonTheme.textTertiary),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  // Fixed height text container
                                  Container(
                                    height: 100.h,
                                    padding: EdgeInsets.all(12.w),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            video['title'] ?? 'Workout Video',
                                            style: NeonTheme.titleMedium.copyWith(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w600,
                                              height: 1.3,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Text(
                                          video['duration'] ?? '0:00',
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
                            );
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            
            // Quick Actions - Moved to bottom
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 32.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
      children: [
                    Text(
                      'Quick Actions',
                      style: NeonTheme.headlineSmall.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: _buildEnhancedQuickActionCard(
                            'Check In',
                            Icons.login_rounded,
          NeonTheme.neonGreen,
                            () => Get.toNamed(AppRoutes.memberAttendance),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildEnhancedQuickActionCard(
                            'Book Session',
                            Icons.calendar_today_rounded,
                            NeonTheme.neonBlue,
          () => Get.toNamed(AppRoutes.memberBookings),
        ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(
                          child: _buildEnhancedQuickActionCard(
                            'My Workouts',
                            Icons.sports_gymnastics,
                            NeonTheme.neonPurple,
                            () => Get.toNamed(AppRoutes.memberWorkouts),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpiviMetricCard(String value, String label, IconData icon) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Icon(icon, color: NeonTheme.neonGreen, size: 20.sp),
          SizedBox(height: 8.h),
          Text(
            value,
            style: NeonTheme.titleMedium.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: NeonTheme.bodySmall.copyWith(
              fontSize: 10.sp,
              color: Colors.white.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedProgressCircle({
    required IconData icon,
    required String value,
    required String label,
    required double progress,
    required Color color,
  }) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return GestureDetector(
          onTapDown: (_) => _animationController.forward(),
          onTapUp: (_) => _animationController.reverse(),
          onTapCancel: () => _animationController.reverse(),
          child: Transform.scale(
            scale: 1.0 + (_animationController.value * 0.1),
            child: Container(
              padding: EdgeInsets.all(20.w),
              decoration: NeonTheme.modernCard(
      accentColor: color,
      enableGlow: true,
                borderRadius: 20,
              ),
      child: Column(
                mainAxisSize: MainAxisSize.min,
        children: [
                  SizedBox(
                    width: 80.w,
                    height: 80.w,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 8,
                          backgroundColor: color.withOpacity(0.1),
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        ),
          Container(
                          width: 60.w,
                          height: 60.w,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, color: color, size: 28.sp),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    value,
                    style: NeonTheme.headlineMedium.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
              color: color,
                      height: 1.2,
            ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
          ),
                  SizedBox(height: 4.h),
          Text(
                    label,
                    style: NeonTheme.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: NeonTheme.textSecondary,
                      height: 1.3,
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
      },
    );
  }

  Widget _buildEnhancedQuickActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: NeonTheme.modernCard(
          accentColor: color,
          borderRadius: 16,
        ),
        child: Row(
      children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: color, size: 24.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: NeonTheme.titleMedium.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedWeeklyProgress() {
    if (_weeklyProgress.isEmpty) {
      return Container(
        padding: EdgeInsets.all(20.w),
        decoration: NeonTheme.modernCard(),
        child: Center(
          child: Text(
            'No activity this week',
            style: NeonTheme.bodyMedium.copyWith(
              fontSize: 14.sp,
              color: NeonTheme.textSecondary,
            ),
          ),
        ),
      );
    }
    
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: NeonTheme.modernCard(),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _weeklyProgress.map((day) {
              final hasActivity = day['hasActivity'] == true;
              final count = day['count'] ?? 0;
              final isToday = day['date'] == DateTime.now().day;
              final progress = (day['progress'] ?? 0.0) as double;
              
              return Expanded(
                child: Column(
                  children: [
                    // Activity rings
                    SizedBox(
                      width: 56.w,
                      height: 56.w,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer ring
                          SizedBox(
                            width: 56.w,
                            height: 56.w,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 5,
                              backgroundColor: NeonTheme.textTertiary.withOpacity(0.1),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                hasActivity ? NeonTheme.neonGreen : NeonTheme.textTertiary.withOpacity(0.3),
                              ),
                            ),
                          ),
                          // Inner circle
                          Container(
                            width: 44.w,
                            height: 44.w,
                            decoration: BoxDecoration(
                              color: hasActivity 
                                  ? NeonTheme.neonGreen.withOpacity(0.2)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: hasActivity
                                  ? Text(
                                      '$count',
                                      style: NeonTheme.labelMedium.copyWith(
                                        fontSize: 14.sp,
                                        color: NeonTheme.neonGreen,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    )
                                  : Text(
                                      '-',
                                      style: NeonTheme.labelMedium.copyWith(
                                        fontSize: 14.sp,
                                        color: NeonTheme.textTertiary,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
        ),
        SizedBox(height: 12.h),
                    // Day label
                    Text(
                      day['day'] ?? '',
                      style: NeonTheme.labelSmall.copyWith(
                        fontSize: 11.sp,
                        color: isToday ? NeonTheme.neonYellow : NeonTheme.textSecondary,
                        fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                        height: 1.2,
                      ),
                    ),
                    // Today indicator
                    if (isToday)
                      Container(
                        margin: EdgeInsets.only(top: 4.h),
                        width: 4.w,
                        height: 4.w,
                        decoration: BoxDecoration(
                          color: NeonTheme.neonYellow,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 16.h),
          // Summary
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: NeonTheme.bgCardLight,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildWeeklyStat('Total Days', '${_weeklyProgress.where((d) => d['hasActivity'] == true).length}/7', NeonTheme.neonGreen),
                Container(width: 1, height: 20.h, color: Colors.white.withOpacity(0.1)),
                _buildWeeklyStat('This Week', '${_weeklyProgress.fold<int>(0, (sum, d) => sum + ((d['count'] ?? 0) as int))} workouts', NeonTheme.neonYellow),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: NeonTheme.titleMedium.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w800,
            color: color,
            height: 1.2,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: NeonTheme.bodySmall.copyWith(
            fontSize: 11.sp,
            color: NeonTheme.textSecondary,
            height: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildProgramCard(dynamic program) {
    final name = program['card_name'] ?? program['name'] ?? program['title'] ?? 'Training Program';
    final difficulty = program['difficulty'] ?? 'Beginner';
    final description = program['description'] ?? 'Build strength and improve fitness';
    final sessionsUsed = (program['sessions_used'] ?? 0) as num;
    final totalSessions = (program['total_sessions'] ?? 0) as num;
    final progress = totalSessions > 0 ? (sessionsUsed.toDouble() / totalSessions.toDouble()) : 0.0;
    
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.memberWorkoutCardDetail, arguments: program),
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              NeonTheme.bgCard,
              NeonTheme.bgCardLight,
            ],
          ),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: NeonTheme.textTertiary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  child: Text(
                    'Difficulty: $difficulty',
                    style: NeonTheme.labelSmall.copyWith(
                      fontSize: 10.sp,
                      color: NeonTheme.textSecondary,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(
                    color: NeonTheme.neonGreen.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: NeonTheme.neonGreen.withOpacity(0.5),
                      width: 2,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: NeonTheme.neonGreen,
                    size: 18.sp,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Text(
              name,
              style: NeonTheme.headlineSmall.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 8.h),
            Text(
              description,
              style: NeonTheme.bodyMedium.copyWith(
                fontSize: 13.sp,
                color: NeonTheme.textSecondary,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Get.toNamed(AppRoutes.memberWorkoutCardDetail, arguments: program),
                    icon: Icon(Icons.play_arrow_rounded, size: 18.sp),
                    label: Text('Continue', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: NeonTheme.textTertiary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  child: Text(
                    '$sessionsUsed / $totalSessions',
                    style: NeonTheme.labelSmall.copyWith(
                      fontSize: 11.sp,
                      color: NeonTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerCard(Map<String, dynamic> banner) {
    return GestureDetector(
      onTap: () {
        if (banner['action'] == 'shop') {
          Get.toNamed(AppRoutes.memberStore);
        } else if (banner['action'] == 'book') {
          Get.toNamed(AppRoutes.memberBookings);
        } else {
          Get.snackbar('Info', 'Event details coming soon');
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Image
              Image.asset(
                banner['image'] ?? 'assets/images/gym-workout-1100x733.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: NeonTheme.bgCard,
                    child: Icon(Icons.image_not_supported, 
                      size: 48.sp, color: NeonTheme.textTertiary),
                  );
                },
              ),
              // Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.black.withOpacity(0.4),
                    ],
                  ),
                ),
              ),
              // Content
              Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Offer Badge
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [NeonTheme.neonGreen, NeonTheme.neonYellow],
                        ),
                        borderRadius: BorderRadius.circular(100.r),
                        boxShadow: [
                          BoxShadow(
                            color: NeonTheme.neonGreen.withOpacity(0.5),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        banner['offer'] ?? 'Special Offer',
                        style: NeonTheme.labelMedium.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Spacer(),
                    // Title and Description
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            banner['title'] ?? 'Special Offer',
                            style: NeonTheme.headlineMedium.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.2,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.5),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            banner['description'] ?? 'Check out our latest offers',
                            style: NeonTheme.bodyMedium.copyWith(
                              fontSize: 13.sp,
                              color: Colors.white.withOpacity(0.9),
                              height: 1.4,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.5),
                                  blurRadius: 6,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotificationsSheet() {
    // Refresh notifications when sheet is opened
    _fetchNotifications();
    
    Get.bottomSheet(
      Container(
        height: Get.height * 0.7,
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.1))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Notifications',
                    style: NeonTheme.headlineSmall.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Obx(() => _notifications.isNotEmpty
                          ? TextButton.icon(
                              onPressed: _clearAllNotifications,
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 18.sp,
                                color: NeonTheme.neonRed,
                              ),
                              label: Text(
                                'Clear All',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: NeonTheme.neonRed,
                                ),
                              ),
                            )
                          : const SizedBox.shrink()),
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: Icon(Icons.close_rounded, color: NeonTheme.textPrimary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                if (_notifications.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_none_rounded, 
                          size: 64.sp, color: NeonTheme.textTertiary),
                        SizedBox(height: 16.h),
                        Text(
                          'No notifications',
                          style: NeonTheme.bodyMedium.copyWith(
                            fontSize: 16.sp,
                            color: NeonTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _fetchNotifications,
                  color: NeonTheme.neonGreen,
                  child: ListView.builder(
                    padding: EdgeInsets.all(20.w),
                    itemCount: _notifications.length,
                    itemBuilder: (context, index) {
                      final notification = _notifications[index];
                      final isRead = notification['read'] == true || 
                                   (notification['read_at'] != null && 
                                    notification['read_at'].toString().isNotEmpty);
                      return InkWell(
                        onTap: () => _handleNotificationTap(notification),
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          margin: EdgeInsets.only(bottom: 12.h),
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: isRead ? NeonTheme.bgCardLight : NeonTheme.bgCard,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: isRead 
                                  ? Colors.white.withOpacity(0.05)
                                  : NeonTheme.neonGreen.withOpacity(0.3),
                              width: isRead ? 1 : 2,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(
                                  color: isRead 
                                      ? NeonTheme.neonGreen.withOpacity(0.1)
                                      : NeonTheme.neonGreen.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.notifications_rounded,
                                  color: NeonTheme.neonGreen,
                                  size: 20.sp,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      notification['title'] ?? 'Notification',
                                      style: NeonTheme.titleMedium.copyWith(
                                        fontSize: 14.sp,
                                        fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
                                        height: 1.3,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      notification['body'] ?? notification['message'] ?? '',
                                      style: NeonTheme.bodySmall.copyWith(
                                        fontSize: 12.sp,
                                        color: NeonTheme.textSecondary,
                                        height: 1.4,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (notification['created_at'] != null) ...[
                                      SizedBox(height: 6.h),
                                      Text(
                                        _formatNotificationTime(notification['created_at']),
                                        style: NeonTheme.labelSmall.copyWith(
                                          fontSize: 10.sp,
                                          color: NeonTheme.textTertiary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (!isRead)
                                Container(
                                  width: 8.w,
                                  height: 8.w,
                                  decoration: BoxDecoration(
                                    color: NeonTheme.neonGreen,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  String _formatNotificationTime(String? timeString) {
    if (timeString == null || timeString.isEmpty) return '';
    try {
      final time = DateTime.parse(timeString);
      final now = DateTime.now();
      final difference = now.difference(time);
      
      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return DateFormat('MMM dd, yyyy').format(time);
      }
    } catch (e) {
      return '';
    }
  }
}
