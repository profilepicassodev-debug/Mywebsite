import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class AnnualSalesPage extends StatefulWidget {
  const AnnualSalesPage({super.key});

  @override
  State<AnnualSalesPage> createState() => _AnnualSalesPageState();
}

class _AnnualSalesPageState extends State<AnnualSalesPage> {
  Map<String, dynamic>? _salesData;
  bool _isLoading = true;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _fetchAnnualSales();
  }

  Future<void> _fetchAnnualSales() async {
    setState(() => _isLoading = true);
    try {
      final response = await api.accountantApi.getAnnualSalesSheet(params: {'year': _selectedYear.toString()});
      setState(() {
        _salesData = response is Map ? response : <String, dynamic>{};
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error fetching annual sales: $e');
      Get.snackbar('Error', 'Failed to fetch annual sales: ${e.toString()}');
      setState(() {
        _salesData = <String, dynamic>{};
        _isLoading = false;
      });
    }
  }

  double _getNumericValue(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final monthlySales = _salesData?['monthly_sales'] ?? [];
    final totalRevenue = _getNumericValue(_salesData?['total_revenue']);
    final averageMonthly = _getNumericValue(_salesData?['average_monthly']);

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24.sp), onPressed: () => Get.back()),
        title: Text('Annual Sales Report', style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchAnnualSales,
                color: NeonTheme.neonGreen,
                backgroundColor: NeonTheme.bgCard,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                        child: Row(
                          children: [
                            Container(padding: EdgeInsets.all(12.w), decoration: BoxDecoration(color: NeonTheme.neonPurple.withOpacity(0.2), borderRadius: BorderRadius.circular(12.r)), child: Icon(Icons.bar_chart_rounded, color: NeonTheme.neonPurple, size: 28.sp)),
                            SizedBox(width: 16.w),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('ANNUAL SALES REPORT', style: NeonTheme.headlineSmall.copyWith(fontSize: 20.sp, fontWeight: FontWeight.w900)), SizedBox(height: 4.h), Text('$_selectedYear', style: NeonTheme.bodySmall.copyWith(fontSize: 12.sp, color: NeonTheme.textSecondary))])),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Row(
                          children: [
                            Expanded(child: PremiumStatCard(title: 'Total Revenue', value: '₹${totalRevenue.toStringAsFixed(0)}', icon: Icons.account_balance_wallet_rounded, accentColor: NeonTheme.neonGreen)),
                            SizedBox(width: 12.w),
                            Expanded(child: PremiumStatCard(title: 'Avg Monthly', value: '₹${averageMonthly.toStringAsFixed(0)}', icon: Icons.trending_up_rounded, accentColor: NeonTheme.neonBlue)),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: PremiumCard(
                          padding: EdgeInsets.all(20.w),
                          borderRadius: 20.0,
                          accentColor: NeonTheme.neonPurple,
                          child: TextFormField(
                            initialValue: _selectedYear.toString(),
                            keyboardType: TextInputType.number,
                            style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                            decoration: InputDecoration(labelText: 'Year', labelStyle: TextStyle(color: NeonTheme.textSecondary), prefixIcon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonPurple, size: 20.sp), filled: true, fillColor: Colors.white.withOpacity(0.95), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide.none), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide(color: NeonTheme.neonPurple, width: 2))),
                            onChanged: (value) {
                              final year = int.tryParse(value);
                              if (year != null && year >= 2020 && year <= DateTime.now().year) {
                                setState(() => _selectedYear = year);
                                _fetchAnnualSales();
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    if (monthlySales.isEmpty)
                      SliverFillRemaining(
                        child: Center(
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Icon(Icons.bar_chart_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: 16.h),
                            Text('No sales data', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: NeonTheme.textPrimary)),
                            SizedBox(height: 8.h),
                            Text('No sales transactions found for the selected year', style: TextStyle(fontSize: 14.sp, color: NeonTheme.textSecondary)),
                          ]),
                        ),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final month = monthlySales[index] as Map<String, dynamic>;
                            return Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                              child: PremiumCard(
                                padding: EdgeInsets.all(16.w),
                                borderRadius: 16.0,
                                accentColor: NeonTheme.neonPurple,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(DateFormat('MMMM yyyy').format(DateTime(month['year'], month['month'])), style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                                          SizedBox(height: 4.h),
                                          Text('${month['transactions']?.length ?? 0} transactions', style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary)),
                                        ],
                                      ),
                                    ),
                                    Text('₹${_getNumericValue(month['total']).toStringAsFixed(0)}', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900, color: NeonTheme.neonGreen)),
                                  ],
                                ),
                              ),
                            );
                          },
                          childCount: monthlySales.length,
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}