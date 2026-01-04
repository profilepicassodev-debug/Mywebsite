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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: Text(
          'FINANCIAL REPORTS',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontSize: 18.sp,
            letterSpacing: 2.0,
          ),
        ),
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _selectDateRange,
            icon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonGreen, size: 24.sp),
            tooltip: 'Select Date Range',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchPayments,
        color: NeonTheme.neonGreen,
        backgroundColor: NeonTheme.bgCard,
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

          return SingleChildScrollView(
            padding: EdgeInsets.all(NeonTheme.spacingXL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date Range Display
                Container(
                  padding: EdgeInsets.all(NeonTheme.spacingLG),
                  margin: EdgeInsets.only(bottom: NeonTheme.spacingXL),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(NeonTheme.spacingMD),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(Icons.calendar_today_rounded, size: 22.sp, color: NeonTheme.neonGreen),
                      ),
                      SizedBox(width: NeonTheme.spacingMD),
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

                // Stats
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 12.h,
                  childAspectRatio: 1.5,
                  children: [
                    _buildStatCard('Total Revenue', '₹${(totalRevenue / 1000).toStringAsFixed(1)}K', Icons.currency_rupee_rounded, NeonTheme.neonGreen),
                    _buildStatCard('Completed', '$completedPayments', Icons.check_circle_rounded, NeonTheme.neonGreen),
                    _buildStatCard('Pending', '$pendingPayments', Icons.access_time_rounded, NeonTheme.neonYellow),
                    _buildStatCard('Total Payments', '${_payments.length}', Icons.receipt_rounded, NeonTheme.neonBlue),
                  ],
                ),
                SizedBox(height: NeonTheme.spacingXL),

                Text(
                  'PAYMENT RECORDS',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                    color: NeonTheme.textSecondary,
                    letterSpacing: 2.0,
                  ),
                ),
                SizedBox(height: 16.h),

                // Payments List
                if (_payments.isEmpty)
                  Container(
                    padding: EdgeInsets.all(NeonTheme.spacing4XL),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.receipt_long_outlined, size: 64.sp, color: NeonTheme.textTertiary),
                          SizedBox(height: NeonTheme.spacingLG),
                          Text(
                            'No payments found',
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
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _payments.length,
                    itemBuilder: (context, index) {
                      return _buildPaymentCard(_payments[index]);
                    },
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
