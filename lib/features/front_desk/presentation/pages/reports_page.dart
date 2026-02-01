import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class FrontDeskReportsPage extends StatefulWidget {
  const FrontDeskReportsPage({super.key});

  @override
  State<FrontDeskReportsPage> createState() => _FrontDeskReportsPageState();
}

class _FrontDeskReportsPageState extends State<FrontDeskReportsPage> {
  Map<String, dynamic>? _reports;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _isLoading = true);
    try {
      print('📡 Fetching front desk reports...');
      // Backend: GET /front_desk/performance/dashboard
      final response = await api.ApiService().get('/front_desk/performance/dashboard');
      final data = api.ApiService().handleResponse(response);
      print('✅ Front desk reports response: ${data.runtimeType}');
      
      setState(() {
        _reports = data is Map ? data : <String, dynamic>{};
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error loading front desk reports: $e');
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
        setState(() {
          _reports = <String, dynamic>{};
          _isLoading = false;
        });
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

  int _getIntValue(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
            : RefreshIndicator(
                onRefresh: _loadReports,
                color: NeonTheme.neonBlue,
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
                                color: NeonTheme.info.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.analytics_rounded,
                                color: NeonTheme.info,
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
                                    'View daily reports',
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
                    // Stats Cards
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Column(
                          children: [
                            _buildStatCard(
                              'Today Enquiries',
                              '${_getIntValue(_reports?['todayEnquiries'] ?? _reports?['today_enquiries'] ?? 0)}',
                              Icons.help_outline_rounded,
                              NeonTheme.neonBlue,
                            ),
                            SizedBox(height: 12.h),
                            _buildStatCard(
                              'Today Registrations',
                              '${_getIntValue(_reports?['todayRegistrations'] ?? _reports?['today_registrations'] ?? 0)}',
                              Icons.person_add_rounded,
                              NeonTheme.neonGreen,
                            ),
                            SizedBox(height: 12.h),
                            _buildStatCard(
                              'Today Check-ins',
                              '${_getIntValue(_reports?['todayCheckins'] ?? _reports?['today_checkins'] ?? 0)}',
                              Icons.login_rounded,
                              NeonTheme.neonOrange,
                            ),
                            SizedBox(height: 12.h),
                            _buildStatCard(
                              'Today Revenue',
                              '₹${_getNumericValue(_reports?['todayRevenue'] ?? _reports?['today_revenue'] ?? 0).toStringAsFixed(0)}',
                              Icons.currency_rupee_rounded,
                              NeonTheme.neonGreen,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return PremiumStatCard(
      title: title,
      value: value,
      icon: icon,
      accentColor: color,
    );
  }
}
