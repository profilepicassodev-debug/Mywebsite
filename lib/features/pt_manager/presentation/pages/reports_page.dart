import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class PTManagerReportsPage extends StatefulWidget {
  const PTManagerReportsPage({super.key});

  @override
  State<PTManagerReportsPage> createState() => _PTManagerReportsPageState();
}

class _PTManagerReportsPageState extends State<PTManagerReportsPage> {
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
      print('📡 Fetching PT Manager reports...');
      final response = await api.ApiService().get('/pt_manager/reports');
      final data = api.ApiService().handleResponse(response);
      print('✅ Reports response: ${data.runtimeType}');
      
      setState(() {
        _reports = data is Map ? Map<String, dynamic>.from(data) : {};
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error fetching reports: $e');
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
          _reports = {};
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple))
            : RefreshIndicator(
                onRefresh: _loadReports,
                color: NeonTheme.neonPurple,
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
                                color: NeonTheme.neonPurple.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.assessment_rounded,
                                color: NeonTheme.neonPurple,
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
                                    'View PT Manager reports',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonPurple),
                              onPressed: _loadReports,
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
                        child: PremiumStatCard(
                          title: 'Active Sessions',
                          value: '${_reports?['activeSessions']?.toString() ?? _reports?['active_sessions']?.toString() ?? '0'}',
                          icon: Icons.fitness_center_rounded,
                          accentColor: NeonTheme.neonPurple,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: PremiumStatCard(
                          title: 'Total Revenue',
                          value: '₹${_reports?['totalRevenue']?.toString() ?? _reports?['total_revenue']?.toString() ?? '0'}',
                          icon: Icons.currency_rupee_rounded,
                          accentColor: NeonTheme.neonGreen,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: PremiumStatCard(
                          title: 'Completed Sessions',
                          value: '${_reports?['completedSessions']?.toString() ?? _reports?['completed_sessions']?.toString() ?? '0'}',
                          icon: Icons.check_circle_rounded,
                          accentColor: NeonTheme.neonGreen,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: PremiumStatCard(
                          title: 'Pending Sessions',
                          value: '${_reports?['pendingSessions']?.toString() ?? _reports?['pending_sessions']?.toString() ?? '0'}',
                          icon: Icons.pending_rounded,
                          accentColor: NeonTheme.neonYellow,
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
