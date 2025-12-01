import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class AppointmentSheetPage extends StatefulWidget {
  const AppointmentSheetPage({super.key});

  @override
  State<AppointmentSheetPage> createState() => _AppointmentSheetPageState();
}

class _AppointmentSheetPageState extends State<AppointmentSheetPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  List<Map<String, dynamic>> _appointments = [];
  DateTime _selectedDate = DateTime.now();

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
          'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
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

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Appointment Sheet',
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
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCard.strong(
                    padding: EdgeInsets.all(16.w),
                    margin: EdgeInsets.only(bottom: 16.h),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, color: AppTheme.primaryBlue, size: 24.sp),
                        SizedBox(width: 12.w),
                        Text(
                          DateFormat('EEEE, MMMM dd, yyyy').format(_selectedDate),
                          style: AppTheme.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 16.sp,
                          ),
                        ),
                        Spacer(),
                        IconButton(
                          icon: Icon(Icons.chevron_left, color: AppTheme.primaryBlue),
                          onPressed: () {
                            setState(() {
                              _selectedDate = _selectedDate.subtract(Duration(days: 1));
                              _fetchAppointments();
                            });
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.chevron_right, color: AppTheme.primaryBlue),
                          onPressed: () {
                            setState(() {
                              _selectedDate = _selectedDate.add(Duration(days: 1));
                              _fetchAppointments();
                            });
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.today, color: AppTheme.primaryBlue),
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime.now().subtract(Duration(days: 365)),
                              lastDate: DateTime.now().add(Duration(days: 365)),
                            );
                            if (date != null) {
                              setState(() {
                                _selectedDate = date;
                                _fetchAppointments();
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  StatCard(
                    title: 'Total Appointments',
                    value: '${_appointments.length}',
                    icon: Icons.event,
                    color: AppTheme.primaryBlue,
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'Appointments',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_appointments.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.event_busy, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No appointments',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._appointments.map((apt) => _buildAppointmentCard(apt)),
                ],
              ),
            ),
    );
  }

  Widget _buildAppointmentCard(Map<String, dynamic> appointment) {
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
                child: Icon(Icons.spa, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment['member_name'] ?? 'Unknown Member',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      appointment['therapist_name'] ?? 'N/A',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GlassBadge(
                label: appointment['status'] ?? 'scheduled',
                variant: appointment['status'] == 'completed'
                    ? BadgeVariant.success
                    : appointment['status'] == 'cancelled'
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
              _buildInfoItem('Time', appointment['appointment_time'] ?? 'N/A'),
              _buildInfoItem('Type', appointment['appointment_type'] ?? 'N/A'),
            ],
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
}

