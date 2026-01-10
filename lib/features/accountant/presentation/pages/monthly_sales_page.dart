import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class MonthlySalesPage extends StatefulWidget {
  const MonthlySalesPage({super.key});

  @override
  State<MonthlySalesPage> createState() => _MonthlySalesPageState();
}

class _MonthlySalesPageState extends State<MonthlySalesPage> {
  Map<String, dynamic>? _sales;
  bool _isLoading = true;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _loadSales();
  }

  Future<void> _loadSales() async {
    setState(() => _isLoading = true);
    try {
      print('📡 Fetching monthly sales for $_selectedMonth/$_selectedYear...');
      final response = await api.accountantApi.getMonthlySales(
        params: {
          'month': _selectedMonth.toString(),
          'year': _selectedYear.toString(),
        },
      );
      print('✅ Monthly sales response: ${response.runtimeType}');
      
      setState(() {
        if (response is List && response.isNotEmpty && response[0] is Map) {
          _sales = response[0] as Map<String, dynamic>;
        } else if (response is Map) {
          _sales = response as Map<String, dynamic>;
        } else {
          _sales = <String, dynamic>{};
        }
        print('✅ Parsed sales data: ${_sales?.keys}');
      });
    } catch (e) {
      print('❌ Error loading monthly sales: $e');
      Get.snackbar('Error', 'Failed to load monthly sales: ${e.toString()}');
      setState(() => _sales = {});
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _selectMonth() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_selectedYear, _selectedMonth),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDatePickerMode: DatePickerMode.year,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            primaryColor: NeonTheme.neonGreen,
            colorScheme: ColorScheme.dark(primary: NeonTheme.neonGreen),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedMonth = picked.month;
        _selectedYear = picked.year;
      });
      _loadSales();
    }
  }

  String _formatCurrency(dynamic value) {
    if (value == null) return '₹0';
    final amount = value is int ? value.toDouble() : (value is double ? value : double.tryParse(value.toString()) ?? 0.0);
    if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '₹${amount.toStringAsFixed(0)}';
  }

  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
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
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _loadSales,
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
                                Icons.analytics_rounded,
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
                                    'MONTHLY SALES',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    '${_getMonthName(_selectedMonth)} $_selectedYear',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonGreen),
                              onPressed: _selectMonth,
                              tooltip: 'Select Month',
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonGreen),
                              onPressed: _loadSales,
                              tooltip: 'Refresh',
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Stats Cards
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: PremiumStatCard(
                                title: 'Total Sales',
                                value: _formatCurrency(_sales?['total_sales'] ?? _sales?['totalSales'] ?? _sales?['total_revenue'] ?? 0),
                                icon: Icons.currency_rupee_rounded,
                                accentColor: NeonTheme.neonGreen,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: PremiumStatCard(
                                title: 'New Members',
                                value: '${_sales?['new_members'] ?? _sales?['newMembers'] ?? _sales?['new_memberships'] ?? 0}',
                                icon: Icons.person_add_rounded,
                                accentColor: NeonTheme.neonBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: PremiumStatCard(
                                title: 'Renewals',
                                value: '${_sales?['renewals'] ?? _sales?['renewal_count'] ?? 0}',
                                icon: Icons.refresh_rounded,
                                accentColor: NeonTheme.warning,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: PremiumStatCard(
                                title: 'Transactions',
                                value: '${_sales?['total_transactions'] ?? _sales?['transactions'] ?? _sales?['transaction_count'] ?? 0}',
                                icon: Icons.receipt_rounded,
                                accentColor: NeonTheme.neonPurple,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Breakdown Section
                    if (_sales != null && (_sales!.isNotEmpty)) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                          child: Text(
                            'BREAKDOWN',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      if (_sales?['membership_sales'] != null || _sales?['new_membership_revenue'] != null)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                            child: _buildBreakdownItem('Membership Sales', _sales!['membership_sales'] ?? _sales!['new_membership_revenue'], Icons.card_membership_rounded, NeonTheme.neonBlue),
                          ),
                        ),
                      if (_sales?['pt_sales'] != null || _sales?['pt_revenue'] != null)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                            child: _buildBreakdownItem('PT Sales', _sales!['pt_sales'] ?? _sales!['pt_revenue'], Icons.fitness_center_rounded, NeonTheme.neonPurple),
                          ),
                        ),
                      if (_sales?['nutrition_sales'] != null || _sales?['nutrition_revenue'] != null)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                            child: _buildBreakdownItem('Nutrition Sales', _sales!['nutrition_sales'] ?? _sales!['nutrition_revenue'], Icons.restaurant_rounded, NeonTheme.neonGreen),
                          ),
                        ),
                      if (_sales?['other_sales'] != null || _sales?['misc_revenue'] != null)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                            child: _buildBreakdownItem('Other Sales', _sales!['other_sales'] ?? _sales!['misc_revenue'], Icons.more_rounded, NeonTheme.textSecondary),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildBreakdownItem(String label, dynamic value, IconData icon, Color color) {
    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 20.0,
      accentColor: color,
      enableGlow: true,
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ),
          Text(
            _formatCurrency(value),
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: NeonTheme.neonGreen),
          ),
        ],
      ),
    );
  }
}
