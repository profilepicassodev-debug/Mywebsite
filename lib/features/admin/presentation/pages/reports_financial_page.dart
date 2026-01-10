import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class AdminReportsFinancialPage extends StatefulWidget {
  const AdminReportsFinancialPage({super.key});

  @override
  State<AdminReportsFinancialPage> createState() => _AdminReportsFinancialPageState();
}

class _AdminReportsFinancialPageState extends State<AdminReportsFinancialPage> {
  final RxList<dynamic> _payments = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final Rx<DateTime> _startDate = DateTime.now().subtract(const Duration(days: 30)).obs;
  final Rx<DateTime> _endDate = DateTime.now().obs;

  @override
  void initState() {
    super.initState();
    _fetchPayments();
  }

  Future<void> _fetchPayments() async {
    _isLoading.value = true;
    try {
      final response = await api.paymentsApi.getAll(
        params: {
          'dateFrom': DateFormat('yyyy-MM-dd').format(_startDate.value),
          'dateTo': DateFormat('yyyy-MM-dd').format(_endDate.value),
        },
      );
      if (response is List) {
        _payments.value = response;
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          _payments.value = data != null && data is List ? data : <dynamic>[];
        } catch (e) {
          _payments.value = <dynamic>[];
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch payments: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate.value, end: _endDate.value),
    );
    if (picked != null) {
      _startDate.value = picked.start;
      _endDate.value = picked.end;
      _fetchPayments();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: Obx(() {
          if (_isLoading.value) {
            return Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                strokeWidth: 3,
              ),
            );
          }

          final totalRevenue = _payments.fold<double>(0.0, (sum, item) => sum + ((item['amount'] ?? 0.0) as num).toDouble());
          final completedPayments = _payments.where((p) => p['status'] == 'completed').length;
          final pendingPayments = _payments.where((p) => p['status'] == 'pending').length;

          return RefreshIndicator(
            onRefresh: _fetchPayments,
            color: NeonTheme.neonGreen,
            backgroundColor: NeonTheme.bgCard,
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
                            color: NeonTheme.neonGreen.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.currency_rupee_rounded,
                            color: NeonTheme.neonGreen,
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
                                'FINANCIAL REPORTS',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'View financial analytics',
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _selectDateRange,
                          icon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                          tooltip: 'Select Date Range',
                        ),
                      ],
                    ),
                  ),
                ),
                // Date Range Display
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                    child: PremiumCard(
                      padding: EdgeInsets.all(20.w),
                      borderRadius: 20.0,
                      accentColor: NeonTheme.neonGreen,
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonGreen.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(Icons.calendar_today_rounded, size: 22.sp, color: NeonTheme.neonGreen),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Text(
                              '${DateFormat('MMM dd, yyyy').format(_startDate.value)} - ${DateFormat('MMM dd, yyyy').format(_endDate.value)}',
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
                  ),
                ),
                // Stats Grid
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12.w,
                      mainAxisSpacing: 12.h,
                      childAspectRatio: 1.5,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final stats = [
                          ['Total Revenue', '₹${(totalRevenue / 1000).toStringAsFixed(1)}K', Icons.currency_rupee_rounded, NeonTheme.neonGreen],
                          ['Completed', '$completedPayments', Icons.check_circle_rounded, NeonTheme.neonGreen],
                          ['Pending', '$pendingPayments', Icons.access_time_rounded, NeonTheme.neonYellow],
                          ['Total Payments', '${_payments.length}', Icons.receipt_rounded, NeonTheme.neonBlue],
                        ];
                        if (index >= stats.length) return SizedBox.shrink();
                        return _buildStatCard(stats[index][0] as String, stats[index][1] as String, stats[index][2] as IconData, stats[index][3] as Color);
                      },
                      childCount: 4,
                    ),
                  ),
                ),
                // Section Header
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                    child: Text(
                      'PAYMENT RECORDS',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: NeonTheme.textSecondary,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                ),
                // Payments List
                _payments.isEmpty
                    ? SliverToBoxAdapter(
                        child: Container(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(40.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonGreen,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.receipt_long_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                SizedBox(height: 20.h),
                                Text(
                                  'No payments found',
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w700,
                                    color: NeonTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                              child: _buildPaymentCard(_payments[index]),
                            );
                          },
                          childCount: _payments.length,
                        ),
                      ),
                      ],
                    ),
                  );
                }),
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

  Widget _buildPaymentCard(Map<String, dynamic> payment) {
    final amount = payment['amount'] ?? 0.0;
    final amountValue = amount is int ? amount.toDouble() : (amount is double ? amount : 0.0);
    final memberName = payment['member_name'] ?? payment['name'] ?? 'Unknown';
    final paymentDate = payment['payment_date'] ?? payment['created_at'] ?? '';
    final status = payment['status'] ?? 'pending';
    
    String formatDate(dynamic date) {
      if (date == null) return 'N/A';
      try {
        return DateFormat('MMM dd, yyyy').format(DateTime.parse(date.toString()));
      } catch (e) {
        return date.toString();
      }
    }

    Color statusColor;
    IconData statusIcon;
    switch (status) {
      case 'completed':
        statusColor = NeonTheme.neonGreen;
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'pending':
        statusColor = NeonTheme.neonYellow;
        statusIcon = Icons.pending_rounded;
        break;
      default:
        statusColor = NeonTheme.neonRed;
        statusIcon = Icons.error_rounded;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: memberName.toString(),
        subtitle: formatDate(paymentDate),
        leadingIcon: statusIcon,
        accentColor: statusColor,
        padding: EdgeInsets.all(NeonTheme.spacingLG),
        customTrailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '₹${amountValue.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w900,
                color: statusColor,
              ),
            ),
            SizedBox(height: NeonTheme.spacingXS),
            Text(
              status.toUpperCase(),
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
