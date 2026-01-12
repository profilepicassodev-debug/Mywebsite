import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class AbsentFollowUpPage extends StatefulWidget {
  const AbsentFollowUpPage({super.key});

  @override
  State<AbsentFollowUpPage> createState() => _AbsentFollowUpPageState();
}

class _AbsentFollowUpPageState extends State<AbsentFollowUpPage> {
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

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final apiService = api.ApiService();
      final response = await apiService.get('/back-office/absent-followup');
      final data = apiService.handleResponse(response);
      setState(() {
        _absentMembers = List<Map<String, dynamic>>.from(data['absent_members'] ?? []);
        _followUps = List<Map<String, dynamic>>.from(data['follow_ups'] ?? []);
      });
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
      final apiService = api.ApiService();
      final response = await apiService.post(
        '/back-office/absent-followup',
        body: {
          'member_id': _selectedMemberId,
          'call_date': _callDate!.toIso8601String().split('T')[0],
          'call_time': _callTime,
          'remarks': _remarksController.text,
          'outcome': _outcome,
        },
      );
      final result = apiService.handleResponse(response);
      if (result['success'] != false) {
        Get.snackbar('Success', 'Follow-up recorded', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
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

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: NeonTheme.statCard(color),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: NeonTheme.iconContainer(color),
            child: Icon(icon, color: color, size: 28.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            title,
            style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonGreen,
        child: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.white),
      ),
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(color: NeonTheme.neonGreen),
              )
            : RefreshIndicator(
                onRefresh: _fetchData,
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
                                Icons.person_off_rounded,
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
                                    'ABSENT FOLLOW-UP',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage absent staff follow-ups',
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
                    // Stats Card
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: PremiumCard(
                          padding: EdgeInsets.all(20.w),
                          borderRadius: 20.0,
                          accentColor: NeonTheme.neonOrange,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Absent Members',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: NeonTheme.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    '${_absentMembers.length}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 32.sp,
                                      color: NeonTheme.neonOrange,
                                    ),
                                  ),
                                ],
                              ),
                              Icon(
                                Icons.person_off_rounded,
                                size: 48.sp,
                                color: NeonTheme.neonOrange,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Form Section
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonBlue,
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Record Follow-up',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  DropdownButtonFormField<String>(
                                    value: _selectedMemberId,
                                    decoration: InputDecoration(
                                      labelText: 'Member *',
                                      labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                      prefixIcon: Icon(Icons.person_rounded, color: NeonTheme.neonBlue),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    dropdownColor: Colors.white,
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
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12.r),
                                        border: Border.all(color: Colors.grey.shade300),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(Icons.calendar_today_rounded, color: Colors.black),
                                          SizedBox(width: 12.w),
                                          Text(
                                            _callDate != null
                                                ? DateFormat('yyyy-MM-dd').format(_callDate!)
                                                : 'Select date',
                                            style: TextStyle(color: _callDate != null ? Colors.black : Colors.grey),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  TextFormField(
                                    controller: TextEditingController(text: _callTime),
                                    decoration: InputDecoration(
                                      labelText: 'Call Time',
                                      labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                      hintText: 'e.g., 10:00 AM',
                                      prefixIcon: Icon(Icons.access_time_rounded, color: NeonTheme.neonBlue),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    onChanged: (value) => setState(() => _callTime = value),
                                  ),
                                  SizedBox(height: 16.h),
                                  DropdownButtonFormField<String>(
                                    value: _outcome,
                                    decoration: InputDecoration(
                                      labelText: 'Outcome',
                                      labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                      prefixIcon: Icon(Icons.check_circle_rounded, color: NeonTheme.neonBlue),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    dropdownColor: Colors.white,
                                    items: [
                                      DropdownMenuItem(value: 'contacted', child: Text('Contacted')),
                                      DropdownMenuItem(value: 'not_contacted', child: Text('Not Contacted')),
                                      DropdownMenuItem(value: 'interested', child: Text('Interested')),
                                      DropdownMenuItem(value: 'not_interested', child: Text('Not Interested')),
                                    ],
                                    onChanged: (value) => setState(() => _outcome = value ?? 'contacted'),
                                  ),
                                  SizedBox(height: 16.h),
                                  TextFormField(
                                    controller: _remarksController,
                                    decoration: InputDecoration(
                                      labelText: 'Remarks *',
                                      labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                      hintText: 'Enter remarks',
                                      prefixIcon: Icon(Icons.note_rounded, color: NeonTheme.neonBlue),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    maxLines: 4,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter remarks';
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 20.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: _createFollowUp,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: NeonTheme.neonGreen,
                                            foregroundColor: Colors.black,
                                            padding: EdgeInsets.symmetric(vertical: 14.h),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12.r),
                                            ),
                                          ),
                                          child: Text('Record', style: TextStyle(fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () => setState(() => _showForm = false),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: NeonTheme.bgCardLight,
                                            foregroundColor: Colors.white,
                                            padding: EdgeInsets.symmetric(vertical: 14.h),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12.r),
                                            ),
                                          ),
                                          child: Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    // Absent Members Section
                    SliverToBoxAdapter(
                      child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                  child: Text(
                    'Absent Members (3+ days)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              _absentMembers.isEmpty
                  ? SliverFillRemaining(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(40.w),
                          child: PremiumCard(
                            padding: EdgeInsets.all(40.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonOrange,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle_outline_rounded, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: 16.h),
                                Text(
                                  'No absent members',
                                  style: TextStyle(
                                    fontSize: 16.sp,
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
                            child: _buildMemberCard(_absentMembers[index]),
                          );
                        },
                        childCount: _absentMembers.length,
                      ),
                    ),
              // Follow-up History Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 12.h),
                  child: Text(
                    'Follow-up History',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              _followUps.isEmpty
                  ? SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(40.w),
                        child: PremiumCard(
                          padding: EdgeInsets.all(40.w),
                          borderRadius: 20.0,
                          accentColor: NeonTheme.neonBlue,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.history_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                              SizedBox(height: 16.h),
                              Text(
                                'No follow-ups',
                                style: TextStyle(
                                  fontSize: 16.sp,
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
                            child: _buildFollowUpCard(_followUps[index]),
                          );
                        },
                        childCount: _followUps.length,
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    final birthday = member['birthday'] != null ? DateTime.tryParse(member['birthday'].toString()) : null;
    final anniversary = member['anniversary'] != null ? DateTime.tryParse(member['anniversary'].toString()) : null;
    final membershipStart = member['membership_start_date'] != null ? DateTime.tryParse(member['membership_start_date'].toString()) : null;
    final membershipEnd = member['membership_end_date'] != null ? DateTime.tryParse(member['membership_end_date'].toString()) : null;
    final membershipExpiry = member['membership_expiry'] != null ? DateTime.tryParse(member['membership_expiry'].toString()) : null;

    return PremiumCard(
      padding: EdgeInsets.all(16.w),
      borderRadius: 16.0,
      accentColor: NeonTheme.neonOrange,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: NeonTheme.iconContainer(NeonTheme.neonOrange),
                child: Icon(Icons.person_off_rounded, color: NeonTheme.neonOrange, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member['name'] ?? 'Unknown',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    if (member['contact'] != null && member['contact'].toString().isNotEmpty)
                      Row(
                        children: [
                          Icon(Icons.phone_rounded, size: 12.sp, color: NeonTheme.textSecondary),
                          SizedBox(width: 4.w),
                          Text(
                            member['contact'].toString(),
                            style: TextStyle(
                              color: NeonTheme.textSecondary,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              Chip(
                label: Text('${member['days_absent'] ?? 0} days', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold)),
                backgroundColor: NeonTheme.neonOrange.withOpacity(0.2),
                labelStyle: TextStyle(color: NeonTheme.neonOrange),
                side: BorderSide(color: NeonTheme.neonOrange.withOpacity(0.5)),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 8.h,
            children: [
              if (birthday != null)
                _buildInfoChip(Icons.cake_rounded, 'B\'day: ${DateFormat('dd MMM yyyy').format(birthday)}', NeonTheme.neonPink),
              if (anniversary != null)
                _buildInfoChip(Icons.favorite_rounded, 'Anniv: ${DateFormat('dd MMM yyyy').format(anniversary)}', NeonTheme.neonPink),
              if (membershipStart != null)
                _buildInfoChip(Icons.calendar_today_rounded, 'Start: ${DateFormat('dd MMM yyyy').format(membershipStart)}', NeonTheme.neonBlue),
              if (membershipEnd != null)
                _buildInfoChip(Icons.event_rounded, 'End: ${DateFormat('dd MMM yyyy').format(membershipEnd)}', NeonTheme.neonBlue),
              if (membershipExpiry != null)
                _buildInfoChip(Icons.schedule_rounded, 'Expiry: ${DateFormat('dd MMM yyyy').format(membershipExpiry)}', NeonTheme.neonOrange),
              if (member['membership_type'] != null)
                _buildInfoChip(Icons.card_membership_rounded, member['membership_type'].toString(), NeonTheme.neonPurple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.sp, color: color),
          SizedBox(width: 4.w),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10.sp,
                color: color,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFollowUpCard(Map<String, dynamic> followUp) {
    final callDate = followUp['call_date'] != null || followUp['created_at'] != null
        ? DateTime.tryParse((followUp['call_date'] ?? followUp['created_at']).toString())
        : null;
    final nextFollowupDate = followUp['next_followup_date'] != null
        ? DateTime.tryParse(followUp['next_followup_date'].toString())
        : null;
    final status = followUp['status'] ?? 'pending';
    Color statusColor = NeonTheme.neonBlue;
    if (status == 'completed') {
      statusColor = NeonTheme.neonGreen;
    } else if (status == 'overdue') {
      statusColor = NeonTheme.neonRed;
    }

    return PremiumCard(
      padding: EdgeInsets.all(16.w),
      borderRadius: 16.0,
      accentColor: NeonTheme.neonBlue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: NeonTheme.iconContainer(NeonTheme.neonBlue),
                child: Icon(Icons.phone_rounded, color: NeonTheme.neonBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      followUp['member_name'] ?? 'Unknown Member',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    if (followUp['call_done_by_name'] != null && followUp['call_done_by_name'].toString().isNotEmpty)
                      Row(
                        children: [
                          Icon(Icons.person_rounded, size: 12.sp, color: NeonTheme.textSecondary),
                          SizedBox(width: 4.w),
                          Text(
                            'By: ${followUp['call_done_by_name']}',
                            style: TextStyle(
                              color: NeonTheme.textSecondary,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              Chip(
                label: Text(status.toUpperCase(), style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold)),
                backgroundColor: statusColor.withOpacity(0.2),
                labelStyle: TextStyle(color: statusColor),
                side: BorderSide(color: statusColor.withOpacity(0.5)),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 8.h,
            children: [
              if (callDate != null)
                _buildInfoChip(Icons.calendar_today_rounded, 'Date: ${DateFormat('dd MMM yyyy').format(callDate)}', NeonTheme.neonBlue),
              if (nextFollowupDate != null)
                _buildInfoChip(Icons.schedule_rounded, 'Next: ${DateFormat('dd MMM yyyy').format(nextFollowupDate)}', NeonTheme.neonOrange),
            ],
          ),
          if (followUp['remarks'] != null && followUp['remarks'].toString().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: NeonTheme.bgCardLight.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: NeonTheme.bgCardLight),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.note_rounded, size: 16.sp, color: NeonTheme.neonBlue),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      followUp['remarks'].toString(),
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
          style: TextStyle(
            color: NeonTheme.textSecondary,
            fontSize: 11.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.sp,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
