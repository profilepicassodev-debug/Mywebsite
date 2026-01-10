import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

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
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: Obx(() {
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
                            Icons.trending_up_rounded,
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
                                'SALES TRACKING',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Track sales and revenue',
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _fetchSales,
                          icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                          tooltip: 'Refresh',
                        ),
                      ],
                    ),
                  ),
                ),
                // Total Revenue Stats
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                    child: PremiumStatCard(
                      title: 'Total Revenue (Last 30 Days)',
                      value: '₹${totalRevenue.toStringAsFixed(2)}',
                      icon: Icons.currency_rupee_rounded,
                      accentColor: NeonTheme.neonGreen,
                    ),
                  ),
                ),
                // Sales Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'SALES',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: NeonTheme.neonGreen.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(color: NeonTheme.neonGreen.withOpacity(0.5)),
                          ),
                          child: Text(
                            '${_sales.length} transactions',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: NeonTheme.neonGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Sales List
                Obx(() => _sales.isEmpty
                    ? SliverFillRemaining(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(40.w),
                            child: PremiumCard(
                              padding: EdgeInsets.all(40.w),
                              borderRadius: 20.0,
                              accentColor: NeonTheme.neonGreen,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.attach_money_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                  SizedBox(height: 20.h),
                                  Text(
                                    'No sales found',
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
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final sale = _sales[index] is Map
                                ? _sales[index] as Map<String, dynamic>
                                : <String, dynamic>{};
                            return Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                              child: _buildSaleCard(sale),
                            );
                          },
                          childCount: _sales.length,
                        ),
                      )),
              ],
            ),
          );
        }),
      ),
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
    final subtitle = '$saleDate • $capitalizedMethod';

    return PremiumListCard(
      title: '₹${amount.toStringAsFixed(2)}',
      subtitle: subtitle + (memberName.isNotEmpty ? ' • $memberName' : ''),
      trailing: capitalizedMethod,
      leadingIcon: Icons.attach_money_rounded,
      accentColor: NeonTheme.neonGreen,
      padding: EdgeInsets.all(20.w),
    );
  }
}
