import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/neon_theme.dart';

class BillingInvoicesPage extends StatefulWidget {
  const BillingInvoicesPage({super.key});

  @override
  State<BillingInvoicesPage> createState() => _BillingInvoicesPageState();
}

class _BillingInvoicesPageState extends State<BillingInvoicesPage> {
  final RxList<dynamic> _payments = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final RxDouble _totalPaid = 0.0.obs;
  final RxDouble _pendingAmount = 0.0.obs;
  final RxDouble _thisMonthPaid = 0.0.obs;

  @override
  void initState() {
    super.initState();
    _fetchPayments();
  }

  Future<void> _fetchPayments() async {
    _isLoading.value = true;
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      
      if (memberId == null) {
        Get.snackbar('Error', 'Member ID not found');
        return;
      }

      final response = await api.paymentsApi.getAll(
        params: {'member_id': memberId},
      );
      
      List<dynamic> paymentsList = [];
      if (response is List) {
        paymentsList = response.map((e) => e as Map<String, dynamic>).toList();
      } else if (response is Map) {
        final responseMap = response as Map<String, dynamic>;
        final data = responseMap['data'];
        if (data != null && data is List) {
          paymentsList = data.map((e) => e as Map<String, dynamic>).toList();
        }
      }
      _payments.value = paymentsList;
      
      // Calculate stats
      _totalPaid.value = paymentsList
          .where((p) => (p['status'] ?? '').toString().toLowerCase() == 'completed')
          .fold(0.0, (sum, item) => sum + ((item['amount'] ?? 0.0) as num).toDouble());
      
      _pendingAmount.value = paymentsList
          .where((p) => (p['status'] ?? '').toString().toLowerCase() == 'pending')
          .fold(0.0, (sum, item) => sum + ((item['amount'] ?? 0.0) as num).toDouble());

      final now = DateTime.now();
      _thisMonthPaid.value = paymentsList
          .where((p) {
            final status = (p['status'] ?? '').toString().toLowerCase();
            if (status != 'completed') return false;
            final date = p['payment_date'] ?? p['created_at'];
            if (date == null) return false;
            try {
              final paymentDate = DateTime.parse(date.toString());
              return paymentDate.year == now.year && paymentDate.month == now.month;
            } catch (e) {
              return false;
            }
          })
          .fold(0.0, (sum, item) => sum + ((item['amount'] ?? 0.0) as num).toDouble());
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch payments: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: NeonTheme.neonGreen),
          );
        }

        return RefreshIndicator(
          onRefresh: _fetchPayments,
          color: NeonTheme.neonGreen,
          backgroundColor: NeonTheme.bgCard,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Aesthetic Header - Full Width
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        NeonTheme.neonBlue.withOpacity(0.3),
                        NeonTheme.neonGreen.withOpacity(0.3),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonBlue.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.receipt_long_rounded,
                          color: NeonTheme.neonBlue,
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
                              'BILLING & INVOICES',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'View your payment history',
                              style: NeonTheme.bodySmall.copyWith(
                                fontSize: 12.sp,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _fetchPayments,
                        icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                      ),
                    ],
                  ),
                ),
              ),

              // Summary Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  child: Container(
                    padding: EdgeInsets.all(24.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          NeonTheme.neonBlue.withOpacity(0.8),
                          NeonTheme.neonPurple.withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: NeonTheme.neonBlue.withOpacity(0.3),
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
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 24.sp),
                            ),
                            SizedBox(width: 12.w),
                            Text(
                              'Payment Summary',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 24.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Paid',
                                  style: NeonTheme.bodyMedium.copyWith(
                                    fontSize: 12.sp,
                                    color: Colors.white.withOpacity(0.8),
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  '₹${(_totalPaid.value >= 1000 ? (_totalPaid.value / 1000).toStringAsFixed(1) + 'K' : _totalPaid.value.toStringAsFixed(0))}',
                                  style: NeonTheme.headlineMedium.copyWith(
                                    fontSize: 24.sp,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'This Month',
                                  style: NeonTheme.bodyMedium.copyWith(
                                    fontSize: 12.sp,
                                    color: Colors.white.withOpacity(0.8),
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  '₹${(_thisMonthPaid.value >= 1000 ? (_thisMonthPaid.value / 1000).toStringAsFixed(1) + 'K' : _thisMonthPaid.value.toStringAsFixed(0))}',
                                  style: NeonTheme.headlineMedium.copyWith(
                                    fontSize: 24.sp,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Pending Amount Card
              if (_pendingAmount.value > 0)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                    child: Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: NeonTheme.modernCard(
                        accentColor: NeonTheme.neonYellow,
                        borderRadius: 16,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonYellow.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(Icons.access_time_rounded, color: NeonTheme.neonYellow, size: 32.sp),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pending Payment',
                                  style: NeonTheme.titleMedium.copyWith(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  '₹${_pendingAmount.value.toStringAsFixed(2)}',
                                  style: NeonTheme.headlineSmall.copyWith(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w900,
                                    color: NeonTheme.neonYellow,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Get.snackbar('Info', 'Payment gateway integration coming soon');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: NeonTheme.neonYellow,
                              foregroundColor: Colors.black,
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            child: Text('Pay Now', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700, color: Colors.black)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Payment History
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Payment History',
                        style: NeonTheme.headlineSmall.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      if (_payments.isNotEmpty)
                        TextButton(
                          onPressed: () {
                            Get.snackbar('Info', 'Export feature coming soon');
                          },
                          child: Text(
                            'Export',
                            style: NeonTheme.labelMedium.copyWith(
                              fontSize: 14.sp,
                              color: NeonTheme.neonGreen,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Payment List
              Obx(() {
                if (_payments.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index >= _payments.length) return null;
                      return Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: _buildPaymentCard(_payments[index]),
                      );
                    },
                    childCount: _payments.length,
                  ),
                );
              }),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPaymentCard(dynamic payment) {
    final amount = (payment['amount'] ?? 0.0) as num;
    final invoiceNumber = payment['invoice_number'] ?? payment['receipt_number'] ?? payment['transaction_id'] ?? 'N/A';
    final paymentDate = payment['payment_date'] ?? payment['created_at'] ?? '';
    final status = (payment['status'] ?? 'pending').toString().toLowerCase();
    final paymentMethod = payment['payment_method'] ?? payment['method'] ?? 'N/A';
    final description = payment['description'] ?? payment['purpose'] ?? payment['payment_type'] ?? 'Membership Payment';
    final paymentType = payment['payment_type'] ?? payment['payment_plan'] ?? '';

    Color statusColor = NeonTheme.neonGreen;
    IconData statusIcon = Icons.check_circle_rounded;
    if (status == 'pending') {
      statusColor = NeonTheme.neonYellow;
      statusIcon = Icons.access_time_rounded;
    } else if (status == 'failed' || status == 'cancelled') {
      statusColor = NeonTheme.error;
      statusIcon = Icons.error_rounded;
    }

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.memberPaymentDetail, arguments: payment),
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: NeonTheme.modernCard(
          borderRadius: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 24.sp),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        description,
                        style: NeonTheme.titleMedium.copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        _formatDate(paymentDate),
                        style: NeonTheme.bodySmall.copyWith(
                          fontSize: 12.sp,
                          color: NeonTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${amount.toStringAsFixed(2)}',
                      style: NeonTheme.titleLarge.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w900,
                        color: statusColor,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Text(
                        status.toUpperCase(),
                        style: NeonTheme.labelSmall.copyWith(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(Icons.receipt_long_rounded, size: 16.sp, color: NeonTheme.textTertiary),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    'Invoice: ${invoiceNumber.toString().length > 12 ? invoiceNumber.toString().substring(0, 12) + "..." : invoiceNumber.toString()}',
                    style: NeonTheme.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: NeonTheme.textTertiary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 12.w),
                Icon(Icons.payment_rounded, size: 16.sp, color: NeonTheme.textTertiary),
                SizedBox(width: 6.w),
                Text(
                  paymentMethod,
                  style: NeonTheme.bodySmall.copyWith(
                    fontSize: 12.sp,
                    color: NeonTheme.textTertiary,
                  ),
                ),
              ],
            ),
            if (paymentType.isNotEmpty) ...[
              SizedBox(height: 8.h),
              Row(
                children: [
                  Icon(Icons.category_rounded, size: 16.sp, color: NeonTheme.textTertiary),
                  SizedBox(width: 6.w),
                  Text(
                    'Type: ${paymentType.toString().toUpperCase()}',
                    style: NeonTheme.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: NeonTheme.textTertiary,
                    ),
                  ),
                ],
              ),
            ],
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Get.snackbar('Info', 'Download invoice coming soon');
                    },
                    icon: Icon(Icons.download_rounded, size: 18.sp),
                    label: Text('Download', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: NeonTheme.neonGreen,
                      side: BorderSide(color: NeonTheme.neonGreen),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Get.snackbar('Info', 'Share invoice coming soon');
                    },
                    icon: Icon(Icons.share_rounded, size: 18.sp),
                    label: Text('Share', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: NeonTheme.neonGreen,
                      side: BorderSide(color: NeonTheme.neonGreen),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: NeonTheme.bgCard,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.receipt_long_outlined, size: 64.sp, color: NeonTheme.textTertiary),
            ),
            SizedBox(height: 24.h),
            Text(
              'No payment history found',
              style: NeonTheme.headlineSmall.copyWith(
                fontSize: 20.sp,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'Your payment records will appear here',
              style: NeonTheme.bodyMedium.copyWith(
                fontSize: 14.sp,
                color: NeonTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    if (dateString.isEmpty) return 'N/A';
    try {
      return DateFormat('MMM dd, yyyy').format(DateTime.parse(dateString));
    } catch (e) {
      return dateString;
    }
  }
}
