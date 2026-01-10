import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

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
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _loadReports,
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
                                Icons.assessment_rounded,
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
                                    'REPORTS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'View financial reports',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonGreen),
                              onPressed: _loadReports,
                              tooltip: 'Refresh',
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Report Type Filter
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: NeonTheme.bgCardLight),
                          ),
                          child: DropdownButton<String>(
                            value: _reportType,
                            isExpanded: true,
                            underline: const SizedBox(),
                            icon: Icon(Icons.filter_list_rounded, color: NeonTheme.neonBlue),
                            dropdownColor: Colors.white,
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
                      ),
                    ),
                    // Stats Cards
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: PremiumStatCard(
                          title: 'Total Revenue',
                          value: '₹${totalRevenue.toStringAsFixed(2)}',
                          icon: Icons.currency_rupee_rounded,
                          accentColor: NeonTheme.neonGreen,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: PremiumStatCard(
                          title: 'Total Expenses',
                          value: '₹${totalExpenses.toStringAsFixed(2)}',
                          icon: Icons.remove_circle_rounded,
                          accentColor: NeonTheme.error,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: PremiumStatCard(
                          title: 'Net Profit',
                          value: '₹${netProfit.toStringAsFixed(2)}',
                          icon: Icons.trending_up_rounded,
                          accentColor: netProfit >= 0 ? NeonTheme.neonGreen : NeonTheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
