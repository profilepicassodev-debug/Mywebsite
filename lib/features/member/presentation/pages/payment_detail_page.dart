import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class PaymentDetailPage extends StatefulWidget {
  const PaymentDetailPage({super.key});

  @override
  State<PaymentDetailPage> createState() => _PaymentDetailPageState();
}

class _PaymentDetailPageState extends State<PaymentDetailPage> {
  final RxMap<String, dynamic> _payment = <String, dynamic>{}.obs;
  final RxBool _isLoading = true.obs;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args != null) {
      if (args is Map) {
        _payment.value = Map<String, dynamic>.from(args);
      } else if (args is String) {
        _fetchPaymentDetails(args);
        return;
      }
      _fetchPaymentDetails(_payment['id']?.toString());
    } else {
      _isLoading.value = false;
    }
  }

  Future<void> _fetchPaymentDetails(String? paymentId) async {
    if (paymentId == null) {
      _isLoading.value = false;
      return;
    }
    try {
      final response = await api.paymentsApi.getById(paymentId);
      _payment.value = response;
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch payment details: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _downloadInvoice() async {
    Get.snackbar('Info', 'Downloading invoice...');
    // TODO: Implement actual download functionality
  }

  Future<void> _shareInvoice() async {
    Get.snackbar('Info', 'Sharing invoice...');
    // TODO: Implement share functionality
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

        final amount = (_payment['amount'] ?? 0.0) as num;
        final paymentId = _payment['id'] ?? _payment['invoice_number'] ?? 'N/A';
        final paymentDate = _payment['payment_date'] ?? _payment['created_at'] ?? '';
        final status = (_payment['status'] ?? 'pending').toString().toLowerCase();
        final paymentMethod = _payment['payment_method'] ?? _payment['method'] ?? 'N/A';
        final description = _payment['description'] ?? _payment['purpose'] ?? 'Membership Payment';
        final transactionId = _payment['transaction_id'] ?? _payment['transaction_number'] ?? 'N/A';
        final memberName = _payment['member_name'] ?? 'Member';
        final memberId = _payment['member_id'] ?? 'N/A';
        final taxAmount = (_payment['tax_amount'] ?? 0.0) as num;
        final subtotal = amount - taxAmount;

        Color statusColor = NeonTheme.neonGreen;
        String statusText = 'COMPLETED';
        if (status == 'pending') {
          statusColor = NeonTheme.neonYellow;
          statusText = 'PENDING';
        } else if (status == 'failed' || status == 'cancelled') {
          statusColor = NeonTheme.error;
          statusText = status == 'failed' ? 'FAILED' : 'CANCELLED';
        }

        return CustomScrollView(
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
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios_new, color: NeonTheme.textPrimary, size: 20.sp),
                      onPressed: () => Get.back(),
                    ),
                    SizedBox(width: 8.w),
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
                            'PAYMENT DETAILS',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Row(
                            children: [
                              Text(
                                '₹${amount.toStringAsFixed(2)}',
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: NeonTheme.textSecondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(100.r),
                                  border: Border.all(color: statusColor, width: 1),
                                ),
                                child: Text(
                                  statusText,
                                  style: NeonTheme.labelSmall.copyWith(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w800,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _shareInvoice,
                      icon: Icon(Icons.share_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                    ),
                  ],
                ),
              ),
            ),

            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Payment Information
                    Text(
                      'Payment Information',
                      style: NeonTheme.headlineSmall.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: NeonTheme.modernCard(),
                      child: Column(
                        children: [
                          _buildInfoRow(Icons.receipt_long_rounded, 'Invoice Number', paymentId.toString().length > 8 ? paymentId.toString().substring(0, 8).toUpperCase() : paymentId.toString().toUpperCase(), NeonTheme.neonPurple),
                          const Divider(height: 1, color: Colors.white10),
                          _buildInfoRow(Icons.description_rounded, 'Description', description, NeonTheme.neonBlue),
                          const Divider(height: 1, color: Colors.white10),
                          _buildInfoRow(Icons.calendar_today_rounded, 'Payment Date', _formatDate(paymentDate), NeonTheme.neonOrange),
                          const Divider(height: 1, color: Colors.white10),
                          _buildInfoRow(Icons.payment_rounded, 'Payment Method', paymentMethod, NeonTheme.neonPink),
                          if (transactionId != 'N/A' && transactionId.toString().isNotEmpty) ...[
                            const Divider(height: 1, color: Colors.white10),
                            _buildInfoRow(Icons.confirmation_number_rounded, 'Transaction ID', transactionId.toString(), NeonTheme.neonGreen),
                          ],
                          const Divider(height: 1, color: Colors.white10),
                          _buildInfoRow(Icons.person_rounded, 'Member', memberName, NeonTheme.neonYellow),
                          const Divider(height: 1, color: Colors.white10),
                          _buildInfoRow(Icons.badge_rounded, 'Member ID', memberId.toString().length > 8 ? memberId.toString().substring(0, 8).toUpperCase() : memberId.toString().toUpperCase(), NeonTheme.neonBlue),
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Amount Breakdown
                    Text(
                      'Amount Breakdown',
                      style: NeonTheme.headlineSmall.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: NeonTheme.modernCard(),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Subtotal',
                                style: NeonTheme.bodyMedium.copyWith(
                                  fontSize: 16.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                              Text(
                                '₹${subtotal.toStringAsFixed(2)}',
                                style: NeonTheme.titleMedium.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          if (taxAmount > 0) ...[
                            SizedBox(height: 12.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Tax',
                                  style: NeonTheme.bodyMedium.copyWith(
                                    fontSize: 16.sp,
                                    color: NeonTheme.textSecondary,
                                  ),
                                ),
                                Text(
                                  '₹${taxAmount.toStringAsFixed(2)}',
                                  style: NeonTheme.titleMedium.copyWith(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const Divider(height: 1, color: Colors.white10),
                          SizedBox(height: 12.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total Amount',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '₹${amount.toStringAsFixed(2)}',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  color: NeonTheme.neonGreen,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 32.h),

                    // Actions
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _downloadInvoice,
                            icon: Icon(Icons.download_rounded, size: 20.sp),
                            label: Text('Download', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: NeonTheme.neonGreen,
                              side: BorderSide(color: NeonTheme.neonGreen),
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _shareInvoice,
                            icon: Icon(Icons.share_rounded, size: 20.sp),
                            label: Text('Share', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: NeonTheme.neonGreen,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 14.h),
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
            ),
          ],
        );
      }),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, size: 20.sp, color: color),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: NeonTheme.bodySmall.copyWith(
                    fontSize: 12.sp,
                    color: NeonTheme.textSecondary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: NeonTheme.titleMedium.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    if (dateString.isEmpty) return 'N/A';
    try {
      return DateFormat('EEEE, MMM dd, yyyy').format(DateTime.parse(dateString));
    } catch (e) {
      return dateString;
    }
  }
}
