import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class DepartmentSalesReportPage extends StatefulWidget {
  const DepartmentSalesReportPage({super.key});

  @override
  State<DepartmentSalesReportPage> createState() => _DepartmentSalesReportPageState();
}

class _DepartmentSalesReportPageState extends State<DepartmentSalesReportPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  List<Map<String, dynamic>> _sales = [];
  String _selectedDepartment = 'all';
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = DateTime(now.year, now.month + 1, 0);
    _fetchSales();
  }

  Future<void> _fetchSales() async {
    setState(() => _loading = true);
    try {
      Map<String, String>? params;
      if (_startDate != null && _endDate != null) {
        params = {
          'dateFrom': DateFormat('yyyy-MM-dd').format(_startDate!),
          'dateTo': DateFormat('yyyy-MM-dd').format(_endDate!),
        };
      }
      if (_selectedDepartment != 'all') {
        params = {...?params, 'department': _selectedDepartment};
      }

      final response = await _apiService.get('/accountant/department-sales', queryParams: params);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _sales = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch sales');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalSales = _sales.fold<double>(0, (sum, s) => sum + (double.tryParse(s['amount']?.toString() ?? '0') ?? 0));

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Department Sales Report',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.pureBlack),
          onPressed: () => Get.back(),
        ),
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCard.strong(
                    padding: EdgeInsets.all(20.w),
                    margin: EdgeInsets.only(bottom: 16.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Filters',
                          style: AppTheme.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 16.sp,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        DropdownButtonFormField<String>(
                          value: _selectedDepartment,
                          decoration: InputDecoration(
                            labelText: 'Department',
                            prefixIcon: Icon(Icons.business),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          items: [
                            DropdownMenuItem(value: 'all', child: Text('All Departments')),
                            DropdownMenuItem(value: 'front_desk', child: Text('Front Desk')),
                            DropdownMenuItem(value: 'fitness', child: Text('Fitness')),
                            DropdownMenuItem(value: 'nutrition', child: Text('Nutrition')),
                            DropdownMenuItem(value: 'massage', child: Text('Massage')),
                            DropdownMenuItem(value: 'cafe', child: Text('Cafe')),
                          ],
                          onChanged: (value) {
                            setState(() => _selectedDepartment = value ?? 'all');
                            _fetchSales();
                          },
                        ),
                        SizedBox(height: 16.h),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: _startDate ?? DateTime.now(),
                                    firstDate: DateTime.now().subtract(Duration(days: 365)),
                                    lastDate: DateTime.now(),
                                  );
                                  if (date != null) {
                                    setState(() {
                                      _startDate = date;
                                      _fetchSales();
                                    });
                                  }
                                },
                                child: GlassTextField(
                                  label: 'Start Date',
                                  controller: TextEditingController(
                                    text: _startDate != null
                                        ? DateFormat('yyyy-MM-dd').format(_startDate!)
                                        : '',
                                  ),
                                  hintText: 'Select date',
                                  prefixIcon: Icons.calendar_today,
                                  enabled: false,
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: GestureDetector(
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: _endDate ?? DateTime.now(),
                                    firstDate: _startDate ?? DateTime.now().subtract(Duration(days: 365)),
                                    lastDate: DateTime.now(),
                                  );
                                  if (date != null) {
                                    setState(() {
                                      _endDate = date;
                                      _fetchSales();
                                    });
                                  }
                                },
                                child: GlassTextField(
                                  label: 'End Date',
                                  controller: TextEditingController(
                                    text: _endDate != null
                                        ? DateFormat('yyyy-MM-dd').format(_endDate!)
                                        : '',
                                  ),
                                  hintText: 'Select date',
                                  prefixIcon: Icons.calendar_today,
                                  enabled: false,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  StatCard(
                    title: 'Total Sales',
                    value: '₹${totalSales.toStringAsFixed(0)}',
                    icon: Icons.trending_up,
                    color: AppTheme.success,
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'Sales by Department',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_sales.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.bar_chart_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No sales data',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._sales.map((sale) => _buildSaleCard(sale)),
                ],
              ),
            ),
    );
  }

  Widget _buildSaleCard(Map<String, dynamic> sale) {
    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.success.withValues(alpha: 0.3),
                  AppTheme.success.withValues(alpha: 0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.business, color: AppTheme.success, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sale['department'] ?? 'Unknown',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '${sale['count'] ?? 0} transactions',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '₹${sale['amount'] ?? '0'}',
            style: AppTheme.titleMedium.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 18.sp,
              color: AppTheme.success,
            ),
          ),
        ],
      ),
    );
  }
}

