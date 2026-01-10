import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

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
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: Obx(() {
          if (_isLoading.value) {
            return Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen));
          }

          final departments = _reportData['departments'] ?? {};
          final totalRevenue = _getNumericValue(_reportData['total_revenue']);

          return RefreshIndicator(
            onRefresh: _fetchReport,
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
                            color: NeonTheme.neonOrange.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.business_center_rounded,
                            color: NeonTheme.neonOrange,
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
                                'DEPARTMENT SALES REPORT',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                '${_getMonthName(_selectedMonth.value)} ${_selectedYear.value}',
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _fetchReport,
                          icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonOrange, size: 24.sp),
                          tooltip: 'Refresh',
                        ),
                      ],
                    ),
                  ),
                ),
                // Month/Year Selector
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                    child: PremiumCard(
                      padding: EdgeInsets.all(20.w),
                      borderRadius: 20.0,
                      accentColor: NeonTheme.neonOrange,
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(12.r),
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
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                                contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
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
                  ),
                ),
                // Total Revenue Stats
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                    child: PremiumStatCard(
                      title: 'Total Revenue',
                      value: '₹${totalRevenue.toStringAsFixed(2)}',
                      icon: Icons.currency_rupee_rounded,
                      accentColor: NeonTheme.neonGreen,
                    ),
                  ),
                ),
                // Departments Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                    child: Text(
                      'DEPARTMENTS',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                // Departments List
                Obx(() {
                  final deptList = departments is Map ? departments.entries.toList() : [];
                  if (deptList.isEmpty) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(40.w),
                          child: PremiumCard(
                            padding: EdgeInsets.all(40.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonOrange,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.business_center_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                SizedBox(height: 20.h),
                                Text(
                                  'No department data found',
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
                    );
                  }
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final entry = deptList[index];
                        final deptName = entry.key.toString();
                        final deptRevenue = _getNumericValue(entry.value);
                        return Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                          child: PremiumListCard(
                            title: deptName,
                            subtitle: '${_getMonthName(_selectedMonth.value)} ${_selectedYear.value}',
                            trailing: '₹${deptRevenue.toStringAsFixed(2)}',
                            leadingIcon: Icons.business_rounded,
                            accentColor: NeonTheme.neonOrange,
                            padding: EdgeInsets.all(20.w),
                          ),
                        );
                      },
                      childCount: deptList.length,
                    ),
                  );
                }),
              ],
            ),
          );
        }),
      ),
    );
  }
}
