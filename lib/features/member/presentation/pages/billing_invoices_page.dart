import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
// Removed lucide_icons - using Material Icons instead
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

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
        paymentsList = response;
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            paymentsList = data as List;
          }
        } catch (e) {
          paymentsList = [];
        }
      }
      _payments.value = paymentsList;
      
      _totalPaid.value = paymentsList
          .where((p) => p['status'] == 'completed')
          .fold(0.0, (sum, item) => sum + (item['amount'] ?? 0.0));
      
      _pendingAmount.value = paymentsList
          .where((p) => p['status'] == 'pending')
          .fold(0.0, (sum, item) => sum + (item['amount'] ?? 0.0));
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch payments: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Billing & Invoices',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: [
          IconButton(
            onPressed: _fetchPayments,
            icon: Icon(Icons.refresh_rounded, size: 24.sp),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Cards
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Total Paid',
                      value: '₹${(_totalPaid.value / 1000).toStringAsFixed(1)}K',
                      icon: Icons.check_circle_rounded,
                      color: AppTheme.success,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: StatCard(
                      title: 'Pending',
                      value: '₹${(_pendingAmount.value / 1000).toStringAsFixed(1)}K',
                      icon: Icons.access_time_rounded,
                      color: AppTheme.warning,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),

              // Payments/Invoices List
              Text(
                'Payment History',
                style: AppTheme.titleLarge.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 20.sp,
                ),
              ),
              SizedBox(height: 16.h),

              if (_payments.isEmpty)
                GlassCard.strong(
                  padding: EdgeInsets.all(40.w),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.receipt_rounded, size: 48.sp, color: AppTheme.mediumGray),
                        SizedBox(height: 16.h),
                        Text(
                          'No payment history found',
                          style: AppTheme.bodyLarge.copyWith(color: AppTheme.darkGray),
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
                    final payment = _payments[index];
                    return _buildPaymentCard(payment);
                  },
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPaymentCard(Map<String, dynamic> payment) {
    final amount = payment['amount'] ?? 0.0;
    final paymentId = payment['id'] ?? payment['invoice_number'] ?? 'N/A';
    final paymentDate = payment['payment_date'] ?? payment['created_at'] ?? '';
    final status = payment['status'] ?? 'pending';
    final paymentMethod = payment['payment_method'] ?? 'N/A';

    String formatDate(dynamic date) {
      if (date == null) return 'N/A';
      try {
        return DateFormat('MMM dd, yyyy').format(DateTime.parse(date.toString()));
      } catch (e) {
        return date.toString();
      }
    }

    return GlassCard.strong(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: AppTheme.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Icon(Icons.receipt_rounded, color: AppTheme.success, size: 24.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '₹${amount.toStringAsFixed(2)}',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                    color: AppTheme.success,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'ID: $paymentId',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray),
                ),
                Text(
                  '${formatDate(paymentDate)} • $paymentMethod',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                ),
              ],
            ),
          ),
          Column(
            children: [
              GlassBadge(
                label: status.toUpperCase(),
                variant: status == 'completed'
                    ? BadgeVariant.success
                    : status == 'pending'
                        ? BadgeVariant.warning
                        : BadgeVariant.error,
              ),
              SizedBox(height: 8.h),
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Get.snackbar('Info', 'Download invoice coming soon');
                    },
                    icon: Icon(Icons.download_rounded, size: 20.sp),
                    tooltip: 'Download',
                  ),
                  IconButton(
                    onPressed: () {
                      Get.snackbar('Info', 'Share invoice coming soon');
                    },
                    icon: Icon(Icons.share_rounded, size: 20.sp),
                    tooltip: 'Share',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}


