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

class AccountantDashboardPage extends StatefulWidget {
  const AccountantDashboardPage({super.key});

  @override
  State<AccountantDashboardPage> createState() => _AccountantDashboardPageState();
}

class _AccountantDashboardPageState extends State<AccountantDashboardPage> 
    with SingleTickerProviderStateMixin, RealtimeRefreshMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  
  bool _loading = true;
  double _monthlyRevenue = 0;
  double _monthlyExpenses = 0;
  int _pendingPayments = 0;
  double _cashBalance = 0;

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
      _monthlyRevenue = 0.0;
      _monthlyExpenses = 0.0;
      _pendingPayments = 0;
      _cashBalance = 0.0;
    });
    
    try {
      final now = DateTime.now();
      final firstDayOfMonth = DateTime(now.year, now.month, 1);
      final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
      
      final [paymentsRes, expensesRes, cashRes] = await Future.wait([
        api.paymentsApi.getAll(params: {
          'month': now.month.toString(),
          'year': now.year.toString(),
        }).catchError((e) {
          print('⚠️ Payments API error: $e');
          return <dynamic>[];
        }),
        api.accountantApi.getExpenses(params: {
          'month': now.month.toString(),
          'year': now.year.toString(),
        }).catchError((e) {
          print('⚠️ Expenses API error: $e');
          return <dynamic>[];
        }),
        api.accountantApi.getCashHandover().catchError((e) {
          print('⚠️ Cash handover API error: $e');
          return <dynamic>[];
        }),
      ]);

      // Parse payments
      List<dynamic> paymentsList = [];
      if (paymentsRes is List) {
        paymentsList = paymentsRes;
      } else if (paymentsRes is Map) {
        final paymentsMap = paymentsRes as Map<String, dynamic>;
        final data = paymentsMap['data'];
        if (data is List) {
          paymentsList = data;
        } else if (data is Map && data['data'] is List) {
          paymentsList = data['data'];
        }
      }
      
      // Filter for current month and calculate revenue
      double revenue = 0.0;
      int pendingCount = 0;
      for (var payment in paymentsList) {
        if (payment is Map) {
          final paymentDate = payment['created_at'] ?? payment['date'] ?? payment['payment_date'];
          if (paymentDate != null) {
            try {
              final date = DateTime.parse(paymentDate.toString());
              if (date.isAfter(firstDayOfMonth.subtract(const Duration(days: 1)))) {
                final status = (payment['status'] ?? '').toString().toLowerCase();
                final amount = payment['amount'] ?? payment['total_amount'] ?? 0.0;
                if (status == 'completed' || status == 'success') {
                  revenue += amount is int ? amount.toDouble() : (amount is double ? amount : 0.0);
                } else if (status == 'pending' || status == 'pending_payment') {
                  pendingCount++;
                }
              }
            } catch (e) {
              // Skip invalid dates
            }
          }
        }
      }

      // Parse expenses
      List<dynamic> expensesList = [];
      if (expensesRes is List) {
        expensesList = expensesRes;
      } else if (expensesRes is Map) {
        final expensesMap = expensesRes as Map<String, dynamic>;
        final data = expensesMap['data'];
        if (data is List) {
          expensesList = data;
        } else if (data is Map && data['data'] is List) {
          expensesList = data['data'];
        }
      }
      
      double expenses = 0.0;
      for (var expense in expensesList) {
        if (expense is Map) {
          final expenseDate = expense['created_at'] ?? expense['date'] ?? expense['expense_date'];
          if (expenseDate != null) {
            try {
              final date = DateTime.parse(expenseDate.toString());
              if (date.isAfter(firstDayOfMonth.subtract(const Duration(days: 1)))) {
                final amount = expense['amount'] ?? 0.0;
                expenses += amount is int ? amount.toDouble() : (amount is double ? amount : 0.0);
              }
            } catch (e) {
              // Skip invalid dates
            }
          }
        }
      }

      // Parse cash handover
      List<dynamic> cashList = [];
      if (cashRes is List) {
        cashList = cashRes;
      } else if (cashRes is Map) {
        final cashMap = cashRes as Map<String, dynamic>;
        final data = cashMap['data'];
        if (data is List) {
          cashList = data;
        } else if (data is Map && data['data'] is List) {
          cashList = data['data'];
        }
      }

      // Use existing revenue and expenses variables calculated above
      // Remove duplicate declarations
      int pending = pendingCount;
      double cash = cashList.fold(0.0, (sum, c) => sum + ((c['amount'] ?? 0) as num).toDouble());

      setState(() {
        _monthlyRevenue = revenue;
        _monthlyExpenses = expenses;
        _pendingPayments = pending;
        _cashBalance = cash;
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching accountant stats: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Some data may not be available. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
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
            Text(user?.name ?? 'Accountant', style: TextStyle(fontSize: 12.sp, color: Colors.white.withOpacity(0.7))),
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
            color: NeonTheme.neonBlue,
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
                        title: 'Financial Overview',
                        subtitle: 'Monthly financial summary',
                      ),
                      SizedBox(height: 16.h),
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
                                    Expanded(child: _buildStatCard('Monthly Revenue', '₹${_monthlyRevenue.toStringAsFixed(0)}', Icons.trending_up_rounded, NeonTheme.neonGreen)),
                                    SizedBox(width: 12.w),
                                    Expanded(child: _buildStatCard('Monthly Expenses', '₹${_monthlyExpenses.toStringAsFixed(0)}', Icons.trending_down_rounded, NeonTheme.error)),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                                Row(
                                  children: [
                                    Expanded(child: _buildStatCard('Pending Payments', '$_pendingPayments', Icons.pending_rounded, NeonTheme.warning)),
                                    SizedBox(width: 12.w),
                                    Expanded(child: _buildStatCard('Cash Balance', '₹${_cashBalance.toStringAsFixed(0)}', Icons.account_balance_rounded, NeonTheme.neonBlue)),
                                  ],
                                ),
                              ],
                            ),
                      SizedBox(height: 24.h),
                      PremiumSectionHeader(
                        title: 'Quick Actions',
                        subtitle: 'Navigate to key features',
                      ),
                      SizedBox(height: 16.h),
                      Column(
                        children: [
                          _buildQuickAction('PT Sessions', Icons.fitness_center_rounded, NeonTheme.neonPurple, () => Get.toNamed(AppRoutes.accountantPTSessions)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('Staff Attendance', Icons.person_add_alt_1_rounded, NeonTheme.neonYellow, () => Get.toNamed(AppRoutes.accountantStaffAttendance)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('Appointment Letters', Icons.description_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.accountantAppointmentLetters)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('Leaves', Icons.calendar_today_rounded, NeonTheme.neonGreen, () => Get.toNamed(AppRoutes.accountantLeaves)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('Gym Checklist', Icons.checklist_rounded, NeonTheme.info, () => Get.toNamed(AppRoutes.accountantGymChecklist)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('Gym Stock', Icons.inventory_rounded, NeonTheme.neonOrange, () => Get.toNamed(AppRoutes.accountantGymStock)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('Gym Expenses', Icons.receipt_long_rounded, NeonTheme.error, () => Get.toNamed(AppRoutes.accountantGymExpenses)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('PT Slot Sheet', Icons.calendar_today_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.accountantPTSlotSheet)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('Cash Handover', Icons.handshake_rounded, NeonTheme.neonGreen, () => Get.toNamed(AppRoutes.accountantCashHandover)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('Monthly Sales', Icons.trending_up_rounded, NeonTheme.neonYellow, () => Get.toNamed(AppRoutes.accountantMonthlySales)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('Sales Tracking', Icons.analytics_rounded, NeonTheme.neonPink, () => Get.toNamed(AppRoutes.accountantSalesTracking)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('Department Sales Report', Icons.bar_chart_rounded, NeonTheme.neonBlue, () => Get.toNamed(AppRoutes.accountantDepartmentSalesReport)),
                          SizedBox(height: 12.h),
                          _buildQuickAction('Reports', Icons.description_rounded, NeonTheme.info, () => Get.toNamed(AppRoutes.accountantReports)),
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

  Widget _buildQuickAction(String title, IconData icon, Color color, VoidCallback onTap) {
    return PremiumListCard(
      title: title,
      leadingIcon: icon,
      accentColor: color,
      onTap: onTap,
      padding: EdgeInsets.all(NeonTheme.spacingLG),
    );
  }
}
