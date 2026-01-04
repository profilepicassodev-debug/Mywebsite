import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Monthly Sales', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_today_rounded, color: Colors.white),
            onPressed: _selectMonth,
            tooltip: 'Select Month',
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _loadSales,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : RefreshIndicator(
              onRefresh: _loadSales,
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
                        border: Border.all(color: NeonTheme.bgCardLight, width: 1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_getMonthName(_selectedMonth)} $_selectedYear',
                                style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Monthly Sales Report',
                                style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                              ),
                            ],
                          ),
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonGreen.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(Icons.analytics_rounded, size: 32.sp, color: NeonTheme.neonGreen),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Total Sales',
                            _formatCurrency(_sales?['total_sales'] ?? _sales?['totalSales'] ?? _sales?['total_revenue'] ?? 0),
                            Icons.currency_rupee_rounded,
                            NeonTheme.neonGreen,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildStatCard(
                            'New Members',
                            '${_sales?['new_members'] ?? _sales?['newMembers'] ?? _sales?['new_memberships'] ?? 0}',
                            Icons.person_add_rounded,
                            NeonTheme.neonBlue,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Renewals',
                            '${_sales?['renewals'] ?? _sales?['renewal_count'] ?? 0}',
                            Icons.refresh_rounded,
                            NeonTheme.warning,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildStatCard(
                            'Transactions',
                            '${_sales?['total_transactions'] ?? _sales?['transactions'] ?? _sales?['transaction_count'] ?? 0}',
                            Icons.receipt_rounded,
                            NeonTheme.neonPurple,
                          ),
                        ),
                      ],
                    ),
                    if (_sales != null && (_sales!.isNotEmpty)) ...[
                      SizedBox(height: 24.h),
                      Text(
                        'Breakdown',
                        style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      SizedBox(height: 12.h),
                      if (_sales?['membership_sales'] != null || _sales?['new_membership_revenue'] != null)
                        _buildBreakdownItem('Membership Sales', _sales!['membership_sales'] ?? _sales!['new_membership_revenue'], Icons.card_membership_rounded, NeonTheme.neonBlue),
                      if (_sales?['pt_sales'] != null || _sales?['pt_revenue'] != null)
                        _buildBreakdownItem('PT Sales', _sales!['pt_sales'] ?? _sales!['pt_revenue'], Icons.fitness_center_rounded, NeonTheme.neonPurple),
                      if (_sales?['nutrition_sales'] != null || _sales?['nutrition_revenue'] != null)
                        _buildBreakdownItem('Nutrition Sales', _sales!['nutrition_sales'] ?? _sales!['nutrition_revenue'], Icons.restaurant_rounded, NeonTheme.neonGreen),
                      if (_sales?['other_sales'] != null || _sales?['misc_revenue'] != null)
                        _buildBreakdownItem('Other Sales', _sales!['other_sales'] ?? _sales!['misc_revenue'], Icons.more_rounded, NeonTheme.textSecondary),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            value,
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          SizedBox(height: 4.h),
          Text(
            title,
            style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownItem(String label, dynamic value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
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
