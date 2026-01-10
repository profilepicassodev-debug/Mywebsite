import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  final RxBool _isLoading = true.obs;
  final RxMap<String, dynamic> _metrics = <String, dynamic>{}.obs;
  final RxList<dynamic> _memberGrowthData = <dynamic>[].obs;
  final RxList<dynamic> _revenueData = <dynamic>[].obs;
  final RxList<dynamic> _membershipDistribution = <dynamic>[].obs;
  final Rx<DateTime> _startDate = (DateTime.now().subtract(const Duration(days: 30))).obs;
  final Rx<DateTime> _endDate = DateTime.now().obs;

  @override
  void initState() {
    super.initState();
    _fetchAnalytics();
  }

  Future<void> _fetchAnalytics() async {
    _isLoading.value = true;
    try {
      final dashboardResponse = await api.analyticsApi.getDashboard(
        params: {
          'dateFrom': DateFormat('yyyy-MM-dd').format(_startDate.value),
          'dateTo': DateFormat('yyyy-MM-dd').format(_endDate.value),
        },
      );

      _metrics.value = dashboardResponse;

      // Fetch member growth metrics
      try {
        final memberGrowthResponse = await api.analyticsApi.getMetrics(
          params: {
            'dateFrom': DateFormat('yyyy-MM-dd').format(_startDate.value),
            'dateTo': DateFormat('yyyy-MM-dd').format(_endDate.value),
            'metric': 'member_growth',
          },
        );
        _memberGrowthData.value = memberGrowthResponse is List ? memberGrowthResponse : [];
      } catch (e) {
        print('Error fetching member growth: $e');
      }

      // Fetch revenue trends
      try {
        final revenueResponse = await api.analyticsApi.getMetrics(
          params: {
            'dateFrom': DateFormat('yyyy-MM-dd').format(_startDate.value),
            'dateTo': DateFormat('yyyy-MM-dd').format(_endDate.value),
            'metric': 'revenue_trends',
          },
        );
        _revenueData.value = revenueResponse is List ? revenueResponse : [];
      } catch (e) {
        print('Error fetching revenue trends: $e');
      }

      // Fetch membership distribution from members API
      try {
        final membersResponse = await api.membersApi.getAll(params: {'limit': '10000', 'page': '1'});
        List<dynamic> membersList = [];
        if (membersResponse is List) {
          membersList = membersResponse;
        } else {
          try {
            final mapResponse = membersResponse as Map;
            final data = mapResponse['data'];
            if (data != null && data is List) {
              membersList = data as List;
            }
          } catch (e) {
            membersList = [];
          }
        }
        
        // Calculate distribution by membership type
        final Map<String, int> distribution = {};
        for (var member in membersList) {
          final type = member['membershipType'] ?? member['membership_type'] ?? 'Unknown';
          distribution[type] = (distribution[type] ?? 0) + 1;
        }
        
        _membershipDistribution.value = distribution.entries.map((e) => {
          'name': e.key,
          'value': e.value,
        }).toList();
      } catch (e) {
        print('Error fetching membership distribution: $e');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load analytics: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate.value, end: _endDate.value),
    );
    if (picked != null) {
      _startDate.value = picked.start;
      _endDate.value = picked.end;
      _fetchAnalytics();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: Obx(() {
          if (_isLoading.value) {
            return Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                strokeWidth: 3,
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _fetchAnalytics,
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
                            Icons.analytics_rounded,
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
                                'ANALYTICS',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Business insights and metrics',
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _selectDateRange,
                          icon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                          tooltip: 'Select Date Range',
                        ),
                      ],
                    ),
                  ),
                ),
                // Date Range Display
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                    child: PremiumCard(
                      padding: EdgeInsets.all(20.w),
                      borderRadius: 20.0,
                      accentColor: NeonTheme.neonGreen,
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonGreen.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(Icons.calendar_today_rounded, size: 22.sp, color: NeonTheme.neonGreen),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Text(
                              '${DateFormat('MMM dd, yyyy').format(_startDate.value)} - ${DateFormat('MMM dd, yyyy').format(_endDate.value)}',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Section Header
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                    child: Text(
                      'KEY METRICS',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: NeonTheme.textSecondary,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                ),
                // Metrics Grid
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12.w,
                      mainAxisSpacing: 12.h,
                      childAspectRatio: 1.5,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final metrics = [
                          ['Total Members', '${_metrics['totalMembers'] ?? _metrics['total_members'] ?? 0}', Icons.people_rounded],
                          ['Active Members', '${_metrics['activeMembers'] ?? _metrics['active_members'] ?? 0}', Icons.check_circle],
                          ['Revenue', '₹${_metrics['revenue'] ?? _metrics['total_revenue'] ?? 0}', Icons.currency_rupee_rounded],
                          ['New Members', '${_metrics['newMembers'] ?? _metrics['new_members'] ?? 0}', Icons.person_add_rounded],
                        ];
                        if (index >= metrics.length) return SizedBox.shrink();
                        return _buildStatCard(metrics[index][0] as String, metrics[index][1] as String, metrics[index][2] as IconData, NeonTheme.neonGreen);
                      },
                      childCount: 4,
                    ),
                  ),
                ),
                // Member Growth Chart Section
                Obx(() {
                  if (_memberGrowthData.isEmpty) return SizedBox.shrink();
                  return SliverToBoxAdapter(
                    child: Container(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MEMBER GROWTH TREND',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                              color: NeonTheme.textSecondary,
                              letterSpacing: 2.0,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonBlue,
                            child: Column(
                              children: _memberGrowthData.take(12).map((item) {
                                final name = item['name'] ?? '';
                                final members = item['members'] ?? 0;
                                return Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.h),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: Text(name, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white)),
                                      ),
                                      Expanded(
                                        flex: 5,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(10.r),
                                          child: LinearProgressIndicator(
                                            value: (members as num).toDouble() / 200,
                                            backgroundColor: NeonTheme.bgCardLight,
                                            valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonBlue),
                                            minHeight: 20.h,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Text('$members', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: Colors.white)),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                // Revenue Trend
                Obx(() {
                  if (_revenueData.isEmpty) return SizedBox.shrink();
                  return SliverToBoxAdapter(
                    child: Container(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'REVENUE TREND',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                              color: NeonTheme.textSecondary,
                              letterSpacing: 2.0,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonGreen,
                            child: Column(
                              children: _revenueData.take(12).map((item) {
                                final name = item['name'] ?? '';
                                final revenue = item['revenue'] ?? 0.0;
                                return Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.h),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: Text(name, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white)),
                                      ),
                                      Expanded(
                                        flex: 5,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(10.r),
                                          child: LinearProgressIndicator(
                                            value: revenue / 200000,
                                            backgroundColor: NeonTheme.bgCardLight,
                                            valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                                            minHeight: 20.h,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Text('₹${(revenue / 1000).toStringAsFixed(1)}K', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: Colors.white)),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                // Membership Distribution
                Obx(() {
                  if (_membershipDistribution.isEmpty) return SizedBox.shrink();
                  return SliverToBoxAdapter(
                    child: Container(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MEMBERSHIP DISTRIBUTION',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                              color: NeonTheme.textSecondary,
                              letterSpacing: 2.0,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonYellow,
                            child: Column(
                              children: _membershipDistribution.map((item) {
                                final name = item['name'] ?? 'Unknown';
                                final value = item['value'] ?? 0;
                                final total = _membershipDistribution.fold<int>(0, (sum, item) => sum + ((item['value'] ?? 0) as num).toInt());
                                final percentage = total > 0 ? (value / total * 100) : 0.0;
                                return Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.h),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: Text(name, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white)),
                                      ),
                                      Expanded(
                                        flex: 5,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(10.r),
                                          child: LinearProgressIndicator(
                                            value: percentage / 100,
                                            backgroundColor: NeonTheme.bgCardLight,
                                            valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonYellow),
                                            minHeight: 20.h,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Text('$value (${percentage.toStringAsFixed(1)}%)', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: Colors.white)),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return PremiumStatCard(
      title: title,
      value: value,
      icon: icon,
      accentColor: color,
    );
  }
}

