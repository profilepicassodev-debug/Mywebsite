import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class AdminReportsMembershipPage extends StatefulWidget {
  const AdminReportsMembershipPage({super.key});

  @override
  State<AdminReportsMembershipPage> createState() => _AdminReportsMembershipPageState();
}

class _AdminReportsMembershipPageState extends State<AdminReportsMembershipPage> {
  final RxList<dynamic> _members = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;

  @override
  void initState() {
    super.initState();
    _fetchMembers();
  }

  Future<void> _fetchMembers() async {
    _isLoading.value = true;
    try {
      final response = await api.membersApi.getAll(params: {'limit': '10000', 'page': '1'});
      if (response is List) {
        _members.value = response;
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          _members.value = data != null && data is List ? data : <dynamic>[];
        } catch (e) {
          _members.value = <dynamic>[];
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch members: $e');
    } finally {
      _isLoading.value = false;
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

          // Calculate statistics
          final totalMembers = _members.length;
          final activeMembers = _members.where((m) => m['status'] == 'active' || m['membership_status'] == 'active').length;
          final expiredMembers = _members.where((m) => m['status'] == 'expired' || m['membership_status'] == 'expired').length;
          final pendingMembers = _members.where((m) => m['status'] == 'pending' || m['membership_status'] == 'pending').length;

          // Group by membership type
          final Map<String, int> typeDistribution = {};
          for (var member in _members) {
            final type = member['membershipType'] ?? member['membership_type'] ?? 'Unknown';
            typeDistribution[type] = (typeDistribution[type] ?? 0) + 1;
          }

          return RefreshIndicator(
            onRefresh: _fetchMembers,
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
                            color: NeonTheme.neonBlue.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.people_rounded,
                            color: NeonTheme.neonBlue,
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
                                'MEMBERSHIP REPORTS',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'View membership analytics',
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
                // Stats Grid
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
                        final stats = [
                          ['Total Members', '$totalMembers', Icons.people_rounded, NeonTheme.neonBlue],
                          ['Active', '$activeMembers', Icons.check_circle_rounded, NeonTheme.neonGreen],
                          ['Expired', '$expiredMembers', Icons.person_remove_rounded, NeonTheme.neonRed],
                          ['Pending', '$pendingMembers', Icons.person_outline_rounded, NeonTheme.neonYellow],
                        ];
                        if (index >= stats.length) return SizedBox.shrink();
                        return _buildStatCard(stats[index][0] as String, stats[index][1] as String, stats[index][2] as IconData, stats[index][3] as Color);
                      },
                      childCount: 4,
                    ),
                  ),
                ),
                // Membership Type Distribution
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MEMBERSHIP TYPE DISTRIBUTION',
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
                            children: typeDistribution.entries.map((entry) {
                              final type = entry.key;
                              final count = entry.value;
                              final percentage = totalMembers > 0 ? (count / totalMembers * 100) : 0.0;
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.h),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          type.toString().toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          '$count (${percentage.toStringAsFixed(1)}%)',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w700,
                                            color: NeonTheme.neonGreen,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8.h),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4.r),
                                      child: LinearProgressIndicator(
                                        value: percentage / 100,
                                        backgroundColor: NeonTheme.bgCardLight,
                                        valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonBlue),
                                        minHeight: 8.h,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Section Header
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                    child: Text(
                      'RECENT MEMBERS',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: NeonTheme.textSecondary,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                ),
                // Recent Members List
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index >= _members.take(10).length) return SizedBox.shrink();
                      return Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: _buildMemberCard(_members[index]),
                      );
                    },
                    childCount: _members.take(10).length,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(NeonTheme.spacingLG),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(NeonTheme.spacingMD),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 22.sp),
          ),
          SizedBox(height: NeonTheme.spacingMD),
          Text(
            value,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            title,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: NeonTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    final name = member['name'] ?? member['first_name'] ?? 'Unknown';
    final membershipType = member['membershipType'] ?? member['membership_type'] ?? 'Unknown';
    final status = member['status'] ?? member['membership_status'] ?? 'Unknown';
    final joinDate = member['joinDate'] ?? member['join_date'] ?? member['created_at'] ?? '';

    String formatDate(dynamic date) {
      if (date == null) return 'N/A';
      try {
        return DateFormat('MMM dd, yyyy').format(DateTime.parse(date.toString()));
      } catch (e) {
        return date.toString();
      }
    }

    Color statusColor;
    IconData statusIcon;
    switch (status.toString().toLowerCase()) {
      case 'active':
        statusColor = NeonTheme.neonGreen;
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'expired':
        statusColor = NeonTheme.neonRed;
        statusIcon = Icons.person_remove_rounded;
        break;
      default:
        statusColor = NeonTheme.neonYellow;
        statusIcon = Icons.person_outline_rounded;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: name.toString(),
        subtitle: '$membershipType • ${formatDate(joinDate)}',
        trailing: status.toString().toUpperCase(),
        leadingIcon: statusIcon,
        accentColor: statusColor,
        padding: EdgeInsets.all(NeonTheme.spacingLG),
      ),
    );
  }

  Widget _buildMemberCardOld(Map<String, dynamic> member) {
    final name = member['name'] ?? member['first_name'] ?? 'Unknown';
    final membershipType = member['membershipType'] ?? member['membership_type'] ?? 'Unknown';
    final status = member['status'] ?? member['membership_status'] ?? 'Unknown';
    final joinDate = member['joinDate'] ?? member['join_date'] ?? member['created_at'] ?? '';

    String formatDate(dynamic date) {
      if (date == null) return 'N/A';
      try {
        return DateFormat('MMM dd, yyyy').format(DateTime.parse(date.toString()));
      } catch (e) {
        return date.toString();
      }
    }

    Color statusColor;
    switch (status.toString().toLowerCase()) {
      case 'active':
        statusColor = NeonTheme.neonGreen;
        break;
      case 'expired':
        statusColor = NeonTheme.neonRed;
        break;
      default:
        statusColor = NeonTheme.neonYellow;
    }

    return Container(
      margin: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      padding: EdgeInsets.all(NeonTheme.spacingLG),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: statusColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: NeonTheme.neonBlue.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.person_rounded, color: NeonTheme.neonBlue, size: 24.sp),
          ),
          SizedBox(width: NeonTheme.spacingLG),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: NeonTheme.spacingSM),
                Text(
                  '$membershipType Member',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: NeonTheme.textSecondary,
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 12.sp, color: NeonTheme.textTertiary),
                    SizedBox(width: NeonTheme.spacingSM),
                    Text(
                      'Joined: ${formatDate(joinDate)}',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: NeonTheme.textTertiary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingMD, vertical: NeonTheme.spacingSM),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(100.r),
              border: Border.all(color: statusColor.withOpacity(0.4), width: 1),
            ),
            child: Text(
              status.toString().toUpperCase(),
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w800,
                color: statusColor,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

