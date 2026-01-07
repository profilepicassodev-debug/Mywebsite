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

class NutritionistDashboardPage extends StatefulWidget {
  const NutritionistDashboardPage({super.key});

  @override
  State<NutritionistDashboardPage> createState() => _NutritionistDashboardPageState();
}

class _NutritionistDashboardPageState extends State<NutritionistDashboardPage> 
    with SingleTickerProviderStateMixin, RealtimeRefreshMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  
  // Stats
  bool _loading = true;
  int _assignedMembers = 0;
  int _todayAppointments = 0;
  int _pendingMembers = 0;
  int _activePlans = 0;
  int _lowStockItems = 0;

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
    
    // Reset stats
    setState(() {
      _assignedMembers = 0;
      _todayAppointments = 0;
      _pendingMembers = 0;
      _activePlans = 0;
      _lowStockItems = 0;
    });
    
    try {
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      
      // Fetch all data in parallel
      final results = await Future.wait([
        api.nutritionistApi.getAppointments().catchError((e) {
          print('⚠️ Appointments API error: $e');
          return <dynamic>[];
        }),
        api.nutritionistApi.getPendingMembers().catchError((e) {
          print('⚠️ Pending members API error: $e');
          return <dynamic>[];
        }),
        api.nutritionistApi.getNutritionPlans().catchError((e) {
          print('⚠️ Nutrition plans API error: $e');
          return <dynamic>[];
        }),
        api.nutritionistApi.getSupplements().catchError((e) {
          print('⚠️ Supplements API error: $e');
          return <dynamic>[];
        }),
      ]);

      // Parse appointments
      List<dynamic> appointmentsList = [];
      if (results[0] is List) {
        appointmentsList = results[0];
      } else if (results[0] is Map) {
        final resultMap = results[0] as Map<String, dynamic>;
        final data = resultMap['data'];
        if (data is List) {
          appointmentsList = data;
        } else if (data is Map && (data as Map)['data'] is List) {
          appointmentsList = (data as Map)['data'];
        }
      }
      
      int todayAppts = 0;
      for (var appointment in appointmentsList) {
        if (appointment is Map) {
          final apptDate = appointment['date'] ?? appointment['appointment_date'] ?? appointment['created_at'] ?? '';
          if (apptDate.toString().contains(todayStr)) {
            todayAppts++;
          }
        }
      }

      // Parse pending members
      List<dynamic> pendingList = [];
      if (results[1] is List) {
        pendingList = results[1];
      } else if (results[1] is Map) {
        final resultMap = results[1] as Map<String, dynamic>;
        final data = resultMap['data'];
        if (data is List) {
          pendingList = data;
        } else if (data is Map && (data as Map)['data'] is List) {
          pendingList = (data as Map)['data'];
        }
      }

      // Parse nutrition plans
      List<dynamic> plansList = [];
      if (results[2] is List) {
        plansList = results[2];
      } else if (results[2] is Map) {
        final resultMap = results[2] as Map<String, dynamic>;
        final data = resultMap['data'];
        if (data is List) {
          plansList = data;
        } else if (data is Map && (data as Map)['data'] is List) {
          plansList = (data as Map)['data'];
        }
      }
      
      int activeCount = 0;
      for (var plan in plansList) {
        if (plan is Map) {
          final status = (plan['status'] ?? 'active').toString().toLowerCase();
          if (status == 'active' || status == 'approved') {
            activeCount++;
          }
        }
      }

      // Parse supplements for low stock
      List<dynamic> supplementsList = [];
      if (results[3] is List) {
        supplementsList = results[3];
      } else if (results[3] is Map) {
        final resultMap = results[3] as Map<String, dynamic>;
        final data = resultMap['data'];
        if (data is List) {
          supplementsList = data;
        } else if (data is Map && (data as Map)['data'] is List) {
          supplementsList = (data as Map)['data'];
        }
      }
      
      int lowStockCount = 0;
      for (var supplement in supplementsList) {
        if (supplement is Map) {
          final quantity = supplement['quantity'] ?? 0;
          final reorderLevel = supplement['reorder_level'] ?? supplement['reorderLevel'] ?? 0;
          if (quantity <= reorderLevel) {
            lowStockCount++;
          }
        }
      }
      
      setState(() {
        _assignedMembers = appointmentsList.length;
        _todayAppointments = todayAppts;
        _pendingMembers = pendingList.length;
        _activePlans = activeCount;
        _lowStockItems = lowStockCount;
      });
      
      print('✅ Nutritionist dashboard stats loaded successfully');
    } catch (e, stackTrace) {
      print('❌ Error fetching nutritionist stats: $e');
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
              return Icon(Icons.fitness_center, color: NeonTheme.neonGreen, size: 32.sp);
            },
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TheXL Gym', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(user?.name ?? 'Nutritionist', style: TextStyle(fontSize: 12.sp, color: Colors.white.withOpacity(0.7))),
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
          SizedBox(width: NeonTheme.spacingSM),
        ],
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: RefreshIndicator(
            onRefresh: _fetchStats,
            color: NeonTheme.neonGreen,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
              SliverToBoxAdapter(
                child: Container(
                  margin: EdgeInsets.all(NeonTheme.spacingLG),
                  padding: EdgeInsets.all(NeonTheme.spacingXL),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [NeonTheme.neonGreen, NeonTheme.neonGreen.withOpacity(0.8)]),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: Icon(Icons.restaurant_menu_rounded, size: 28.sp, color: NeonTheme.neonGreen),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Nutritionist Dashboard',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              user?.name ?? 'Nutritionist',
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
                        title: 'My Stats',
                        subtitle: 'Nutrition overview',
                      ),
                      SizedBox(height: NeonTheme.spacingMD),
                      _loading
                          ? Padding(
                              padding: EdgeInsets.symmetric(vertical: NeonTheme.spacing4XL),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: NeonTheme.neonGreen,
                                ),
                              ),
                            )
                          : Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildStatCard(
                                        title: 'Assigned Members',
                                        value: '$_assignedMembers',
                                        icon: Icons.people_rounded,
                                        color: NeonTheme.neonYellow,
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Expanded(
                                      child: _buildStatCard(
                                        title: 'Active Plans',
                                        value: '$_activePlans',
                                        icon: Icons.restaurant_menu_rounded,
                                        color: NeonTheme.neonGreen,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: NeonTheme.spacingMD),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildStatCard(
                                        title: 'Today\'s Appointments',
                                        value: '$_todayAppointments',
                                        icon: Icons.calendar_today_rounded,
                                        color: NeonTheme.neonBlue,
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Expanded(
                                      child: _buildStatCard(
                                        title: 'Pending Members',
                                        value: '$_pendingMembers',
                                        icon: Icons.pending_rounded,
                                        color: NeonTheme.neonRed,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildStatCard(
                                        title: 'Low Stock Items',
                                        value: '$_lowStockItems',
                                        icon: Icons.inventory_2_rounded,
                                        color: NeonTheme.error,
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Expanded(
                                      child: Container(), // Empty space for alignment
                                    ),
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
                      SizedBox(height: NeonTheme.spacingMD),
                      Column(
                        children: [
                          _buildQuickAction('BC Reports', Icons.description_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.nutritionistBCReports)),
                          SizedBox(height: NeonTheme.spacingMD),
                          _buildQuickAction('InBody BC Measurements', Icons.monitor_weight_rounded, NeonTheme.neonGreen, () => Get.toNamed(AppRoutes.adminInBody)),
                          SizedBox(height: NeonTheme.spacingMD),
                          _buildQuickAction('Pending Members', Icons.people_rounded, NeonTheme.neonYellow, () => Get.toNamed(AppRoutes.nutritionistPendingMembers)),
                          SizedBox(height: NeonTheme.spacingMD),
                          _buildQuickAction('Appointments', Icons.calendar_today_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.nutritionistAppointments)),
                          SizedBox(height: NeonTheme.spacingMD),
                          _buildQuickAction('BC Counselling', Icons.chat_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.nutritionistBCCounselling)),
                          SizedBox(height: NeonTheme.spacingMD),
                          _buildQuickAction('Supplements', Icons.inventory_2_rounded, NeonTheme.neonGreen, () => Get.toNamed(AppRoutes.nutritionistSupplements)),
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
                      Text(
                        'Recent Consultations',
                        style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                      SizedBox(height: NeonTheme.spacingMD),
                      _buildConsultationCard('Sarah Wilson', 'Weight Loss Plan', 'Updated today', NeonTheme.neonGreen),
                      SizedBox(height: NeonTheme.spacingMD),
                      _buildConsultationCard('John Doe', 'Muscle Gain Diet', 'Updated yesterday', NeonTheme.neonBlue),
                      SizedBox(height: NeonTheme.spacingMD),
                      _buildConsultationCard('Emily Brown', 'Balanced Nutrition', '2 days ago', NeonTheme.neonYellow),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(height: NeonTheme.spacing5XL)), // Added bottom padding
              ],
            ),
          ),
        ),
      ),
    );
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

  Widget _buildQuickAction(String title, IconData icon, Color color, VoidCallback onTap) {
    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: title,
        leadingIcon: icon,
        accentColor: color,
        onTap: onTap,
        padding: EdgeInsets.all(NeonTheme.spacingLG),
      ),
    );
  }


  Widget _buildConsultationCard(String name, String plan, String time, Color color) {
    return PremiumCard(
      padding: EdgeInsets.all(NeonTheme.spacingLG),
      margin: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      accentColor: color,
      child: Padding(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: NeonTheme.titleMedium.copyWith(color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  time,
                  style: NeonTheme.bodySmall.copyWith(color: NeonTheme.textTertiary),
                ),
              ],
            ),
            SizedBox(height: NeonTheme.spacingXS),
            Text(
              plan,
              style: NeonTheme.bodyMedium.copyWith(color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
