import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class AccountantSalesTrackingPage extends StatefulWidget {
  const AccountantSalesTrackingPage({super.key});

  @override
  State<AccountantSalesTrackingPage> createState() => _AccountantSalesTrackingPageState();
}

class _AccountantSalesTrackingPageState extends State<AccountantSalesTrackingPage> {
  final RxList<dynamic> _sales = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final Rx<DateTime> _selectedDate = DateTime.now().obs;

  @override
  void initState() {
    super.initState();
    _fetchSales();
  }

  Future<void> _fetchSales() async {
    _isLoading.value = true;
    try {
      print('📡 Fetching sales tracking...');
      final response = await api.accountantApi.getSalesTracking(
        params: {
          'dateFrom': DateFormat('yyyy-MM-dd').format(_selectedDate.value.subtract(const Duration(days: 30))),
          'dateTo': DateFormat('yyyy-MM-dd').format(_selectedDate.value),
        },
      );
      print('✅ Sales tracking response: ${response.runtimeType}');
      
      if (response is List) {
        _sales.value = response;
        print('✅ Loaded ${_sales.length} sales records');
      } else if (response is Map) {
        final data = (response as Map)['data'];
        _sales.value = data != null && data is List ? data : <dynamic>[];
        print('✅ Loaded ${_sales.length} sales records from data');
      } else {
        _sales.value = <dynamic>[];
        print('⚠️ Unexpected response format');
      }
    } catch (e) {
      print('❌ Error fetching sales tracking: $e');
      Get.snackbar('Error', 'Failed to fetch sales: ${e.toString()}');
      _sales.value = <dynamic>[];
    } finally {
      _isLoading.value = false;
    }
  }

  double _getAmountValue(dynamic amount) {
    if (amount == null) return 0.0;
    if (amount is double) return amount;
    if (amount is int) return amount.toDouble();
    if (amount is String) return double.tryParse(amount) ?? 0.0;
    return 0.0;
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final parsedDate = DateTime.tryParse(dateStr);
      if (parsedDate != null) {
        return DateFormat('MMM dd, yyyy').format(parsedDate);
      }
      return dateStr;
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Sales Tracking', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: _fetchSales,
            icon: Icon(Icons.refresh_rounded, color: Colors.white, size: 24.sp),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen));
        }

        final totalRevenue = _sales.fold<double>(0.0, (sum, item) {
          final amount = item is Map ? item['amount'] : 0.0;
          return sum + _getAmountValue(amount);
        });

        return RefreshIndicator(
          onRefresh: _fetchSales,
          color: NeonTheme.neonGreen,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(20.w),
                  margin: EdgeInsets.only(bottom: 16.h),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: NeonTheme.neonGreen.withOpacity(0.2), width: 1),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Total Revenue (Last 30 Days)',
                        style: TextStyle(fontSize: 14.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        '₹${totalRevenue.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 32.sp,
                          fontWeight: FontWeight.w900,
                          color: NeonTheme.neonGreen,
                          letterSpacing: -1.0,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        '${_sales.length} transactions',
                        style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                      ),
                    ],
                  ),
                ),

                if (_sales.isEmpty)
                  Container(
                    padding: EdgeInsets.all(40.w),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.attach_money_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                          SizedBox(height: 16.h),
                          Text(
                            'No sales found',
                            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...(_sales.map((sale) {
                    return _buildSaleCard(sale is Map ? sale as Map<String, dynamic> : {});
                  }).toList()),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSaleCard(Map<String, dynamic> sale) {
    final amount = _getAmountValue(sale['amount']);
    final saleDate = _formatDate(sale['sale_date'] ?? sale['date'] ?? sale['created_at']);
    final paymentMethod = (sale['payment_method'] ?? sale['payment_type'] ?? 'N/A').toString();
    final capitalizedMethod = paymentMethod.isNotEmpty 
        ? '${paymentMethod[0].toUpperCase()}${paymentMethod.substring(1)}'
        : 'N/A';
    final memberName = sale['member_name'] ?? sale['member_id'] ?? '';
    final saleType = sale['sale_type'] ?? sale['type'] ?? sale['payment_type'] ?? '';

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: NeonTheme.neonGreen.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: NeonTheme.neonGreen.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.attach_money_rounded, color: NeonTheme.neonGreen, size: 28.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '₹${amount.toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: NeonTheme.neonGreen),
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        saleDate,
                        style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(Icons.payment_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        'Method: $capitalizedMethod',
                        style: TextStyle(fontSize: 12.sp, color: NeonTheme.textTertiary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (memberName.toString().isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Icon(Icons.person_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          memberName.toString(),
                          style: TextStyle(fontSize: 12.sp, color: NeonTheme.textTertiary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                if (saleType.toString().isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: NeonTheme.neonBlue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      saleType.toString().toUpperCase(),
                      style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: NeonTheme.neonBlue),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
