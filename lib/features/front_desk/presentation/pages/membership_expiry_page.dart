import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class MembershipExpiryPage extends StatefulWidget {
  const MembershipExpiryPage({super.key});

  @override
  State<MembershipExpiryPage> createState() => _MembershipExpiryPageState();
}

class _MembershipExpiryPageState extends State<MembershipExpiryPage> {
  final ApiService _apiService = ApiService();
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
      final response = await _apiService.get('/front-desk/membership-expiry', queryParams: {
        'filter': _selectedFilter,
      });
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _expiringMembers = List<Map<String, dynamic>>.from(
            data['data'] ?? data['members'] ?? [],
          );
          _stats = Map<String, dynamic>.from(data['stats'] ?? _stats);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch expiry data');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Membership Expiry Alerts',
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
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Cards
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Today',
                          value: '${_stats['today'] ?? 0}',
                          icon: Icons.today,
                          color: AppTheme.error,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: StatCard(
                          title: 'This Month',
                          value: '${_stats['this_month'] ?? 0}',
                          icon: Icons.calendar_month,
                          color: AppTheme.warning,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Last 3 Months',
                          value: '${_stats['previous_3_months'] ?? 0}',
                          icon: Icons.history,
                          color: AppTheme.info,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: StatCard(
                          title: 'Next Month',
                          value: '${_stats['next_month'] ?? 0}',
                          icon: Icons.upcoming,
                          color: AppTheme.success,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),

                  // Filter Tabs
                  SingleChildScrollView(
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
                  SizedBox(height: 24.h),

                  // Members List
                  Text(
                    'Expiring Members',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_expiringMembers.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.check_circle_outline, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No expiring members',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._expiringMembers.map((member) => _buildMemberCard(member)),
                ],
              ),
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
      child: GlassCard(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Text(
          label,
          style: AppTheme.labelLarge.copyWith(
            color: isSelected ? AppTheme.primaryBlue : AppTheme.darkGray,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 14.sp,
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

    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryBlue.withValues(alpha: 0.3),
                      AppTheme.primaryBlue.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.person, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member['name'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'ID: ${member['member_id'] ?? member['id'] ?? 'N/A'}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              if (daysUntilExpiry != null)
                GlassBadge(
                  label: daysUntilExpiry < 0
                      ? 'Expired'
                      : daysUntilExpiry == 0
                          ? 'Today'
                          : '$daysUntilExpiry days',
                  variant: daysUntilExpiry < 0
                      ? BadgeVariant.error
                      : daysUntilExpiry == 0
                          ? BadgeVariant.warning
                          : BadgeVariant.info,
                ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Membership', member['membership_type'] ?? 'N/A'),
              _buildInfoItem('Expiry Date', expiryDate != null
                  ? DateFormat('dd MMM yyyy').format(expiryDate)
                  : 'N/A'),
            ],
          ),
          SizedBox(height: 12.h),
          GlassButton.secondary(
            label: 'Follow Up',
            icon: Icons.phone,
            onPressed: () {
              // Handle follow-up
            },
            fullWidth: true,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.labelSmall.copyWith(
            color: AppTheme.mediumGray,
            fontSize: 11.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 13.sp,
          ),
        ),
      ],
    );
  }
}

