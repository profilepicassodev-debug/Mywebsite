import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class AccountantReportsPage extends StatefulWidget {
  const AccountantReportsPage({super.key});

  @override
  State<AccountantReportsPage> createState() => _AccountantReportsPageState();
}

class _AccountantReportsPageState extends State<AccountantReportsPage> {
  Map<String, dynamic>? _reports;
  bool _isLoading = true;
  String _reportType = 'revenue';

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _isLoading = true);
    try {
      print('📡 Fetching reports (type: $_reportType)...');
      final response = await api.accountantApi.getReports(
        params: {'report_type': _reportType},
      );
      print('✅ Reports response: ${response.runtimeType}');
      
      setState(() {
        _reports = response is Map ? response : <String, dynamic>{};
        print('✅ Parsed reports data: ${_reports?.keys}');
      });
    } catch (e) {
      print('❌ Error loading reports: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to load reports. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() => _reports = {});
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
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
    final totalRevenue = _getNumericValue(_reports?['total'] ?? _reports?['totalRevenue']);
    final totalExpenses = _getNumericValue(_reports?['total'] ?? _reports?['totalExpenses']);
    final netProfit = totalRevenue - totalExpenses;

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Reports', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _loadReports,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : RefreshIndicator(
              onRefresh: _loadReports,
              color: NeonTheme.neonGreen,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(16.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: DropdownButton<String>(
                        value: _reportType,
                        isExpanded: true,
                        underline: SizedBox(),
                        icon: Icon(Icons.filter_list_rounded, color: NeonTheme.neonBlue),
                        items: const [
                          DropdownMenuItem(value: 'revenue', child: Text('Revenue Report')),
                          DropdownMenuItem(value: 'expenses', child: Text('Expenses Report')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _reportType = value ?? 'revenue';
                          });
                          _loadReports();
                        },
                        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                      ),
                    ),
                    _buildStatCard(
                      'Total Revenue',
                      '₹${totalRevenue.toStringAsFixed(2)}',
                      Icons.currency_rupee_rounded,
                      NeonTheme.neonGreen,
                    ),
                    SizedBox(height: 12.h),
                    _buildStatCard(
                      'Total Expenses',
                      '₹${totalExpenses.toStringAsFixed(2)}',
                      Icons.remove_circle_rounded,
                      NeonTheme.error,
                    ),
                    SizedBox(height: 12.h),
                    _buildStatCard(
                      'Net Profit',
                      '₹${netProfit.toStringAsFixed(2)}',
                      Icons.trending_up_rounded,
                      netProfit >= 0 ? NeonTheme.neonGreen : NeonTheme.error,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 28.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
