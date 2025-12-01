import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';

class SalaryPage extends StatefulWidget {
  const SalaryPage({super.key});

  @override
  State<SalaryPage> createState() => _SalaryPageState();
}

class _SalaryPageState extends State<SalaryPage> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _salaries = [];
  List<Map<String, dynamic>> _filteredSalaries = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchSalaries();
  }

  Future<void> _fetchSalaries() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/hrm/salary');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final salariesList = List<Map<String, dynamic>>.from(data is List ? data : (data['data'] ?? []));
        setState(() {
          _salaries = salariesList;
          _filteredSalaries = salariesList;
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch salaries');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredSalaries = _salaries;
      } else {
        _filteredSalaries = _salaries.where((salary) {
          final staffName = (salary['staff_name'] ?? '').toString().toLowerCase();
          final position = (salary['position'] ?? '').toString().toLowerCase();
          final amount = (salary['amount'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return staffName.contains(searchLower) || position.contains(searchLower) || amount.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Salary Management',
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
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: GlassTextField(
                    controller: TextEditingController(text: _searchQuery),
                    hintText: 'Search salaries...',
                    prefixIcon: Icons.search,
                    onChanged: _onSearchChanged,
                  ),
                ),
                Expanded(
                  child: _filteredSalaries.isEmpty
                      ? Center(
                          child: GlassCard.strong(
                            padding: EdgeInsets.all(40.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.attach_money_outlined, size: 64.sp, color: AppTheme.mediumGray),
                                SizedBox(height: 16.h),
                                Text(
                                  'No salary records found',
                                  style: AppTheme.titleMedium.copyWith(
                                    color: AppTheme.darkGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchSalaries,
                          color: AppTheme.primaryBlue,
                          child: ListView.builder(
                            itemCount: _filteredSalaries.length,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            itemBuilder: (context, index) {
                              return _buildSalaryCard(_filteredSalaries[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildSalaryCard(Map<String, dynamic> salary) {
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
            child: Icon(Icons.attach_money, color: AppTheme.success, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  salary['staff_name'] ?? 'Unknown',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Position: ${salary['position'] ?? 'N/A'}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Salary: ₹${salary['amount'] ?? '0'}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
