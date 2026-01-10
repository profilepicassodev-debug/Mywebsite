import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class NewMemberChecklistPage extends StatefulWidget {
  const NewMemberChecklistPage({super.key});

  @override
  State<NewMemberChecklistPage> createState() => _NewMemberChecklistPageState();
}

class _NewMemberChecklistPageState extends State<NewMemberChecklistPage> {
  bool _loading = true;
  List<Map<String, dynamic>> _members = [];
  String? _selectedMemberId;

  final List<Map<String, String>> _defaultChecklist = [
    {'id': 'bc', 'label': 'BC (Body Composition)'},
    {'id': 'nutrition', 'label': 'Nutrition Counselling'},
    {'id': 'workout_card', 'label': 'Workout Card'},
    {'id': 'diet_plan', 'label': 'Diet Plan'},
  ];

  @override
  void initState() {
    super.initState();
    _fetchMembers();
  }

  Future<void> _fetchMembers() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching new members...');
      final response = await api.membersApi.getAll(params: {'limit': '10000', 'page': '1'});
      print('✅ Members response: ${response.runtimeType}');
      
      List<Map<String, dynamic>> membersList = [];
      if (response is List) {
        membersList = List<Map<String, dynamic>>.from(response);
      } else if (response is Map) {
        final listData = response['data'];
        if (listData is List) {
          membersList = List<Map<String, dynamic>>.from(listData);
        }
      }
      
      // Filter members who joined in last 30 days
      final now = DateTime.now();
      final filtered = membersList.where((m) {
        final joinDate = m['join_date'] != null
            ? DateTime.tryParse(m['join_date'].toString())
            : m['created_at'] != null
                ? DateTime.tryParse(m['created_at'].toString())
                : null;
        if (joinDate == null) return false;
        final daysSinceJoin = now.difference(joinDate).inDays;
        return daysSinceJoin <= 30;
      }).toList();
      
      print('✅ Found ${filtered.length} new members');
      setState(() {
        _members = filtered;
      });
    } catch (e) {
      print('❌ Error fetching members: $e');
      Get.snackbar('Error', 'Failed to fetch members: ${e.toString()}');
    } finally {
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> _getMemberChecklist(Map<String, dynamic> member) {
    if (member['new_member_checklist'] != null && member['new_member_checklist'] is List) {
      return List<Map<String, dynamic>>.from(member['new_member_checklist']);
    }
    return _defaultChecklist.map((item) => {
      'id': item['id'],
      'label': item['label'],
      'completed': false,
    }).toList();
  }

  double _getCompletionPercentage(List<Map<String, dynamic>> checklist) {
    if (checklist.isEmpty) return 0;
    final completed = checklist.where((item) => item['completed'] == true).length;
    return (completed / checklist.length) * 100;
  }

  Future<void> _toggleChecklistItem(String memberId, String itemId) async {
    try {
      final member = _members.firstWhere((m) => (m['id'] ?? m['_id']).toString() == memberId);
      final checklist = _getMemberChecklist(member);
      final updatedChecklist = checklist.map((item) {
        if (item['id'] == itemId) {
          return {
            ...item,
            'completed': !(item['completed'] ?? false),
            'completed_date': !(item['completed'] ?? false)
                ? DateFormat('yyyy-MM-dd').format(DateTime.now())
                : null,
          };
        }
        return item;
      }).toList();

      // Update member's checklist via API
      await api.membersApi.update(memberId, {
        'new_member_checklist': updatedChecklist,
      });

      // Update local state
      setState(() {
        final index = _members.indexWhere((m) => (m['id'] ?? m['_id']).toString() == memberId);
        if (index != -1) {
          _members[index]['new_member_checklist'] = updatedChecklist;
        }
      });

      Get.snackbar('Success', 'Checklist updated!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
    } catch (e) {
      print('❌ Error updating checklist: $e');
      Get.snackbar('Error', 'Failed to update checklist: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
            : RefreshIndicator(
                onRefresh: _fetchMembers,
                color: NeonTheme.neonBlue,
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
                                Icons.checklist_rounded,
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
                                    'NEW MEMBER CHECKLIST',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Track new member tasks',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonBlue),
                              onPressed: _fetchMembers,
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
                                  accentColor: NeonTheme.neonBlue,
                                  child: Column(
                                    children: [
                                      Icon(Icons.checklist_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No new members found',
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
                                  child: _buildMemberCard(_members[index]),
                                );
                              },
                              childCount: _members.length,
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    final name = member['name'] ?? member['first_name'] ?? member['full_name'] ?? 'Unknown';
    final joinDate = member['join_date'] != null
        ? DateTime.tryParse(member['join_date'].toString())
        : member['created_at'] != null
            ? DateTime.tryParse(member['created_at'].toString())
            : null;
    
    final checklist = _getMemberChecklist(member);
    final completion = _getCompletionPercentage(checklist);
    final memberId = (member['id'] ?? member['_id']).toString();

    // Get initials for avatar
    final initials = name.isNotEmpty
        ? name.split(' ').map((n) => n.isNotEmpty ? n[0].toUpperCase() : '').take(2).join()
        : '?';

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: NeonTheme.bgCardLight, width: 1),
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
                  color: NeonTheme.neonBlue.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(28.r),
                  border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.3), width: 2),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: NeonTheme.neonBlue,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                    if (joinDate != null) ...[
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(Icons.calendar_today_rounded, size: 12.sp, color: NeonTheme.textSecondary),
                          SizedBox(width: 4.w),
                          Text(
                            'Joined: ${DateFormat('MMM dd, yyyy').format(joinDate)}',
                            style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: completion == 100 ? NeonTheme.neonGreen.withOpacity(0.15) : NeonTheme.neonOrange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Column(
                  children: [
                    Text(
                      '${completion.toInt()}%',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: completion == 100 ? NeonTheme.neonGreen : NeonTheme.neonOrange,
                      ),
                    ),
                    Text(
                      'Complete',
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: NeonTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Container(height: 1, color: NeonTheme.bgCardLight),
          SizedBox(height: 16.h),
          ...checklist.map((item) => _buildChecklistItem(memberId, item)).toList(),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(String memberId, Map<String, dynamic> item) {
    final isCompleted = item['completed'] ?? false;
    final label = item['label'] ?? item['id'] ?? 'Unknown';
    final completedDate = item['completed_date'];

    return InkWell(
      onTap: () => _toggleChecklistItem(memberId, item['id']),
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: isCompleted ? NeonTheme.neonGreen.withOpacity(0.1) : NeonTheme.bgCardLight,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isCompleted ? NeonTheme.neonGreen.withOpacity(0.3) : NeonTheme.bgCardLight,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 24.w,
              height: 24.w,
              decoration: BoxDecoration(
                color: isCompleted ? NeonTheme.neonGreen : Colors.transparent,
                border: Border.all(
                  color: isCompleted ? NeonTheme.neonGreen : NeonTheme.textSecondary,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: isCompleted
                  ? Icon(Icons.check_rounded, size: 16.sp, color: Colors.black)
                  : null,
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: isCompleted ? NeonTheme.neonGreen : Colors.white,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (completedDate != null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      'Completed: ${DateFormat('MMM dd, yyyy').format(DateTime.parse(completedDate))}',
                      style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
