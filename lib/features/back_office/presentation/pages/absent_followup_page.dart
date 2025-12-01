import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class AbsentFollowUpPage extends StatefulWidget {
  const AbsentFollowUpPage({super.key});

  @override
  State<AbsentFollowUpPage> createState() => _AbsentFollowUpPageState();
}

class _AbsentFollowUpPageState extends State<AbsentFollowUpPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _absentMembers = [];
  List<Map<String, dynamic>> _followUps = [];
  String? _selectedMemberId;
  final _formKey = GlobalKey<FormState>();
  final _remarksController = TextEditingController();
  DateTime? _callDate;
  String _callTime = '';
  String _outcome = 'contacted';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/back-office/absent-followup');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _absentMembers = List<Map<String, dynamic>>.from(data['absent_members'] ?? []);
          _followUps = List<Map<String, dynamic>>.from(data['follow_ups'] ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch data');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createFollowUp() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMemberId == null) {
      Get.snackbar('Error', 'Please select a member');
      return;
    }
    if (_callDate == null) {
      Get.snackbar('Error', 'Please select call date');
      return;
    }

    try {
      final response = await _apiService.post(
        '/back-office/absent-followup',
        body: {
          'member_id': _selectedMemberId,
          'call_date': _callDate!.toIso8601String().split('T')[0],
          'call_time': _callTime,
          'remarks': _remarksController.text,
          'outcome': _outcome,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Follow-up recorded');
        setState(() {
          _showForm = false;
          _selectedMemberId = null;
          _remarksController.clear();
          _callDate = null;
          _callTime = '';
        });
        _fetchData();
      } else {
        Get.snackbar('Error', 'Failed to record follow-up');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to record follow-up');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Absent Follow-up',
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
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: AppTheme.primaryBlue),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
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
                  StatCard(
                    title: 'Absent Members',
                    value: '${_absentMembers.length}',
                    icon: Icons.person_off,
                    color: AppTheme.warning,
                  ),
                  SizedBox(height: 24.h),
                  if (_showForm)
                    GlassCard.strong(
                      padding: EdgeInsets.all(20.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Record Follow-up',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            DropdownButtonFormField<String>(
                              value: _selectedMemberId,
                              decoration: InputDecoration(
                                labelText: 'Member *',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: _absentMembers.map((m) => DropdownMenuItem(
                                value: m['id']?.toString() ?? m['_id']?.toString(),
                                child: Text('${m['name'] ?? 'Unknown'} (${m['days_absent'] ?? 0} days)'),
                              )).toList(),
                              onChanged: (value) => setState(() => _selectedMemberId = value),
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime.now().subtract(Duration(days: 30)),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setState(() => _callDate = date);
                                }
                              },
                              child: GlassTextField(
                                label: 'Call Date *',
                                controller: TextEditingController(
                                  text: _callDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_callDate!)
                                      : '',
                                ),
                                hintText: 'Select date',
                                prefixIcon: Icons.calendar_today,
                                enabled: false,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Call Time',
                              controller: TextEditingController(text: _callTime),
                              hintText: 'e.g., 10:00 AM',
                              prefixIcon: Icons.access_time,
                              onChanged: (value) => setState(() => _callTime = value),
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _outcome,
                              decoration: InputDecoration(
                                labelText: 'Outcome',
                                prefixIcon: Icon(Icons.check_circle),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'contacted', child: Text('Contacted')),
                                DropdownMenuItem(value: 'not_contacted', child: Text('Not Contacted')),
                                DropdownMenuItem(value: 'interested', child: Text('Interested')),
                                DropdownMenuItem(value: 'not_interested', child: Text('Not Interested')),
                              ],
                              onChanged: (value) => setState(() => _outcome = value ?? 'contacted'),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Remarks *',
                              controller: _remarksController,
                              hintText: 'Enter remarks',
                              prefixIcon: Icons.note,
                              maxLines: 4,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Record',
                                    onPressed: _createFollowUp,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: GlassButton.secondary(
                                    label: 'Cancel',
                                    onPressed: () => setState(() => _showForm = false),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  Text(
                    'Absent Members (3+ days)',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_absentMembers.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.check_circle_outline, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No absent members',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._absentMembers.map((member) => _buildMemberCard(member)),
                  SizedBox(height: 24.h),
                  Text(
                    'Follow-up History',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_followUps.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.history_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No follow-ups',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._followUps.map((followUp) => _buildFollowUpCard(followUp)),
                ],
              ),
            ),
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.warning.withValues(alpha: 0.3),
                  AppTheme.warning.withValues(alpha: 0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.person_off, color: AppTheme.warning, size: 24.sp),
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
                  'ID: ${member['member_id'] ?? member['id'] ?? 'N/A'} - ${member['days_absent'] ?? 0} days absent',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          GlassBadge(
            label: '${member['days_absent'] ?? 0} days',
            variant: BadgeVariant.warning,
          ),
        ],
      ),
    );
  }

  Widget _buildFollowUpCard(Map<String, dynamic> followUp) {
    final callDate = followUp['call_date'] != null
        ? DateTime.tryParse(followUp['call_date'].toString())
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
                child: Icon(Icons.phone, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      followUp['member_name'] ?? 'Unknown Member',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'ID: ${followUp['member_id'] ?? 'N/A'}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GlassBadge(
                label: followUp['outcome'] ?? 'contacted',
                variant: followUp['outcome'] == 'interested'
                    ? BadgeVariant.success
                    : followUp['outcome'] == 'not_interested'
                        ? BadgeVariant.error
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
              _buildInfoItem('Date', callDate != null
                  ? DateFormat('dd MMM yyyy').format(callDate)
                  : 'N/A'),
              _buildInfoItem('Time', followUp['call_time'] ?? 'N/A'),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'Remarks: ${followUp['remarks'] ?? 'N/A'}',
            style: AppTheme.bodyMedium.copyWith(
              fontSize: 14.sp,
            ),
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

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }
}

