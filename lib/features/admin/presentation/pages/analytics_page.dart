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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: Text(
          'ANALYTICS',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontSize: 18.sp,
            letterSpacing: 2.0,
          ),
        ),
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _selectDateRange,
            icon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonGreen, size: 24.sp),
            tooltip: 'Select Date Range',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchAnalytics,
        color: NeonTheme.neonGreen,
        backgroundColor: NeonTheme.bgCard,
        child: Obx(() {
          if (_isLoading.value) {
            return Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                strokeWidth: 3,
              ),
            );
          }

          return SingleChildScrollView(
                    padding: EdgeInsets.all(NeonTheme.spacingXL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date Range Display
                Container(
                  padding: EdgeInsets.all(NeonTheme.spacingLG),
                  margin: EdgeInsets.only(bottom: NeonTheme.spacingXL),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(NeonTheme.spacingMD),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(Icons.calendar_today_rounded, size: 22.sp, color: NeonTheme.neonGreen),
                      ),
                      SizedBox(width: NeonTheme.spacingMD),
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

                // Metrics Cards
                Text(
                  'KEY METRICS',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                    color: NeonTheme.textSecondary,
                    letterSpacing: 2.0,
                  ),
                ),
                SizedBox(height: NeonTheme.spacingLG),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 12.h,
                  childAspectRatio: 1.5,
                  children: [
                    _buildStatCard(
                      'Total Members',
                      '${_metrics['totalMembers'] ?? _metrics['total_members'] ?? 0}',
                      Icons.people_rounded,
                      NeonTheme.neonBlue,
                    ),
                    _buildStatCard(
                      'Active Members',
                      '${_metrics['activeMembers'] ?? _metrics['active_members'] ?? 0}',
                      Icons.check_circle_rounded,
                      NeonTheme.neonGreen,
                    ),
                    _buildStatCard(
                      'New Members',
                      '${_metrics['newMembers'] ?? _metrics['new_members'] ?? 0}',
                      Icons.person_add_rounded,
                      NeonTheme.neonPurple,
                    ),
                    _buildStatCard(
                      'Revenue',
                      '₹${((_metrics['revenue'] ?? 0.0) / 1000).toStringAsFixed(1)}K',
                      Icons.currency_rupee_rounded,
                      NeonTheme.neonGreen,
                    ),
                    _buildStatCard(
                      'Attendance Rate',
                      '${_metrics['attendanceRate'] ?? _metrics['attendance_rate'] ?? 0.0}%',
                      Icons.trending_up_rounded,
                      NeonTheme.neonYellow,
                    ),
                  ],
                ),

              SizedBox(height: NeonTheme.spacing3XL),

                SizedBox(height: NeonTheme.spacing3XL),

                // Member Growth Chart
                if (_memberGrowthData.isNotEmpty) ...[
                  Text(
                    'MEMBER GROWTH TREND',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: NeonTheme.textSecondary,
                      letterSpacing: 2.0,
                    ),
                  ),
                  SizedBox(height: NeonTheme.spacingLG),
                  Container(
                    padding: EdgeInsets.all(NeonTheme.spacingXL),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Column(
                      children: [
                        ..._memberGrowthData.take(12).map((item) {
                          final name = item['name'] ?? '';
                          final members = item['members'] ?? 0;
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    name,
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 5,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10.r),
                                    child: LinearProgressIndicator(
                                      value: members / 200,
                                      backgroundColor: NeonTheme.bgCardLight,
                                      valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonBlue),
                                      minHeight: 20.h,
                                    ),
                                  ),
                                ),
                                SizedBox(width: NeonTheme.spacingMD),
                                Text(
                                  '$members',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                  SizedBox(height: NeonTheme.spacing3XL),
                ],

                // Revenue Trend
                if (_revenueData.isNotEmpty) ...[
                  Text(
                    'REVENUE TREND',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: NeonTheme.textSecondary,
                      letterSpacing: 2.0,
                    ),
                  ),
                  SizedBox(height: NeonTheme.spacingLG),
                  Container(
                    padding: EdgeInsets.all(NeonTheme.spacingXL),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Column(
                      children: [
                        ..._revenueData.take(12).map((item) {
                          final name = item['name'] ?? '';
                          final revenue = item['revenue'] ?? 0.0;
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    name,
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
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
                                SizedBox(width: NeonTheme.spacingMD),
                                Text(
                                  '₹${(revenue / 1000).toStringAsFixed(1)}K',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                  SizedBox(height: NeonTheme.spacing3XL),
                ],

                // Membership Distribution
                if (_membershipDistribution.isNotEmpty) ...[
                  Text(
                    'MEMBERSHIP DISTRIBUTION',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: NeonTheme.textSecondary,
                      letterSpacing: 2.0,
                    ),
                  ),
                  SizedBox(height: NeonTheme.spacingLG),
                  Container(
                    padding: EdgeInsets.all(NeonTheme.spacingXL),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Column(
                      children: [
                        ..._membershipDistribution.map((item) {
                          final name = item['name'] ?? 'Unknown';
                          final value = item['value'] ?? 0;
                          final total = _membershipDistribution.fold<int>(0, (sum, item) => sum + ((item['value'] ?? 0) as num).toInt());
                          final percentage = total > 0 ? (value / total * 100) : 0.0;
                          
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    name,
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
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
                                SizedBox(width: NeonTheme.spacingMD),
                                Text(
                                  '$value (${percentage.toStringAsFixed(1)}%)',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ],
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

