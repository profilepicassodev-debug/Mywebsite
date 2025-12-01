import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class MassageChecklistPage extends StatefulWidget {
  const MassageChecklistPage({super.key});

  @override
  State<MassageChecklistPage> createState() => _MassageChecklistPageState();
}

class _MassageChecklistPageState extends State<MassageChecklistPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  List<Map<String, dynamic>> _appointments = [];
  String? _selectedAppointmentId;
  Map<String, bool> _checklistItems = {
    'pre_massage_hygiene': false,
    'equipment_ready': false,
    'client_comfort': false,
    'post_massage_cleanup': false,
    'feedback_collected': false,
  };

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get(
        '/pt-manager/massage/appointments',
        queryParams: {
          'date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _appointments = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch appointments');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _updateChecklist() async {
    if (_selectedAppointmentId == null) return;

    try {
      final response = await _apiService.post(
        '/pt-manager/massage/checklist',
        body: {
          'appointment_id': _selectedAppointmentId,
          'checklist': _checklistItems,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Checklist updated');
        _fetchAppointments();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to update checklist');
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedAppointment = _appointments.firstWhere(
      (apt) => (apt['id'] ?? apt['_id']) == _selectedAppointmentId,
      orElse: () => {},
    );

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Massage Checklist',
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
          : Row(
              children: [
                Expanded(
                  flex: 1,
                  child: GlassCard.strong(
                    margin: EdgeInsets.all(16.w),
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Today\'s Appointments',
                          style: AppTheme.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 18.sp,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        Expanded(
                          child: _appointments.isEmpty
                              ? Center(
                                  child: Text(
                                    'No appointments',
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: AppTheme.mediumGray,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: _appointments.length,
                                  itemBuilder: (context, index) {
                                    final apt = _appointments[index];
                                    final isSelected = _selectedAppointmentId == (apt['id'] ?? apt['_id']);
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedAppointmentId = apt['id'] ?? apt['_id'];
                                          _checklistItems = Map<String, bool>.from(apt['checklist'] ?? _checklistItems);
                                        });
                                      },
                                      child: GlassCard(
                                        padding: EdgeInsets.all(12.w),
                                        margin: EdgeInsets.only(bottom: 8.h),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 40.w,
                                              height: 40.w,
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    AppTheme.primaryBlue.withValues(alpha: 0.3),
                                                    AppTheme.primaryBlue.withValues(alpha: 0.1),
                                                  ],
                                                ),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(Icons.spa, color: AppTheme.primaryBlue, size: 20.sp),
                                            ),
                                            SizedBox(width: 12.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    apt['member_name'] ?? 'Unknown',
                                                    style: AppTheme.bodyMedium.copyWith(
                                                      fontWeight: FontWeight.w600,
                                                      fontSize: 14.sp,
                                                    ),
                                                  ),
                                                  SizedBox(height: 4.h),
                                                  Text(
                                                    apt['appointment_time'] ?? 'N/A',
                                                    style: AppTheme.bodySmall.copyWith(
                                                      color: AppTheme.mediumGray,
                                                      fontSize: 12.sp,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: _selectedAppointmentId == null
                      ? Center(
                          child: GlassCard.strong(
                            padding: EdgeInsets.all(40.w),
                            margin: EdgeInsets.all(16.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.checklist, size: 64.sp, color: AppTheme.mediumGray),
                                SizedBox(height: 16.h),
                                Text(
                                  'Select an appointment',
                                  style: AppTheme.titleMedium.copyWith(
                                    color: AppTheme.darkGray,
                                  ),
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
                              GlassCard.strong(
                                padding: EdgeInsets.all(20.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Checklist for ${selectedAppointment['member_name'] ?? 'Appointment'}',
                                      style: AppTheme.titleLarge.copyWith(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 18.sp,
                                      ),
                                    ),
                                    SizedBox(height: 24.h),
                                    ..._checklistItems.entries.map((entry) => _buildChecklistItem(entry.key, entry.value)),
                                    SizedBox(height: 24.h),
                                    GlassButton.primary(
                                      label: 'Save Checklist',
                                      icon: Icons.save,
                                      onPressed: _updateChecklist,
                                      fullWidth: true,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildChecklistItem(String key, bool value) {
    final labels = {
      'pre_massage_hygiene': 'Pre-Massage Hygiene',
      'equipment_ready': 'Equipment Ready',
      'client_comfort': 'Client Comfort',
      'post_massage_cleanup': 'Post-Massage Cleanup',
      'feedback_collected': 'Feedback Collected',
    };

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _checklistItems[key] = !value;
          });
        },
        child: Row(
          children: [
            Container(
              width: 24.w,
              height: 24.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: value ? AppTheme.success : AppTheme.mediumGray,
                  width: 2,
                ),
                color: value ? AppTheme.success : Colors.transparent,
              ),
              child: value
                  ? Icon(Icons.check, color: AppTheme.pureWhite, size: 16.sp)
                  : null,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                labels[key] ?? key,
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                  decoration: value ? TextDecoration.lineThrough : null,
                  color: value ? AppTheme.mediumGray : AppTheme.pureBlack,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

