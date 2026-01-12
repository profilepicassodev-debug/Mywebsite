import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class SalarySheetPage extends StatefulWidget {
  const SalarySheetPage({super.key});

  @override
  State<SalarySheetPage> createState() => _SalarySheetPageState();
}

class _SalarySheetPageState extends State<SalarySheetPage> {
  Map<String, dynamic>? _salaryData;
  bool _isLoading = true;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _fetchSalarySheet();
  }

  Future<void> _fetchSalarySheet() async {
    setState(() => _isLoading = true);
    try {
      final response = await api.accountantApi.getSalarySheet(
        params: {
          'month': _selectedMonth.toString(),
          'year': _selectedYear.toString(),
        },
      );
      setState(() {
        _salaryData = response is Map ? response : <String, dynamic>{};
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error fetching salary sheet: $e');
      Get.snackbar('Error', 'Failed to fetch salary sheet: ${e.toString()}');
      setState(() {
        _salaryData = <String, dynamic>{};
        _isLoading = false;
      });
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
    final salarySheet = _salaryData?['salary_sheet'] ?? [];
    final totalPayroll = _getNumericValue(_salaryData?['total_payroll']);
    final staffCount = _salaryData?['staff_count'] ?? 0;

    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24.sp),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Salary Sheet',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchSalarySheet,
                color: NeonTheme.neonGreen,
                backgroundColor: NeonTheme.bgCard,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Header
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonBlue.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.payments_rounded,
                                color: NeonTheme.neonBlue,
                                size: 28.sp,
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'SALARY SHEET',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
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
                          ],
                        ),
                      ),
                    ),
                    // Summary Stats
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Row(
                          children: [
                            Expanded(
                              child: PremiumStatCard(
                                title: 'Total Staff',
                                value: staffCount.toString(),
                                icon: Icons.people_rounded,
                                accentColor: NeonTheme.neonBlue,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: PremiumStatCard(
                                title: 'Total Payroll',
                                value: '₹${totalPayroll.toStringAsFixed(0)}',
                                icon: Icons.account_balance_wallet_rounded,
                                accentColor: NeonTheme.neonGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    // Month/Year Selector
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: PremiumCard(
                          padding: EdgeInsets.all(20.w),
                          borderRadius: 20.0,
                          accentColor: NeonTheme.neonBlue,
                          child: Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<int>(
                                  value: _selectedMonth,
                                  decoration: InputDecoration(
                                    labelText: 'Month',
                                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                      borderSide: BorderSide.none,
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withOpacity(0.95),
                                  ),
                                  dropdownColor: Colors.white,
                                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                  items: List.generate(12, (index) => index + 1)
                                      .map((month) => DropdownMenuItem(
                                            value: month,
                                            child: Text(_getMonthName(month)),
                                          ))
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() => _selectedMonth = value ?? DateTime.now().month);
                                    _fetchSalarySheet();
                                  },
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: TextFormField(
                                  initialValue: _selectedYear.toString(),
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                  decoration: InputDecoration(
                                    labelText: 'Year',
                                    labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                    prefixIcon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonBlue),
                                    filled: true,
                                    fillColor: Colors.white.withOpacity(0.95),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                      borderSide: BorderSide(color: NeonTheme.neonBlue, width: 2),
                                    ),
                                  ),
                                  onChanged: (value) {
                                    final year = int.tryParse(value);
                                    if (year != null && year >= 2020 && year <= DateTime.now().year) {
                                      setState(() => _selectedYear = year);
                                      _fetchSalarySheet();
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Salary List
                    if (salarySheet.isEmpty)
                      SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.people_outline_rounded, size: 64.sp, color: NeonTheme.textSecondary),
                              SizedBox(height: 16.h),
                              Text(
                                'No salary records',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: NeonTheme.textPrimary,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'No salary records found for the selected period',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final staff = salarySheet[index] as Map<String, dynamic>;
                            return Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                              child: PremiumCard(
                                padding: EdgeInsets.all(16.w),
                                borderRadius: 16.0,
                                accentColor: NeonTheme.neonBlue,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            staff['name'] ?? 'N/A',
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '₹${_getNumericValue(staff['net_salary']).toStringAsFixed(0)}',
                                          style: TextStyle(
                                            fontSize: 18.sp,
                                            fontWeight: FontWeight.w900,
                                            color: NeonTheme.neonGreen,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12.h),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoChip('Dept: ${staff['department'] ?? 'N/A'}', Icons.business_rounded),
                                        ),
                                        SizedBox(width: 8.w),
                                        Expanded(
                                          child: _buildInfoChip('Role: ${staff['role'] ?? 'N/A'}', Icons.person_rounded),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8.h),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoChip('Present: ${staff['present_days'] ?? 0}', Icons.check_circle_rounded),
                                        ),
                                        SizedBox(width: 8.w),
                                        Expanded(
                                          child: _buildInfoChip('Late: ${staff['late_days'] ?? 0}', Icons.schedule_rounded),
                                        ),
                                        SizedBox(width: 8.w),
                                        Expanded(
                                          child: _buildInfoChip('Absent: ${staff['absent_days'] ?? 0}', Icons.cancel_rounded),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8.h),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoChip('Base: ₹${_getNumericValue(staff['base_salary']).toStringAsFixed(0)}', Icons.attach_money_rounded),
                                        ),
                                        SizedBox(width: 8.w),
                                        Expanded(
                                          child: _buildInfoChip('Bonus: ₹${_getNumericValue(staff['bonuses']).toStringAsFixed(0)}', Icons.add_circle_rounded, NeonTheme.neonGreen),
                                        ),
                                        SizedBox(width: 8.w),
                                        Expanded(
                                          child: _buildInfoChip('Ded: ₹${_getNumericValue(staff['deductions']).toStringAsFixed(0)}', Icons.remove_circle_rounded, NeonTheme.error),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          childCount: salarySheet.length,
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildInfoChip(String label, IconData icon, [Color? color]) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: (color ?? NeonTheme.bgCardLight).withOpacity(0.3),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: (color ?? NeonTheme.textSecondary).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.sp, color: color ?? NeonTheme.textSecondary),
          SizedBox(width: 4.w),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                color: color ?? NeonTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}