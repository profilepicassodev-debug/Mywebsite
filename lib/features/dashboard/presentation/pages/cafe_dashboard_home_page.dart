import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/utils/realtime_refresh_mixin.dart';

class CafeDashboardHomePage extends StatefulWidget {
  const CafeDashboardHomePage({super.key});

  @override
  State<CafeDashboardHomePage> createState() => _CafeDashboardHomePageState();
}

class _CafeDashboardHomePageState extends State<CafeDashboardHomePage> 
    with SingleTickerProviderStateMixin, RealtimeRefreshMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  
  bool _loading = true;
  int _totalOrders = 0;
  int _servedOrders = 0;
  int _pendingOrders = 0;
  double _revenue = 0;
  List<Map<String, dynamic>> _pendingOrdersList = [];
  
  // Notification state
  final RxList<dynamic> _notifications = <dynamic>[].obs;
  final RxInt _unreadNotifications = 0.obs;
  Timer? _notificationRefreshTimer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
    startAutoRefresh();
    _fetchNotifications();
    _startNotificationPolling();
  }
  
  @override
  void dispose() {
    _notificationRefreshTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }
  
  void _startNotificationPolling() {
    _notificationRefreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _fetchNotifications();
    });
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
      debugPrint('Error fetching notifications: $e');
    }
  }
  
  Future<void> _markNotificationAsRead(String id) async {
    try {
      await api.notificationsApi.markAsRead(id);
      final index = _notifications.indexWhere((n) => (n['id'] ?? n['_id']) == id);
      if (index != -1) {
        _notifications[index] = {
          ..._notifications[index],
          'read': true,
          'read_at': DateTime.now().toIso8601String(),
        };
        _unreadNotifications.value = _notifications.where((n) => n['read'] != true && (n['read_at'] == null || n['read_at'] == '')).length;
      }
      await _fetchNotifications();
    } catch (e) {
      Get.snackbar('Error', 'Failed to mark notification as read');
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
              child: Text('Cancel', style: TextStyle(color: NeonTheme.textSecondary)),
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

    final isRead = notification['read'] == true || (notification['read_at'] != null && notification['read_at'].toString().isNotEmpty);
    if (!isRead) {
      await _markNotificationAsRead(notificationId.toString());
    }

    final actionUrl = notification['action_url'] ?? notification['actionUrl'];
    if (actionUrl != null && actionUrl.toString().isNotEmpty) {
      Get.back();
      String route = actionUrl.toString();
      
      if (route.contains('orders') || route.contains('order')) {
        Get.toNamed(AppRoutes.cafeOrders);
      } else if (route.contains('menu')) {
        Get.toNamed(AppRoutes.cafeMenu);
      } else if (route.contains('stock')) {
        Get.toNamed(AppRoutes.cafeStock);
      } else {
        debugPrint('Unknown notification route: $route');
      }
    } else {
      Get.back();
    }
  }
  
  void _showNotificationsSheet() {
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
                  color: NeonTheme.neonPurple,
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
                                  : NeonTheme.neonPurple.withOpacity(0.3),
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
                                      ? NeonTheme.neonPurple.withOpacity(0.1)
                                      : NeonTheme.neonPurple.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.notifications_rounded,
                                  color: NeonTheme.neonPurple,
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
                                    color: NeonTheme.neonPurple,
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
  
  @override
  Future<void> fetchData() async {
    return _fetchStats(silent: true);
  }

  Future<void> _fetchStats({bool silent = false}) async {
    if (!mounted) return;
    if (!silent) {
      setState(() => _loading = true);
    }
    
    setState(() {
      _totalOrders = 0;
      _servedOrders = 0;
      _pendingOrders = 0;
      _revenue = 0.0;
    });
    
    try {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      
      final results = await Future.wait([
        api.cafeApi.getOrders(params: {}).catchError((e) {
          print('⚠️ Orders API error: $e');
          return <dynamic>[];
        }),
        api.cafeApi.getStock().catchError((e) {
          print('⚠️ Stock API error: $e');
          return <dynamic>[];
        }),
      ]);

      List<dynamic> ordersList = [];
      if (results[0] is List) {
        ordersList = results[0];
      } else if (results[0] is Map) {
        final resultMap = results[0] as Map<String, dynamic>;
        final data = resultMap['data'];
        if (data is List) {
          ordersList = data;
        } else if (data is Map && data['data'] is List) {
          ordersList = data['data'];
        }
      }
      
      int total = 0;
      int served = 0;
      int pending = 0;
      double rev = 0.0;
      
      for (var order in ordersList) {
        if (order is Map) {
          final orderDate = order['created_at'] ?? order['date'] ?? order['order_date'] ?? '';
          if (orderDate.toString().contains(todayStr)) {
            total++;
            final status = (order['status'] ?? '').toString().toLowerCase();
            if (status == 'served' || status == 'completed') {
              served++;
            } else if (status == 'pending') {
              pending++;
            }
            final amount = order['total'] ?? order['amount'] ?? order['total_amount'] ?? 0;
            rev += amount is int ? amount.toDouble() : (amount is double ? amount : 0.0);
          }
        }
      }

      List<dynamic> stockList = [];
      if (results[1] is List) {
        stockList = results[1];
      } else if (results[1] is Map) {
        final resultMap = results[1] as Map<String, dynamic>;
        final data = resultMap['data'];
        if (data is List) {
          stockList = data;
        } else if (data is Map && data['data'] is List) {
          stockList = data['data'];
        }
      }
      
      int lowStockCount = 0;
      for (var item in stockList) {
        if (item is Map) {
          final quantity = item['quantity'] ?? 0;
          final reorderLevel = item['reorder_level'] ?? item['reorderLevel'] ?? 0;
          if (quantity <= reorderLevel) {
            lowStockCount++;
          }
        }
      }

      // Get pending orders for the list
      final pendingOrdersList = ordersList.where((order) {
        if (order is Map) {
          final status = (order['status'] ?? '').toString().toLowerCase();
          return status == 'pending';
        }
        return false;
      }).map((order) {
        if (order is Map) {
          return Map<String, dynamic>.from(order);
        }
        return <String, dynamic>{};
      }).where((order) => order.isNotEmpty).toList();
      
      // Sort by creation time (newest first) and limit to 10
      pendingOrdersList.sort((a, b) {
        final timeA = a['created_at'] ?? a['order_time'] ?? a['date'] ?? '';
        final timeB = b['created_at'] ?? b['order_time'] ?? b['date'] ?? '';
        try {
          final dateA = DateTime.parse(timeA.toString());
          final dateB = DateTime.parse(timeB.toString());
          return dateB.compareTo(dateA);
        } catch (e) {
          return 0;
        }
      });

      setState(() {
        _totalOrders = total;
        _servedOrders = served;
        _pendingOrders = pending;
        _revenue = rev;
        _pendingOrdersList = pendingOrdersList.take(10).toList();
      });
    } catch (e, stackTrace) {
      print('❌ Error fetching cafe stats: $e');
      if (mounted && !silent) {
        Get.snackbar(
          'Error',
          'Failed to load dashboard data',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.error.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      }
    } finally {
      if (mounted && !silent) {
        setState(() => _loading = false);
      }
    }
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return PremiumStatCard(
      title: title,
      value: value,
      icon: icon,
      accentColor: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser;

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child            : RefreshIndicator(
                onRefresh: () => _fetchStats(silent: false),
                color: NeonTheme.neonPurple,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Aesthetic Header - Full Width (Member Design System Style)
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.neonPurple.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.local_cafe_rounded,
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
                                'CAFÉ DASHBOARD',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                user?.name ?? 'Café Staff',
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        // Notification Bell - Dynamic
                        Obx(() => GestureDetector(
                          onTap: () {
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
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PremiumSectionHeader(
                          title: 'Today\'s Overview',
                          subtitle: 'Cafe operations summary',
                        ),
                        SizedBox(height: 12.h),
                        _loading
                            ? Padding(
                                padding: EdgeInsets.symmetric(vertical: 40.h),
                                child: Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple)),
                              )
                            : Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: _buildStatCard(title: 'Orders', value: '$_totalOrders', icon: Icons.receipt_long_rounded, color: NeonTheme.neonPurple)),
                                      SizedBox(width: 12.w),
                                      Expanded(child: _buildStatCard(title: 'Served', value: '$_servedOrders', icon: Icons.check_circle_rounded, color: NeonTheme.neonGreen)),
                                    ],
                                  ),
                                  SizedBox(height: 12.h),
                                  Row(
                                    children: [
                                      Expanded(child: _buildStatCard(title: 'Pending', value: '$_pendingOrders', icon: Icons.pending_rounded, color: NeonTheme.neonYellow)),
                                      SizedBox(width: 12.w),
                                      Expanded(child: _buildStatCard(title: 'Revenue', value: '₹${(_revenue / 1000).toStringAsFixed(1)}K', icon: Icons.currency_rupee_rounded, color: NeonTheme.neonBlue)),
                                    ],
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ),
                ),
                // Pending Orders Section
                if (_pendingOrdersList.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PremiumSectionHeader(
                            title: 'Pending Orders',
                            subtitle: '${_pendingOrdersList.length} order${_pendingOrdersList.length != 1 ? 's' : ''} awaiting action',
                          ),
                          SizedBox(height: 12.h),
                          ..._pendingOrdersList.map((order) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: _buildPendingOrderCard(order),
                            );
                          }).toList(),
                          SizedBox(height: 12.h),
                          Center(
                            child: TextButton.icon(
                              onPressed: () => Get.toNamed(AppRoutes.cafeOrders),
                              icon: Icon(Icons.arrow_forward_rounded, size: 16.sp, color: NeonTheme.neonPurple),
                              label: Text(
                                'View All Orders',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: NeonTheme.neonPurple,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                SliverToBoxAdapter(child: SizedBox(height: 32.h)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPendingOrderCard(Map<String, dynamic> order) {
    final memberName = order['member_name'] ?? order['memberName'] ?? 'N/A';
    final memberMobile = order['member_mobile'] ?? order['memberMobile'] ?? '';
    final orderType = (order['order_type'] ?? order['orderType'] ?? 'dine_in').toString().toLowerCase();
    final total = order['total'] ?? order['total_amount'] ?? 0.0;
    final totalValue = total is int ? total.toDouble() : (total is double ? total : 0.0);
    final orderId = order['id']?.toString() ?? order['_id']?.toString() ?? 'N/A';
    final orderNumber = order['order_number'] ?? order['orderNumber'] ?? 'ORD-$orderId';
    final items = order['items'] ?? [];
    final orderTime = order['created_at'] ?? order['order_time'] ?? order['orderTime'] ?? '';

    // Get first few items for display
    String itemsPreview = '';
    if (items is List && items.isNotEmpty) {
      final itemNames = items.take(3).map((item) {
        if (item is Map) {
          return '${item['quantity'] ?? 1}x ${item['name'] ?? 'Item'}';
        }
        return 'Item';
      }).join(', ');
      itemsPreview = itemNames;
      if (items.length > 3) {
        itemsPreview += ' +${items.length - 3} more';
      }
    } else {
      itemsPreview = 'No items';
    }

    return PremiumCard(
      borderRadius: 16.0,
      accentColor: NeonTheme.neonYellow,
      padding: EdgeInsets.all(16.w),
      onTap: () => Get.toNamed(AppRoutes.cafeOrders),
      child: Row(
        children: [
          // Order Icon
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: NeonTheme.neonYellow.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              color: NeonTheme.neonYellow,
              size: 24.sp,
            ),
          ),
          SizedBox(width: 12.w),
          // Order Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        orderNumber,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: orderType == 'take_away'
                            ? NeonTheme.neonGreen.withOpacity(0.2)
                            : NeonTheme.neonBlue.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Icon(
                        orderType == 'take_away' ? Icons.takeout_dining_rounded : Icons.local_dining_rounded,
                        size: 14.sp,
                        color: orderType == 'take_away' ? NeonTheme.neonGreen : NeonTheme.neonBlue,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Icon(Icons.person_rounded, size: 12.sp, color: NeonTheme.textSecondary),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        memberName,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: NeonTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  itemsPreview,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: NeonTheme.textTertiary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          // Price and Action
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${totalValue.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                  color: NeonTheme.neonYellow,
                ),
              ),
              SizedBox(height: 8.h),
              ElevatedButton(
                onPressed: () => _updateOrderStatus(orderId, 'preparing'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: NeonTheme.neonBlue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  minimumSize: Size(0, 0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_cafe_rounded, size: 14.sp),
                    SizedBox(width: 4.w),
                    Text(
                      'Start',
                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _updateOrderStatus(String orderId, String status) async {
    try {
      await api.cafeApi.updateOrder(orderId, {'status': status});
      Get.snackbar(
        'Success',
        'Order status updated',
        snackPosition: SnackPosition.TOP,
        backgroundColor: NeonTheme.neonGreen,
        colorText: Colors.white,
      );
      _fetchStats(); // Refresh the dashboard
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update order status: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: NeonTheme.error,
        colorText: Colors.white,
      );
    }
  }

}