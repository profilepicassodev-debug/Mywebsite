import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class TrainerAssignedMembersPage extends StatefulWidget {
  const TrainerAssignedMembersPage({super.key});

  @override
  State<TrainerAssignedMembersPage> createState() => _TrainerAssignedMembersPageState();
}

class _TrainerAssignedMembersPageState extends State<TrainerAssignedMembersPage> {
  List<Map<String, dynamic>> _members = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchMembers();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchMembers() async {
    setState(() => _loading = true);
    try {
      final response = await api.trainerApi.getActivePT();
      List<Map<String, dynamic>> membersList = [];
      if (response is List) {
        membersList = (response as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data != null && data is List) {
          membersList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _members = membersList;
      });
    } catch (e) {
      print('❌ Error fetching assigned members: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch members. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() => _members = []);
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  List<Map<String, dynamic>> get _filteredMembers {
    if (_searchQuery.isEmpty) return _members;
    final query = _searchQuery.toLowerCase();
    return _members.where((member) {
      final name = (member['member_name'] ?? member['name'] ?? '').toString().toLowerCase();
      final goal = (member['goal'] ?? member['fitness_goal'] ?? '').toString().toLowerCase();
      return name.contains(query) || goal.contains(query);
    }).toList();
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
                    // Search Section
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.bgCard,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: NeonTheme.bgCardLight),
                          ),
                          child: TextField(
                            controller: _searchController,
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search members...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonGreen, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Members List
                    _filteredMembers.isEmpty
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
                                      Icon(Icons.people_outline_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        _searchQuery.isEmpty
                                            ? 'No members assigned'
                                            : 'No matching members',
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
                                final member = _filteredMembers[index];
                                final name = member['member_name'] ?? member['name'] ?? 'Unknown';
                                final goal = member['goal'] ?? member['fitness_goal'] ?? 'No goal set';
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: PremiumListCard(
                                    title: name.toString(),
                                    subtitle: goal.toString(),
                                    leadingIcon: Icons.person_rounded,
                                    accentColor: NeonTheme.neonGreen,
                                    onTap: () {
                                      // Navigate to member details if needed
                                    },
                                    padding: EdgeInsets.all(20.w),
                                  ),
                                );
                              },
                              childCount: _filteredMembers.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }
}


