import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  String _selectedReportType = 'financial';
  bool _isLoading = false;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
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
                            'View analytics and insights',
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
            // Report Type Selector
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'REPORT TYPE',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: NeonTheme.textSecondary,
                        letterSpacing: 1.5,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildReportTypePill('Financial', 'financial'),
                          SizedBox(width: 12.w),
                          _buildReportTypePill('Attendance', 'attendance'),
                          SizedBox(width: 12.w),
                          _buildReportTypePill('Membership', 'membership'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Report Section
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildReportSection(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportTypePill(String label, String value) {
    final isActive = _selectedReportType == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedReportType = value;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: NeonTheme.spacing2XL,
          vertical: NeonTheme.spacingMD,
        ),
        decoration: NeonTheme.pillButton(
          color: NeonTheme.neonGreen,
          isActive: isActive,
        ),
        child: Text(
          label.toUpperCase(),
          style: NeonTheme.labelMedium.copyWith(
            color: isActive ? Colors.black : NeonTheme.textSecondary,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildReportSection() {
    switch (_selectedReportType) {
      case 'financial':
        return _buildFinancialReports();
      case 'attendance':
        return _buildAttendanceReports();
      case 'membership':
        return _buildMembershipReports();
      default:
        return _buildFinancialReports();
    }
  }

  Widget _buildFinancialReports() {
    return FutureBuilder(
      future: _fetchFinancialReports(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
              strokeWidth: 3,
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline_rounded, size: 80.sp, color: NeonTheme.neonRed),
                SizedBox(height: NeonTheme.spacingXL),
                Text(
                  'Failed to load reports',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: NeonTheme.textSecondary,
                  ),
                ),
                SizedBox(height: NeonTheme.spacingXL),
                GestureDetector(
                  onTap: () => setState(() {}),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacing3XL, vertical: NeonTheme.spacingMD),
                    decoration: BoxDecoration(
                      color: NeonTheme.neonGreen,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: Text(
                      'RETRY',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final data = snapshot.data ?? {};
        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          color: NeonTheme.neonGreen,
          backgroundColor: NeonTheme.bgCard,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Total Revenue', _formatCurrency(data['total_revenue'] ?? data['revenue'] ?? 0), Icons.currency_rupee_rounded, NeonTheme.neonGreen)),
                    SizedBox(width: 12.w),
                    Expanded(child: _buildStatCard('This Month', _formatCurrency(data['monthly_revenue'] ?? 0), Icons.calendar_month_rounded, NeonTheme.neonBlue)),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Pending', _formatCurrency(data['pending_payments'] ?? 0), Icons.pending_rounded, NeonTheme.neonYellow)),
                    SizedBox(width: 12.w),
                    Expanded(child: _buildStatCard('Transactions', '${data['total_transactions'] ?? 0}', Icons.receipt_rounded, NeonTheme.neonPurple)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAttendanceReports() {
    return FutureBuilder(
      future: _fetchAttendanceReports(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
              strokeWidth: 3,
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline_rounded, size: 80.sp, color: NeonTheme.neonRed),
                SizedBox(height: NeonTheme.spacingXL),
                Text(
                  'Failed to load attendance reports',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: NeonTheme.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        final data = snapshot.data ?? {};
        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          color: NeonTheme.neonGreen,
          backgroundColor: NeonTheme.bgCard,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Today\'s Attendance', '${data['today_attendance'] ?? 0}', Icons.calendar_today_rounded, NeonTheme.neonBlue)),
                    SizedBox(width: 12.w),
                    Expanded(child: _buildStatCard('Monthly Average', '${data['monthly_avg'] ?? 0}', Icons.trending_up_rounded, NeonTheme.neonGreen)),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Active Members', '${data['active_members'] ?? 0}', Icons.person_rounded, NeonTheme.neonPurple)),
                    SizedBox(width: 12.w),
                    Expanded(child: _buildStatCard('Peak Hours', '${data['peak_hours'] ?? 'N/A'}', Icons.access_time_rounded, NeonTheme.neonYellow)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMembershipReports() {
    return FutureBuilder(
      future: _fetchMembershipReports(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
              strokeWidth: 3,
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline_rounded, size: 80.sp, color: NeonTheme.neonRed),
                SizedBox(height: NeonTheme.spacingXL),
                Text(
                  'Failed to load membership reports',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: NeonTheme.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        final data = snapshot.data ?? {};
        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          color: NeonTheme.neonGreen,
          backgroundColor: NeonTheme.bgCard,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Total Members', '${data['total_members'] ?? 0}', Icons.people_rounded, NeonTheme.neonBlue)),
                    SizedBox(width: 12.w),
                    Expanded(child: _buildStatCard('Active', '${data['active_members'] ?? 0}', Icons.check_circle_rounded, NeonTheme.neonGreen)),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(child: _buildStatCard('New This Month', '${data['new_members'] ?? 0}', Icons.person_add_rounded, NeonTheme.neonPurple)),
                    SizedBox(width: 12.w),
                    Expanded(child: _buildStatCard('Expiring Soon', '${data['expiring_soon'] ?? 0}', Icons.warning_rounded, NeonTheme.neonYellow)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<Map<String, dynamic>> _fetchFinancialReports() async {
    try {
      final response = await api.dashboardApi.getStats(params: {'type': 'financial'});
      return response is Map ? response : (response['data'] ?? {});
    } catch (e) {
      print('Error fetching financial reports: $e');
      return {};
    }
  }

  Future<Map<String, dynamic>> _fetchAttendanceReports() async {
    try {
      final response = await api.dashboardApi.getStats(params: {'type': 'attendance'});
      return response is Map ? response : (response['data'] ?? {});
    } catch (e) {
      print('Error fetching attendance reports: $e');
      return {};
    }
  }

  Future<Map<String, dynamic>> _fetchMembershipReports() async {
    try {
      final response = await api.dashboardApi.getStats(params: {'type': 'membership'});
      return response is Map ? response : (response['data'] ?? {});
    } catch (e) {
      print('Error fetching membership reports: $e');
      return {};
    }
  }

  String _formatCurrency(dynamic value) {
    final amount = value is int ? value.toDouble() : (value is double ? value : 0.0);
    if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '₹${amount.toStringAsFixed(0)}';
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

