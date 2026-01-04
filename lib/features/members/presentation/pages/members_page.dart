import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/services/api_service.dart' as api;
import 'member_details_page.dart';

class MembersPage extends StatefulWidget {
  const MembersPage({super.key});

  @override
  State<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends State<MembersPage> {
  List<Map<String, dynamic>> _members = [];
  bool _loading = true;
  String _searchQuery = '';
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    _fetchMembers();
  }

  Future<void> _fetchMembers() async {
    setState(() => _loading = true);
    try {
      final params = <String, String>{};
      if (_statusFilter != 'all') params['status'] = _statusFilter;
      
      final response = await api.membersApi.getAll(params: params);
      List<Map<String, dynamic>> membersList = [];
      
      if (response is List) {
        membersList = List<Map<String, dynamic>>.from(response);
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          final members = mapResponse['members'];
          if (members != null && members is List) {
            membersList = List<Map<String, dynamic>>.from((members as List).map((e) => e as Map<String, dynamic>));
          } else if (data != null && data is List) {
            membersList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
          }
        } catch (e) {
          membersList = [];
        }
      }
      
      setState(() {
        _members = membersList;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load members: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredMembers {
    if (_searchQuery.isEmpty) return _members;
    return _members.where((member) {
      final name = '${member['first_name'] ?? ''} ${member['last_name'] ?? ''} ${member['name'] ?? ''}'.toLowerCase();
      final phone = (member['phone'] ?? '').toString().toLowerCase();
      final email = (member['email'] ?? '').toString().toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || phone.contains(query) || email.contains(query);
    }).toList();
  }

  int get _totalMembers => _members.length;
  int get _activeMembersToday {
    final today = DateTime.now();
    return _members.where((m) {
      final lastVisit = m['last_visit'] ?? m['last_attendance'];
      if (lastVisit == null) return false;
      final visitDate = DateTime.tryParse(lastVisit.toString());
      if (visitDate == null) return false;
      return visitDate.year == today.year && visitDate.month == today.month && visitDate.day == today.day;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Members',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _fetchMembers,
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchMembers,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GlassTextField(
                      hintText: 'Search members...',
                      prefixIcon: Icons.search,
                      onChanged: (value) => setState(() => _searchQuery = value),
                    ),
                    SizedBox(height: 16.h),
                    DropdownButtonFormField<String>(
                      value: _statusFilter,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppTheme.pureWhite.withValues(alpha: 0.7),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                        ),
                      ),
                      items: ['all', 'active', 'inactive', 'expired', 'suspended']
                          .map((status) => DropdownMenuItem(
                                value: status,
                                child: Text(status.toUpperCase()),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() => _statusFilter = value ?? 'all');
                        _fetchMembers();
                      },
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'Total Members',
                            value: '$_totalMembers',
                            icon: Icons.people,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: StatCard(
                            title: 'Active Today',
                            value: '$_activeMembersToday',
                            icon: Icons.check_circle,
                            color: AppTheme.success,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      'All Members',
                      style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 16.h),
                    _filteredMembers.isEmpty
                        ? Center(
                            child: Padding(
                              padding: EdgeInsets.all(40.w),
                              child: Column(
                                children: [
                                  Icon(Icons.people_outline, size: 64.sp, color: AppTheme.mediumGray),
                                  SizedBox(height: 16.h),
                                  Text('No members found', style: AppTheme.bodyLarge),
                                ],
                              ),
                            ),
                          )
                        : Column(
                            children: _filteredMembers.map((member) {
                              final name = '${member['first_name'] ?? ''} ${member['last_name'] ?? ''} ${member['name'] ?? 'Unknown'}'.trim();
                              final status = member['status'] ?? member['membership_status'] ?? 'active';
                              final membershipType = member['membership_type'] ?? member['plan_name'] ?? 'Basic';
                              
                              return Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: GlassCard.strong(
                                  onTap: () => Get.toNamed('/member-details/${member['id']}'),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 50.w,
                                        height: 50.w,
                                        decoration: BoxDecoration(
                                          gradient: AppTheme.primaryGradient,
                                          borderRadius: BorderRadius.circular(25.r),
                                        ),
                                        child: Icon(Icons.person, color: AppTheme.pureWhite, size: 24.sp),
                                      ),
                                      SizedBox(width: 16.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(name, style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.bold)),
                                            SizedBox(height: 4.h),
                                            Text('$membershipType Member', style: AppTheme.bodySmall),
                                            if (member['phone'] != null) ...[
                                              SizedBox(height: 4.h),
                                              Text(member['phone'], style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
                                            ],
                                          ],
                                        ),
                                      ),
                                      GlassBadge(
                                        label: status.toString().toUpperCase(),
                                        variant: status == 'active' 
                                            ? BadgeVariant.success 
                                            : status == 'expired' 
                                                ? BadgeVariant.error 
                                                : BadgeVariant.defaultBadge,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                    SizedBox(height: 80.h),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24.sp),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
