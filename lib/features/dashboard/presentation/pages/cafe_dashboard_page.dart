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

class CafeDashboardPage extends StatefulWidget {
  const CafeDashboardPage({super.key});

  @override
  State<CafeDashboardPage> createState() => _CafeDashboardPageState();
}

class _CafeDashboardPageState extends State<CafeDashboardPage> 
    with SingleTickerProviderStateMixin, RealtimeRefreshMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  
  bool _loading = true;
  int _totalOrders = 0;
  int _servedOrders = 0;
  int _pendingOrders = 0;
  double _revenue = 0;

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

  Future<void> _fetchStats() async {
    if (!mounted) return;
    setState(() => _loading = true);
    
    // Reset stats
    setState(() {
      _totalOrders = 0;
      _servedOrders = 0;
      _pendingOrders = 0;
      _revenue = 0.0;
    });
    
    try {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      
      // Fetch orders and stock in parallel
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

      // Parse orders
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
      
      // Filter today's orders and calculate stats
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

      // Parse stock for low stock count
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

      setState(() {
        _totalOrders = total;
        _servedOrders = served;
        _pendingOrders = pending;
        _revenue = rev;
      });
      
      print('✅ Cafe dashboard stats loaded successfully');
    } catch (e, stackTrace) {
      print('❌ Error fetching cafe stats: $e');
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
  void dispose() {
    _animController.dispose();
    super.dispose();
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
              return Icon(Icons.fitness_center, color: NeonTheme.neonPurple, size: 32.sp);
            },
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TheXL Gym', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(user?.name ?? 'Café Staff', style: TextStyle(fontSize: 12.sp, color: Colors.white.withOpacity(0.7))),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Get.dialog(AlertDialog(
                backgroundColor: NeonTheme.bgCard,
                title: Text('Logout', style: TextStyle(color: Colors.white)),
                content: Text('Are you sure you want to logout?', style: TextStyle(color: NeonTheme.textSecondary)),
                actions: [
                  TextButton(onPressed: () => Get.back(), child: Text('Cancel', style: TextStyle(color: NeonTheme.textSecondary))),
                  TextButton(onPressed: () { Get.back(); authController.logout(); }, child: Text('Logout', style: TextStyle(color: NeonTheme.error))),
                ],
              ));
            },
            icon: Icon(Icons.logout_rounded, color: NeonTheme.error, size: 24.sp),
            tooltip: 'Logout',
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: RefreshIndicator(
            onRefresh: _fetchStats,
            color: NeonTheme.neonPurple,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
              SliverToBoxAdapter(
                child: Container(
                  margin: EdgeInsets.all(16.w),
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [NeonTheme.neonPurple, NeonTheme.neonPurple.withOpacity(0.8)]),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: Icon(Icons.local_cafe_rounded, size: 28.sp, color: NeonTheme.neonPurple),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Café Dashboard',
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              user?.name ?? 'Café Staff',
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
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
                                    SizedBox(width: 10.w),
                                    Expanded(child: _buildStatCard(title: 'Served', value: '$_servedOrders', icon: Icons.check_circle_rounded, color: NeonTheme.neonGreen)),
                                  ],
                                ),
                                SizedBox(height: 10.h),
                                Row(
                                  children: [
                                    Expanded(child: _buildStatCard(title: 'Pending', value: '$_pendingOrders', icon: Icons.pending_rounded, color: NeonTheme.neonYellow)),
                                    SizedBox(width: 10.w),
                                    Expanded(child: _buildStatCard(title: 'Revenue', value: '₹${(_revenue / 1000).toStringAsFixed(1)}K', icon: Icons.currency_rupee_rounded, color: NeonTheme.neonBlue)),
                                  ],
                                ),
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
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 10.h,
                        childAspectRatio: 3.0,
                        children: [
                          _buildActionCard('Manage Orders', Icons.receipt_long_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.cafeOrders)),
                          _buildActionCard('Menu Management', Icons.restaurant_menu_rounded, NeonTheme.neonYellow, () => Get.toNamed(AppRoutes.cafeMenu)),
                          _buildActionCard('Stock Management', Icons.inventory_rounded, NeonTheme.neonPurple, () => Get.toNamed(AppRoutes.cafeStock)),
                          _buildActionCard('Monthly Audit', Icons.assessment_rounded, NeonTheme.neonGreen, () => Get.toNamed(AppRoutes.cafeMonthlyAudit)),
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
                        title: 'Pending Orders',
                        subtitle: 'Orders awaiting service',
                      ),
                      SizedBox(height: 12.h),
                      _buildOrderCard('Protein Bowl', 'John Doe', '10:30 AM', NeonTheme.neonPurple),
                      SizedBox(height: 10.h),
                      _buildOrderCard('Green Smoothie', 'Sarah Wilson', '11:00 AM', NeonTheme.neonGreen),
                      SizedBox(height: 10.h),
                      _buildOrderCard('Quinoa Salad', 'Mike Johnson', '11:15 AM', NeonTheme.neonBlue),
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

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return PremiumListCard(
      title: title,
      leadingIcon: icon,
      accentColor: color,
      onTap: onTap,
      padding: EdgeInsets.all(NeonTheme.spacingMD),
    );
  }

  Widget _buildOrderCard(String item, String member, String time, Color color) {
    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: item,
        subtitle: '$member • $time',
        trailing: 'Pending',
        leadingIcon: Icons.restaurant_rounded,
        accentColor: color,
        padding: EdgeInsets.all(NeonTheme.spacingLG),
      ),
    );
  }
}
