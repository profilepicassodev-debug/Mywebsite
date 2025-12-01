import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class ServiceCallsPage extends StatefulWidget {
  const ServiceCallsPage({super.key});

  @override
  State<ServiceCallsPage> createState() => _ServiceCallsPageState();
}

class _ServiceCallsPageState extends State<ServiceCallsPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _serviceCalls = [];
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _scheduledDate;

  @override
  void initState() {
    super.initState();
    _fetchServiceCalls();
  }

  Future<void> _fetchServiceCalls() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/front-desk/service-calls');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _serviceCalls = List<Map<String, dynamic>>.from(
            data['data'] ?? data ?? [],
          );
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch service calls');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createServiceCall() async {
    if (!_formKey.currentState!.validate()) return;
    if (_scheduledDate == null) {
      Get.snackbar('Error', 'Please select a scheduled date');
      return;
    }

    try {
      final response = await _apiService.post(
        '/front-desk/service-calls',
        body: {
          'member_id': _memberIdController.text,
          'scheduled_date': _scheduledDate!.toIso8601String().split('T')[0],
          'notes': _notesController.text,
          'call_type': 'first', // first or monthly
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Service call scheduled successfully');
        setState(() {
          _showForm = false;
          _memberIdController.clear();
          _notesController.clear();
          _scheduledDate = null;
        });
        _fetchServiceCalls();
      } else {
        Get.snackbar('Error', 'Failed to schedule service call');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to schedule service call');
    }
  }

  @override
  Widget build(BuildContext context) {
    final upcomingCalls = _serviceCalls.where((call) {
      final date = call['scheduled_date'] != null
          ? DateTime.tryParse(call['scheduled_date'].toString())
          : null;
      return date != null && date.isAfter(DateTime.now());
    }).length;

    final completedCalls = _serviceCalls.where((call) => call['status'] == 'completed').length;

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Service Calls',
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
                  // Stats
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Upcoming',
                          value: '$upcomingCalls',
                          icon: Icons.upcoming,
                          color: AppTheme.warning,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: StatCard(
                          title: 'Completed',
                          value: '$completedCalls',
                          icon: Icons.check_circle,
                          color: AppTheme.success,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),

                  // Form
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
                              'Schedule Service Call',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Member ID *',
                              controller: _memberIdController,
                              hintText: 'Enter member ID',
                              prefixIcon: Icons.person,
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(Duration(days: 365)),
                                );
                                if (date != null) {
                                  setState(() => _scheduledDate = date);
                                }
                              },
                              child: GlassTextField(
                                label: 'Scheduled Date *',
                                controller: TextEditingController(
                                  text: _scheduledDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_scheduledDate!)
                                      : '',
                                ),
                                hintText: 'Select date',
                                prefixIcon: Icons.calendar_today,
                                enabled: false,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Notes',
                              controller: _notesController,
                              hintText: 'Additional notes',
                              prefixIcon: Icons.note,
                              maxLines: 3,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Schedule',
                                    onPressed: _createServiceCall,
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

                  // Service Calls List
                  Text(
                    'Service Calls',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_serviceCalls.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.phone_disabled, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No service calls',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._serviceCalls.map((call) => _buildServiceCallCard(call)),
                ],
              ),
            ),
    );
  }

  Widget _buildServiceCallCard(Map<String, dynamic> call) {
    final scheduledDate = call['scheduled_date'] != null
        ? DateTime.tryParse(call['scheduled_date'].toString())
        : null;
    final isOverdue = scheduledDate != null && scheduledDate.isBefore(DateTime.now()) && call['status'] != 'completed';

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
                      call['member_name'] ?? 'Unknown Member',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'ID: ${call['member_id'] ?? 'N/A'}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GlassBadge(
                label: call['status'] ?? 'pending',
                variant: call['status'] == 'completed'
                    ? BadgeVariant.success
                    : isOverdue
                        ? BadgeVariant.error
                        : BadgeVariant.warning,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Type', call['call_type'] == 'first' ? 'First Call' : 'Monthly'),
              _buildInfoItem('Date', scheduledDate != null
                  ? DateFormat('dd MMM yyyy').format(scheduledDate)
                  : 'N/A'),
            ],
          ),
          if (call['notes'] != null && call['notes'].toString().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              'Notes: ${call['notes']}',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.darkGray,
                fontSize: 12.sp,
              ),
            ),
          ],
          SizedBox(height: 12.h),
          if (call['status'] != 'completed')
            GlassButton.secondary(
              label: 'Mark Completed',
              icon: Icons.check,
              onPressed: () {
                // Handle completion
              },
              fullWidth: true,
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
    _memberIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

