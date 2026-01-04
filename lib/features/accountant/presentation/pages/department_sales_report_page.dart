import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class AccountantDepartmentSalesReportPage extends StatefulWidget {
  const AccountantDepartmentSalesReportPage({super.key});

  @override
  State<AccountantDepartmentSalesReportPage> createState() => _AccountantDepartmentSalesReportPageState();
}

class _AccountantDepartmentSalesReportPageState extends State<AccountantDepartmentSalesReportPage> {
  final RxMap<String, dynamic> _reportData = <String, dynamic>{}.obs;
  final RxBool _isLoading = true.obs;
  final RxInt _selectedMonth = DateTime.now().month.obs;
  final RxInt _selectedYear = DateTime.now().year.obs;

  @override
  void initState() {
    super.initState();
    _fetchReport();
  }

  Future<void> _fetchReport() async {
    _isLoading.value = true;
    try {
      print('📡 Fetching department sales report for ${_selectedMonth.value}/${_selectedYear.value}...');
      final response = await api.accountantApi.getDepartmentSalesReport(
        params: {
          'month': _selectedMonth.value.toString(),
          'year': _selectedYear.value.toString(),
        },
      );
      print('✅ Department sales report response: ${response.runtimeType}');
      _reportData.value = response is Map ? response : <String, dynamic>{};
      print('✅ Parsed report data: ${_reportData.value.keys}');
    } catch (e) {
      print('❌ Error fetching department sales report: $e');
      Get.snackbar('Error', 'Failed to fetch report: ${e.toString()}');
      _reportData.value = <String, dynamic>{};
    } finally {
      _isLoading.value = false;
    }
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
        title: Text('Department Sales Report', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: _fetchReport,
            icon: Icon(Icons.refresh_rounded, color: Colors.white, size: 24.sp),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen));
        }

        final departments = _reportData['departments'] ?? {};
        final totalRevenue = _getNumericValue(_reportData['total_revenue']);

        return RefreshIndicator(
          onRefresh: _fetchReport,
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
                    children: [
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: DropdownButtonFormField<int>(
                            value: _selectedMonth.value,
                            decoration: InputDecoration(
                              labelText: 'Month',
                              labelStyle: TextStyle(color: NeonTheme.textSecondary),
                              border: InputBorder.none,
                            ),
                            dropdownColor: Colors.white,
                            style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                            items: List.generate(12, (index) => index + 1)
                                .map((month) => DropdownMenuItem(
                                      value: month,
                                      child: Text(DateFormat('MMM').format(DateTime(0, month))),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              _selectedMonth.value = value ?? DateTime.now().month;
                              _fetchReport();
                            },
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: TextFormField(
                          initialValue: _selectedYear.value.toString(),
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                          decoration: InputDecoration(
                            labelText: 'Year',
                            labelStyle: TextStyle(color: NeonTheme.textSecondary),
                            prefixIcon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonBlue),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.95),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                            contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                          ),
                          onChanged: (value) {
                            final year = int.tryParse(value);
                            if (year != null && year >= 2020 && year <= DateTime.now().year) {
                              _selectedYear.value = year;
                              _fetchReport();
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),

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
                        'Total Revenue',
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
                      SizedBox(height: 4.h),
                      Text(
                        '${_getMonthName(_selectedMonth.value)} $_selectedYear',
                        style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                      ),
                    ],
                  ),
                ),

                Text(
                  'Department Breakdown',
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 16.h),
                if (departments.isEmpty)
                  Container(
                    padding: EdgeInsets.all(40.w),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.bar_chart_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                          SizedBox(height: 16.h),
                          Text(
                            'No department data available',
                            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...(departments.entries.map((entry) {
                    final deptName = entry.key.toString().replaceAll('_', ' ').toUpperCase();
                    final deptData = entry.value is Map ? entry.value as Map<String, dynamic> : <String, dynamic>{};
                    final revenue = _getNumericValue(deptData['revenue'] ?? entry.value);
                    final percentage = totalRevenue > 0 ? (revenue / totalRevenue * 100) : 0.0;
                    final count = deptData['count'] ?? 0;

                    return Container(
                      padding: EdgeInsets.all(16.w),
                      margin: EdgeInsets.only(bottom: 12.h),
                      decoration: BoxDecoration(
                        color: NeonTheme.bgCard,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: NeonTheme.bgCardLight, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  deptName,
                                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ),
                              Text(
                                '₹${revenue.toStringAsFixed(2)}',
                                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: NeonTheme.neonGreen),
                              ),
                            ],
                          ),
                          if (count > 0) ...[
                            SizedBox(height: 4.h),
                            Text(
                              'Count: $count',
                              style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary),
                            ),
                          ],
                          SizedBox(height: 12.h),
                          LinearProgressIndicator(
                            value: percentage / 100,
                            backgroundColor: NeonTheme.bgCardLight,
                            valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                            minHeight: 8.h,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            '${percentage.toStringAsFixed(1)}% of total',
                            style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary),
                          ),
                        ],
                      ),
                    );
                  }).toList()),
              ],
            ),
          ),
        );
      }),
    );
  }
}
