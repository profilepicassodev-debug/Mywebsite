import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class MemberAssignmentPage extends StatefulWidget {
  const MemberAssignmentPage({super.key});

  @override
  State<MemberAssignmentPage> createState() => _MemberAssignmentPageState();
}

class _MemberAssignmentPageState extends State<MemberAssignmentPage> {
  List<Map<String, dynamic>> _assignments = [];
  List<Map<String, dynamic>> _filteredAssignments = [];
  bool _loading = true;
  String _membershipFilter = 'all'; // 'all', 'gold', 'silver'
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchAssignments();
    _searchController.addListener(() {
      _onSearchChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchAssignments() async {
    setState(() => _loading = true);
    try {
      // Adjust endpoint as per your API
      final response = await api.membersApi.getAll(params: {'limit': '10000', 'page': '1'});
      List<Map<String, dynamic>> assignmentsList = [];
      if (response is List) {
        assignmentsList = (response as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final data = response['data'];
        if (data != null && data is List) {
          assignmentsList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _assignments = assignmentsList;
        _applyFilters();
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch assignments');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String query) {
    _applyFilters();
  }

  void _applyFilters() {
    setState(() {
      var filtered = List<Map<String, dynamic>>.from(_assignments);

      // Apply search filter
      if (_searchController.text.isNotEmpty) {
        final searchLower = _searchController.text.toLowerCase();
        filtered = filtered.where((assignment) {
          final memberName = (assignment['member_name'] ?? assignment['name'] ?? '').toString().toLowerCase();
          final assignedDate = (assignment['assigned_date'] ?? assignment['created_at'] ?? '').toString().toLowerCase();
          return memberName.contains(searchLower) || assignedDate.contains(searchLower);
        }).toList();
      }

      // Apply membership filter
      if (_membershipFilter != 'all') {
        filtered = filtered.where((assignment) {
          final membershipType = (assignment['membership_type'] ?? 'silver').toString().toLowerCase();
          return membershipType == _membershipFilter.toLowerCase();
        }).toList();
      }

      _filteredAssignments = filtered;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchAssignments,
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
                                color: NeonTheme.neonPurple.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.person_add_rounded,
                                color: NeonTheme.neonPurple,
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
                                    'MEMBER ASSIGNMENTS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'View member assignments',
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
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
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
                              hintText: 'Search assignments...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonPurple, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Filter Buttons
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildFilterButton('All', 'all'),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: _buildFilterButton('Gold', 'gold'),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: _buildFilterButton('Silver', 'silver'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Assignments List
                    _filteredAssignments.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonPurple,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.person_add_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No assignments found',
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
                                  child: _buildAssignmentCard(_filteredAssignments[index]),
                                );
                              },
                              childCount: _filteredAssignments.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildFilterButton(String label, String value) {
    final isSelected = _membershipFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _membershipFilter = value;
          _applyFilters();
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: isSelected
              ? (value == 'gold' ? Colors.amber.withOpacity(0.3) : value == 'silver' ? Colors.grey.withOpacity(0.3) : NeonTheme.neonPurple.withOpacity(0.3))
              : NeonTheme.bgCardLight,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected
                ? (value == 'gold' ? Colors.amber : value == 'silver' ? Colors.grey : NeonTheme.neonPurple)
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : NeonTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAssignmentCard(Map<String, dynamic> assignment) {
    final memberName = assignment['member_name'] ?? assignment['name'] ?? 'Unknown';
    final assignedDate = assignment['assigned_date'] ?? assignment['created_at'] ?? 'N/A';
    final membershipType = (assignment['membership_type'] ?? 'silver').toString();
    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 15.0,
      accentColor: NeonTheme.neonPurple,
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: NeonTheme.neonPurple.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.person_add_rounded, color: NeonTheme.neonPurple, size: 24.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        memberName,
                        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: membershipType.toLowerCase() == 'gold' ? Colors.amber.withOpacity(0.3) : Colors.grey.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        membershipType.toUpperCase() == 'GOLD' ? 'Gold' : 'Silver',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  'Assigned: $assignedDate',
                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
