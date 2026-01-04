import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import 'package:intl/intl.dart';

class DailyFollowupReportSheetPage extends StatefulWidget {
  const DailyFollowupReportSheetPage({super.key});

  @override
  State<DailyFollowupReportSheetPage> createState() => _DailyFollowupReportSheetPageState();
}

class _DailyFollowupReportSheetPageState extends State<DailyFollowupReportSheetPage> {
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

  @override
  void dispose() {
    _callingTimeController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _fetchFollowUps() async {
    setState(() => _loading = true);
    try {
      final response = await api.backOfficeApi.getDailyFollowUps(params: {
        'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
      });
      List<Map<String, dynamic>> followUpsList = [];
      if (response is List) {
        followUpsList = (response as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data != null && data is List) {
          followUpsList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      }
      setState(() {
        _followUps = followUpsList;
      });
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
      final apiService = api.ApiService();
      final response = await apiService.post(
        '/back-office/daily-followup-report',
        body: {
          'member_id': _selectedMemberId,
          'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
          'calling_time': '${_callTime!.hour.toString().padLeft(2, '0')}:${_callTime!.minute.toString().padLeft(2, '0')}',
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

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: NeonTheme.statCard(color),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: NeonTheme.iconContainer(color),
              child: Icon(icon, color: color, size: 20.sp),
            ),
            SizedBox(height: 8.h),
            Text(
              title,
              style: TextStyle(fontSize: 10.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            Text(
              value,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalCalls = _followUps.length;
    final contacted = _followUps.where((f) => f['outcome'] == 'contacted').length;
    final notContacted = _followUps.where((f) => f['outcome'] == 'not_contacted').length;

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Daily Follow-up Report Sheet',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(color: NeonTheme.neonGreen),
            )
          : RefreshIndicator(
              onRefresh: _fetchFollowUps,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildStatCard(
                          title: 'Total Calls',
                          value: '$totalCalls',
                          icon: Icons.phone_rounded,
                          color: NeonTheme.neonBlue,
                        ),
                        SizedBox(width: 12.w),
                        _buildStatCard(
                          title: 'Contacted',
                          value: '$contacted',
                          icon: Icons.check_circle_rounded,
                          color: NeonTheme.neonGreen,
                        ),
                        SizedBox(width: 12.w),
                        _buildStatCard(
                          title: 'Not Contacted',
                          value: '$notContacted',
                          icon: Icons.cancel_rounded,
                          color: NeonTheme.neonRed,
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    Container(
                      padding: EdgeInsets.all(16.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Date: ${DateFormat('dd MMM yyyy').format(_selectedDate)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          ElevatedButton.icon(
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
                            icon: Icon(Icons.calendar_today_rounded, size: 18.sp),
                            label: Text('Change', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: NeonTheme.neonGreen,
                              foregroundColor: Colors.black,
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_showForm)
                      Container(
                        padding: EdgeInsets.all(20.w),
                        margin: EdgeInsets.only(bottom: 16.h),
                        decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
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
                              TextFormField(
                                controller: TextEditingController(text: _selectedMemberId ?? ''),
                                decoration: InputDecoration(
                                  labelText: 'Member ID *',
                                  labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                  hintText: 'Enter member ID',
                                  prefixIcon: Icon(Icons.person_rounded, color: NeonTheme.neonBlue),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter member ID';
                                  }
                                  return null;
                                },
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
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.schedule_rounded, color: Colors.black),
                                      SizedBox(width: 12.w),
                                      Text(
                                        _callTime != null
                                            ? _callingTimeController.text
                                            : 'Select time',
                                        style: TextStyle(color: _callTime != null ? Colors.black : Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              DropdownButtonFormField<String>(
                                value: _outcome,
                                decoration: InputDecoration(
                                  labelText: 'Outcome',
                                  labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                  prefixIcon: Icon(Icons.call_made_rounded, color: NeonTheme.neonBlue),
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
                                  DropdownMenuItem(value: 'busy', child: Text('Busy')),
                                  DropdownMenuItem(value: 'no_answer', child: Text('No Answer')),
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
                    Text(
                      'Follow-up Report',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    if (_followUps.isEmpty)
                      Container(
                        padding: EdgeInsets.all(40.w),
                        decoration: NeonTheme.modernCard(),
                        child: Column(
                          children: [
                            Icon(Icons.phone_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: 16.h),
                            Text(
                              'No follow-ups for this date',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: NeonTheme.textSecondary,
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
            ),
    );
  }

  Widget _buildFollowUpCard(Map<String, dynamic> followUp) {
    final outcome = followUp['outcome'] ?? 'contacted';
    Color badgeColor = NeonTheme.neonBlue;
    if (outcome == 'contacted') {
      badgeColor = NeonTheme.neonGreen;
    } else {
      badgeColor = NeonTheme.neonRed;
    }

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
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
                    Text(
                      'ID: ${followUp['member_id'] ?? 'N/A'}',
                      style: TextStyle(
                        color: NeonTheme.textSecondary,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(
                  outcome.toUpperCase().replaceAll('_', ' '),
                  style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold),
                ),
                backgroundColor: badgeColor.withOpacity(0.2),
                labelStyle: TextStyle(color: badgeColor),
                side: BorderSide(color: badgeColor.withOpacity(0.5)),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _buildInfoItem('Calling Time', followUp['calling_time'] ?? 'N/A'),
              ),
              Expanded(
                child: _buildInfoItem(
                  'Date',
                  followUp['date'] != null
                      ? DateFormat('dd MMM yyyy').format(DateTime.parse(followUp['date']))
                      : 'N/A',
                ),
              ),
            ],
          ),
          if (followUp['remarks'] != null && followUp['remarks'].toString().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              'Remarks: ${followUp['remarks']}',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.white,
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
