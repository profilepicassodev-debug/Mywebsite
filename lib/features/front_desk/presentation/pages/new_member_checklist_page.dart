import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class NewMemberChecklistPage extends StatefulWidget {
  const NewMemberChecklistPage({super.key});

  @override
  State<NewMemberChecklistPage> createState() => _NewMemberChecklistPageState();
}

class _NewMemberChecklistPageState extends State<NewMemberChecklistPage> {
  final ApiService _apiService = ApiService();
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
      final response = await _apiService.get('/members');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final allMembers = List<Map<String, dynamic>>.from(
          data['data'] ?? data ?? [],
        );
        // Filter members who joined in last 30 days
        final now = DateTime.now();
        setState(() {
          _members = allMembers.where((m) {
            final joinDate = m['join_date'] != null
                ? DateTime.tryParse(m['join_date'].toString())
                : m['created_at'] != null
                    ? DateTime.tryParse(m['created_at'].toString())
                    : null;
            if (joinDate == null) return false;
            final daysSinceJoin = now.difference(joinDate).inDays;
            return daysSinceJoin <= 30;
          }).toList();
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch members');
    } finally {
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> _getMemberChecklist(Map<String, dynamic> member) {
    if (member['new_member_checklist'] != null) {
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
      final member = _members.firstWhere((m) => (m['id'] ?? m['_id']) == memberId);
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

      final response = await _apiService.patch(
        '/members/$memberId',
        body: {'new_member_checklist': updatedChecklist},
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Checklist updated');
        _fetchMembers();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to update checklist');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'New Member Checklist',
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
          : _members.isEmpty
              ? Center(
                  child: GlassCard.strong(
                    padding: EdgeInsets.all(40.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.checklist, size: 64.sp, color: AppTheme.mediumGray),
                        SizedBox(height: 16.h),
                        Text(
                          'No new members',
                          style: AppTheme.titleMedium.copyWith(
                            color: AppTheme.darkGray,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'No members found who joined in the last 30 days',
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.mediumGray,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'New Members (Last 30 Days)',
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.sp,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      ..._members.map((member) => _buildMemberCard(member)),
                    ],
                  ),
                ),
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    final checklist = _getMemberChecklist(member);
    final completionPercentage = _getCompletionPercentage(checklist);
    final memberId = member['id'] ?? member['_id'] ?? '';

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
                      'ID: ${member['member_id'] ?? memberId}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  '${completionPercentage.toInt()}%',
                  style: AppTheme.labelMedium.copyWith(
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Divider(),
          SizedBox(height: 16.h),
          ...checklist.map((item) => _buildChecklistItem(memberId, item)),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(String memberId, Map<String, dynamic> item) {
    final isCompleted = item['completed'] == true;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: GestureDetector(
        onTap: () => _toggleChecklistItem(memberId, item['id']),
        child: Row(
          children: [
            Container(
              width: 24.w,
              height: 24.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted ? AppTheme.success : AppTheme.mediumGray,
                  width: 2,
                ),
                color: isCompleted ? AppTheme.success : Colors.transparent,
              ),
              child: isCompleted
                  ? Icon(Icons.check, color: AppTheme.pureWhite, size: 16.sp)
                  : null,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['label'] ?? '',
                    style: AppTheme.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                      color: isCompleted ? AppTheme.mediumGray : AppTheme.pureBlack,
                    ),
                  ),
                  if (isCompleted && item['completed_date'] != null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      'Completed: ${item['completed_date']}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.mediumGray,
                        fontSize: 11.sp,
                      ),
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

