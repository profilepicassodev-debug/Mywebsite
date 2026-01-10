import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class MembershipExpiryPage extends StatefulWidget {
  const MembershipExpiryPage({super.key});

  @override
  State<MembershipExpiryPage> createState() => _MembershipExpiryPageState();
}

class _MembershipExpiryPageState extends State<MembershipExpiryPage> {
  bool _loading = true;
  String _selectedFilter = 'today'; // today, month, previous, next
  List<Map<String, dynamic>> _expiringMembers = [];
  Map<String, dynamic> _stats = {
    'today': 0,
    'this_month': 0,
    'previous_3_months': 0,
    'next_month': 0,
  };

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching membership expiry data (filter: $_selectedFilter)...');
      final response = await api.ApiService().get('/front-desk/membership-expiry', queryParams: {
        'filter': _selectedFilter,
      });
      final data = api.ApiService().handleResponse(response);
      print('✅ Membership expiry response: ${data.runtimeType}');
      
      setState(() {
        if (data is Map) {
          final dataMap = data as Map<String, dynamic>;
          final membersData = dataMap['data'] ?? dataMap['members'] ?? [];
          if (membersData is List) {
            _expiringMembers = List<Map<String, dynamic>>.from((membersData as List).map((e) => e as Map<String, dynamic>));
          }
          final statsData = dataMap['stats'];
          if (statsData is Map) {
            _stats = Map<String, dynamic>.from(statsData as Map);
          }
        } else if (data is List) {
          _expiringMembers = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
        }
      });
      print('✅ Parsed ${_expiringMembers.length} expiring members');
    } catch (e) {
      print('❌ Error fetching expiry data: $e');
      Get.snackbar('Error', 'Failed to fetch expiry data: ${e.toString()}');
    } finally {
      setState(() => _loading = false);
    }
  }

  int _getIntValue(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Color _getDaysColor(int? days) {
    if (days == null) return NeonTheme.textSecondary;
    if (days < 0) return NeonTheme.warning;
    if (days == 0) return NeonTheme.warning;
    if (days <= 7) return NeonTheme.neonOrange;
    return NeonTheme.neonBlue;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonOrange))
            : RefreshIndicator(
                onRefresh: _fetchData,
                color: NeonTheme.neonOrange,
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
                                color: NeonTheme.neonOrange.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.event_busy_rounded,
                                color: NeonTheme.neonOrange,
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
                                    'MEMBERSHIP EXPIRY ALERTS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Track expiring memberships',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonOrange),
                              onPressed: _fetchData,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Stats Cards
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                'Today',
                                '${_getIntValue(_stats['today'])}',
                                Icons.today_rounded,
                                NeonTheme.warning,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _buildStatCard(
                                'This Month',
                                '${_getIntValue(_stats['this_month'])}',
                                Icons.calendar_month_rounded,
                                NeonTheme.neonOrange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                'Last 3 Months',
                                '${_getIntValue(_stats['previous_3_months'])}',
                                Icons.history_rounded,
                                NeonTheme.neonBlue,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _buildStatCard(
                                'Next Month',
                                '${_getIntValue(_stats['next_month'])}',
                                Icons.upcoming_rounded,
                                NeonTheme.neonGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Filter Tabs
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterTab('today', 'Today'),
                              SizedBox(width: 8.w),
                              _buildFilterTab('month', 'This Month'),
                              SizedBox(width: 8.w),
                              _buildFilterTab('previous', 'Last 3 Months'),
                              SizedBox(width: 8.w),
                              _buildFilterTab('next', 'Next Month'),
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
                          'Expiring Members',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Members List
                    _expiringMembers.isEmpty
                        ? SliverToBoxAdapter(
                            child: Container(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                              child: PremiumCard(
                                padding: EdgeInsets.all(40.w),
                                borderRadius: 20.0,
                                accentColor: NeonTheme.neonOrange,
                                child: Column(
                                  children: [
                                    Icon(Icons.check_circle_outline_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                    SizedBox(height: 20.h),
                                    Text(
                                      'No expiring members',
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w700,
                                        color: NeonTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildMemberCard(_expiringMembers[index]),
                                );
                              },
                              childCount: _expiringMembers.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(height: 12.h),
          Text(value, style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold, color: Colors.white)),
          SizedBox(height: 4.h),
          Text(title, style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildFilterTab(String filter, String label) {
    final isSelected = _selectedFilter == filter;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedFilter = filter);
        _fetchData();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? NeonTheme.neonOrange : NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? NeonTheme.neonOrange : NeonTheme.bgCardLight,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    final expiryDate = member['expiry_date'] != null
        ? DateTime.tryParse(member['expiry_date'].toString())
        : null;
    final daysUntilExpiry = expiryDate != null
        ? expiryDate.difference(DateTime.now()).inDays
        : null;
    final name = member['name'] ?? member['first_name'] ?? member['full_name'] ?? 'Unknown';
    final memberId = member['member_id'] ?? member['id'] ?? 'N/A';
    final membershipType = member['membership_type'] ?? member['plan']?['name'] ?? 'N/A';

    // Get initials for avatar
    final initials = name.isNotEmpty
        ? name.split(' ').map((n) => n.isNotEmpty ? n[0].toUpperCase() : '').take(2).join()
        : '?';

    final daysColor = _getDaysColor(daysUntilExpiry);
    final daysLabel = daysUntilExpiry == null
        ? 'N/A'
        : daysUntilExpiry < 0
            ? 'Expired'
            : daysUntilExpiry == 0
                ? 'Today'
                : '$daysUntilExpiry days';

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: daysColor.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  color: daysColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(28.r),
                  border: Border.all(color: daysColor.withOpacity(0.3), width: 2),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: daysColor,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'ID: $memberId',
                      style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: daysColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  daysLabel,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: daysColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Container(
            height: 1,
            color: NeonTheme.bgCardLight,
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Membership',
                      style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      membershipType,
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Expiry Date',
                      style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      expiryDate != null ? DateFormat('dd MMM yyyy').format(expiryDate) : 'N/A',
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          ElevatedButton(
            onPressed: () {
              // Handle follow-up
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: NeonTheme.neonOrange,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 12.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              minimumSize: Size(double.infinity, 0),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.phone_rounded, size: 18.sp),
                SizedBox(width: 8.w),
                Text('Follow Up', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
