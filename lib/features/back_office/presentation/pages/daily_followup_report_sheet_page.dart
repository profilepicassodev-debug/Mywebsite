import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class DailyFollowupReportSheetPage extends StatefulWidget {
  const DailyFollowupReportSheetPage({super.key});

  @override
  State<DailyFollowupReportSheetPage> createState() => _DailyFollowupReportSheetPageState();
}

class _DailyFollowupReportSheetPageState extends State<DailyFollowupReportSheetPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _followUps = [];
  DateTime _selectedDate = DateTime.now();
  final _formKey = GlobalKey<FormState>();
  String? _selectedMemberId;
  final _callingTimeController = TextEditingController();
  final _remarksController = TextEditingController();
  String _outcome = 'contacted';
  TimeOfDay? _callTime;

  @override
  void initState() {
    super.initState();
    _fetchFollowUps();
  }

  Future<void> _fetchFollowUps() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get(
        '/back-office/daily-followup-report',
        queryParams: {
          'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _followUps = List<Map<String, dynamic>>.from(
            data['data'] ?? data ?? [],
          );
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch follow-ups');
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
    if (_callTime == null) {
      Get.snackbar('Error', 'Please select calling time');
      return;
    }

    try {
      final response = await _apiService.post(
        '/back-office/daily-followup-report',
        body: {
          'member_id': _selectedMemberId,
          'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
          'calling_time': '${_callTime!.hour.toString().padLeft(2, '0')}:${_callTime!.minute.toString().padLeft(2, '0')}',
          'remarks': _remarksController.text,
          'outcome': _outcome,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Follow-up recorded');
        setState(() {
          _showForm = false;
          _selectedMemberId = null;
          _callingTimeController.clear();
          _remarksController.clear();
          _callTime = null;
        });
        _fetchFollowUps();
      } else {
        Get.snackbar('Error', 'Failed to record follow-up');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to record follow-up');
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalCalls = _followUps.length;
    final contacted = _followUps.where((f) => f['outcome'] == 'contacted').length;
    final notContacted = _followUps.where((f) => f['outcome'] == 'not_contacted').length;

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Daily Follow-up Report Sheet',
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
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Total Calls',
                          value: '$totalCalls',
                          icon: Icons.phone,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: StatCard(
                          title: 'Contacted',
                          value: '$contacted',
                          icon: Icons.check_circle,
                          color: AppTheme.success,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: StatCard(
                          title: 'Not Contacted',
                          value: '$notContacted',
                          icon: Icons.cancel,
                          color: AppTheme.error,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  GlassCard.strong(
                    padding: EdgeInsets.all(16.w),
                    margin: EdgeInsets.only(bottom: 16.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Date: ${DateFormat('dd MMM yyyy').format(_selectedDate)}',
                            style: AppTheme.titleMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        GlassButton.secondary(
                          label: 'Change',
                          icon: Icons.calendar_today,
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now(),
                            );
                            if (date != null) {
                              setState(() => _selectedDate = date);
                              _fetchFollowUps();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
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
                            GlassTextField(
                              label: 'Member ID *',
                              controller: TextEditingController(
                                text: _selectedMemberId ?? '',
                              ),
                              hintText: 'Enter member ID',
                              prefixIcon: Icons.person,
                              onChanged: (value) => setState(() => _selectedMemberId = value),
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final time = await showTimePicker(
                                  context: context,
                                  initialTime: _callTime ?? TimeOfDay.now(),
                                );
                                if (time != null) {
                                  setState(() {
                                    _callTime = time;
                                    _callingTimeController.text = time.format(context);
                                  });
                                }
                              },
                              child: GlassTextField(
                                label: 'Calling Time *',
                                controller: _callingTimeController,
                                hintText: 'Select time',
                                prefixIcon: Icons.schedule,
                                enabled: false,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _outcome,
                              decoration: InputDecoration(
                                labelText: 'Outcome',
                                prefixIcon: Icon(Icons.call_made),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'contacted', child: Text('Contacted')),
                                DropdownMenuItem(value: 'not_contacted', child: Text('Not Contacted')),
                                DropdownMenuItem(value: 'busy', child: Text('Busy')),
                                DropdownMenuItem(value: 'no_answer', child: Text('No Answer')),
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
                    'Follow-up Report',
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
                          Icon(Icons.phone_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No follow-ups for this date',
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

  Widget _buildFollowUpCard(Map<String, dynamic> followUp) {
    final outcome = followUp['outcome'] ?? 'contacted';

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
                label: outcome.toUpperCase().replaceAll('_', ' '),
                variant: outcome == 'contacted'
                    ? BadgeVariant.success
                    : BadgeVariant.error,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Calling Time', followUp['calling_time'] ?? 'N/A'),
              _buildInfoItem('Date', followUp['date'] != null
                  ? DateFormat('dd MMM yyyy').format(DateTime.parse(followUp['date']))
                  : 'N/A'),
            ],
          ),
          if (followUp['remarks'] != null && followUp['remarks'].toString().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              'Remarks: ${followUp['remarks']}',
              style: AppTheme.bodyMedium.copyWith(
                fontSize: 14.sp,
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
    _callingTimeController.dispose();
    _remarksController.dispose();
    super.dispose();
  }
}

