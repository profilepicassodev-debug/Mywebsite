import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/services/api_service.dart' as api;

class NutritionistAssignedMembersPage extends StatefulWidget {
  const NutritionistAssignedMembersPage({super.key});

  @override
  State<NutritionistAssignedMembersPage> createState() => _NutritionistAssignedMembersPageState();
}

class _NutritionistAssignedMembersPageState extends State<NutritionistAssignedMembersPage> {
  List<Map<String, dynamic>> _members = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchMembers();
  }

  Future<void> _fetchMembers() async {
    setState(() => _loading = true);
    try {
      // Get member assignments to get assigned members
      final assignmentsResponse = await api.nutritionistApi.getMemberAssignments();
      List<Map<String, dynamic>> assignmentsList = [];
      if (assignmentsResponse is List) {
        assignmentsList = (assignmentsResponse as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (assignmentsResponse is Map) {
        final data = assignmentsResponse['data'];
        if (data != null && data is List) {
          assignmentsList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }

      // Get all members to enrich assignment data
      final membersResponse = await api.membersApi.getAll(params: {'limit': '10000', 'page': '1'});
      List<Map<String, dynamic>> allMembersList = [];
      if (membersResponse is List) {
        allMembersList = (membersResponse as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (membersResponse is Map) {
        final data = membersResponse['data'];
        if (data != null && data is List) {
          allMembersList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }

      // Enrich assignments with member data
      final assignedMemberIds = assignmentsList.map((a) => a['member_id']).toSet();
      final assignedMembers = allMembersList.where((m) {
        final memberId = m['id'] ?? m['_id'];
        return assignedMemberIds.contains(memberId);
      }).toList();

      setState(() {
        _members = assignedMembers;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch assigned members: ${e.toString()}');
      setState(() {
        _members = [];
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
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
                                color: NeonTheme.neonGreen.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.people_rounded,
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
                                    'ASSIGNED MEMBERS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'View your assigned members',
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
                    // Members List
                    _members.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonGreen,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.person_outline_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No assigned members',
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
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final member = _members[index];
                                final name = member['name'] ?? member['first_name'] ?? 'Unknown';
                                final focus = member['goal'] ?? member['focus'] ?? 'General';
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: PremiumListCard(
                                    title: name,
                                    subtitle: focus,
                                    leadingIcon: Icons.person_rounded,
                                    accentColor: NeonTheme.neonGreen,
                                    onTap: () {
                                      Get.snackbar('Info', 'Member details coming soon');
                                    },
                                    padding: EdgeInsets.all(20.w),
                                  ),
                                );
                              },
                              childCount: _members.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
        ),
      ),
    );
  }
}
