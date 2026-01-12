import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class PendingMembersPage extends StatefulWidget {
  const PendingMembersPage({super.key});

  @override
  State<PendingMembersPage> createState() => _PendingMembersPageState();
}

class _PendingMembersPageState extends State<PendingMembersPage> {
  List<Map<String, dynamic>> _pendingMembers = [];
  List<Map<String, dynamic>> _filteredMembers = [];
  bool _loading = true;
  String _membershipFilter = 'all'; // 'all', 'gold', 'silver'
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchPendingMembers();
    _searchController.addListener(() {
      _onSearchChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchPendingMembers() async {
    setState(() => _loading = true);
    try {
      final response = await api.nutritionistApi.getPendingMembers();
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
        _pendingMembers = membersList;
        _filteredMembers = membersList;
      });
    } catch (e) {
      print('❌ Error fetching pending members: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch pending members. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _pendingMembers = [];
          _filteredMembers = [];
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _onSearchChanged(String query) {
    _applyFilters(query, _membershipFilter);
  }

  void _applyFilters(String query, String membershipFilter) {
    setState(() {
      var filtered = _pendingMembers;
      
      // Apply membership filter
      if (membershipFilter != 'all') {
        filtered = filtered.where((member) {
          final membershipType = (member['membership_type'] ?? '').toString().toLowerCase();
          return membershipType == membershipFilter.toLowerCase();
        }).toList();
      }
      
      // Apply search filter
      if (query.isNotEmpty) {
        filtered = filtered.where((member) {
          final name = (member['name'] ?? '').toString().toLowerCase();
          final email = (member['email'] ?? '').toString().toLowerCase();
          final phone = (member['phone'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return name.contains(searchLower) || email.contains(searchLower) || phone.contains(searchLower);
        }).toList();
      }
      
      _filteredMembers = filtered;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(color: NeonTheme.neonGreen),
              )
            : RefreshIndicator(
                onRefresh: _fetchPendingMembers,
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
                                color: NeonTheme.neonYellow.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.pending_actions_rounded,
                                color: NeonTheme.neonYellow,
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
                                    'PENDING MEMBERS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Members awaiting assignment',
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
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonYellow, size: 22.sp),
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
                                  accentColor: NeonTheme.neonYellow,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.person_outline_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No pending members found',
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
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildMemberCard(_filteredMembers[index]),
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

  Widget _buildFilterChip(String label, String value, IconData icon) {
    final isSelected = _membershipFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _membershipFilter = value;
        });
        _applyFilters(_searchController.text, value);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? NeonTheme.neonYellow : Colors.transparent,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16.sp, color: isSelected ? Colors.black : NeonTheme.textSecondary),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.black : NeonTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 20.0,
      accentColor: NeonTheme.neonYellow,
      enableGlow: true,
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: NeonTheme.neonYellow.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.person_rounded, color: NeonTheme.neonYellow, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member['name'] ?? 'Unknown',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.h),
                Text(
                  member['email'] ?? '',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: NeonTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Text(
                  member['phone'] ?? '',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: NeonTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await api.nutritionistApi.assignPendingMember(member['id'] ?? member['_id']);
                Get.snackbar('Success', 'Member assigned successfully', backgroundColor: NeonTheme.neonGreen, colorText: Colors.black);
                _fetchPendingMembers();
              } catch (e) {
                Get.snackbar('Error', 'Failed to assign member: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: NeonTheme.neonGreen,
              foregroundColor: Colors.black,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            child: Text('Assign', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
