import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class MonthlySalesSheetPage extends StatefulWidget {
  const MonthlySalesSheetPage({super.key});

  @override
  State<MonthlySalesSheetPage> createState() => _MonthlySalesSheetPageState();
}

class _MonthlySalesSheetPageState extends State<MonthlySalesSheetPage> {
  Map<String, dynamic>? _salesData;
  bool _isLoading = true;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _fetchSalesSheet();
  }

  Future<void> _fetchSalesSheet() async {
    setState(() => _isLoading = true);
    try {
      final response = await api.accountantApi.getMonthlySalesSheet(
        params: {
          'month': _selectedMonth.toString(),
          'year': _selectedYear.toString(),
        },
      );
      setState(() {
        _salesData = response is Map ? response : <String, dynamic>{};
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error fetching monthly sales sheet: $e');
      Get.snackbar('Error', 'Failed to fetch monthly sales sheet: ${e.toString()}');
      setState(() {
        _salesData = <String, dynamic>{};
        _isLoading = false;
      });
    }
  }

  String _getMonthName(int month) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return months[month - 1];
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
    final dailySales = _salesData?['daily_sales'] ?? [];
    final totalRevenue = _getNumericValue(_salesData?['total_revenue']);
    final totalTransactions = _salesData?['total_transactions'] ?? 0;

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24.sp),
          onPressed: () => Get.back(),
        ),
        title: Text('Monthly Sales Sheet', style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchSalesSheet,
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
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(color: NeonTheme.neonGreen.withOpacity(0.2), borderRadius: BorderRadius.circular(12.r)),
                              child: Icon(Icons.trending_up_rounded, color: NeonTheme.neonGreen, size: 28.sp),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('MONTHLY SALES SHEET', style: NeonTheme.headlineSmall.copyWith(fontSize: 20.sp, fontWeight: FontWeight.w900)),
                                  SizedBox(height: 4.h),
                                  Text('${_getMonthName(_selectedMonth)} $_selectedYear', style: NeonTheme.bodySmall.copyWith(fontSize: 12.sp, color: NeonTheme.textSecondary)),
                                ],
                              ),
                            ),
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
                            Expanded(child: PremiumStatCard(title: 'Transactions', value: totalTransactions.toString(), icon: Icons.receipt_rounded, accentColor: NeonTheme.neonBlue)),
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
                          accentColor: NeonTheme.neonGreen,
                          child: Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<int>(
                                  value: _selectedMonth,
                                  decoration: InputDecoration(labelText: 'Month', labelStyle: TextStyle(color: NeonTheme.textSecondary), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide.none), filled: true, fillColor: Colors.white.withOpacity(0.95)),
                                  dropdownColor: Colors.white,
                                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                  items: List.generate(12, (index) => index + 1).map((month) => DropdownMenuItem(value: month, child: Text(_getMonthName(month)))).toList(),
                                  onChanged: (value) {
                                    setState(() => _selectedMonth = value ?? DateTime.now().month);
                                    _fetchSalesSheet();
                                  },
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: TextFormField(
                                  initialValue: _selectedYear.toString(),
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                  decoration: InputDecoration(labelText: 'Year', labelStyle: TextStyle(color: NeonTheme.textSecondary), prefixIcon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonBlue, size: 20.sp), filled: true, fillColor: Colors.white.withOpacity(0.95), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide.none), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2))),
                                  onChanged: (value) {
                                    final year = int.tryParse(value);
                                    if (year != null && year >= 2020 && year <= DateTime.now().year) {
                                      setState(() => _selectedYear = year);
                                      _fetchSalesSheet();
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (dailySales.isEmpty)
                      SliverFillRemaining(
                        child: Center(
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Icon(Icons.trending_up_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: 16.h),
                            Text('No sales data', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: NeonTheme.textPrimary)),
                            SizedBox(height: 8.h),
                            Text('No sales transactions found for the selected period', style: TextStyle(fontSize: 14.sp, color: NeonTheme.textSecondary)),
                          ]),
                        ),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final day = dailySales[index] as Map<String, dynamic>;
                            return Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                              child: PremiumCard(
                                padding: EdgeInsets.all(16.w),
                                borderRadius: 16.0,
                                accentColor: NeonTheme.neonGreen,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(day['date'] != null ? DateFormat('MMM dd, yyyy').format(DateTime.parse(day['date'])) : 'N/A', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                                          SizedBox(height: 4.h),
                                          Text('${day['transactions']?.length ?? 0} transactions', style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary)),
                                        ],
                                      ),
                                    ),
                                    Text('₹${_getNumericValue(day['total']).toStringAsFixed(0)}', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900, color: NeonTheme.neonGreen)),
                                  ],
                                ),
                              ),
                            );
                          },
                          childCount: dailySales.length,
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}