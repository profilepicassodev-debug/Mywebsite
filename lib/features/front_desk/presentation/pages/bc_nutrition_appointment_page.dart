import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class BCNutritionAppointmentPage extends StatefulWidget {
  const BCNutritionAppointmentPage({super.key});

  @override
  State<BCNutritionAppointmentPage> createState() => _BCNutritionAppointmentPageState();
}

class _BCNutritionAppointmentPageState extends State<BCNutritionAppointmentPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _appointments = [];
  List<Map<String, dynamic>> _members = [];
  List<Map<String, dynamic>> _nutritionists = [];
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _notesController = TextEditingController();
  String _appointmentType = 'bc'; // bc, nutrition, both
  DateTime? _appointmentDate;
  String _appointmentTime = '';
  String _nutritionistId = '';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final appointmentsResponse = await _apiService.get('/front-desk/bc-nutrition-appointments');
      final membersResponse = await _apiService.get('/members');
      final nutritionistsResponse = await _apiService.get('/nutritionist/member-assignments');

      if (appointmentsResponse.statusCode == 200) {
        final data = json.decode(appointmentsResponse.body);
        setState(() {
          _appointments = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
      if (membersResponse.statusCode == 200) {
        final data = json.decode(membersResponse.body);
        setState(() {
          _members = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
      if (nutritionistsResponse.statusCode == 200) {
        final data = json.decode(nutritionistsResponse.body);
        setState(() {
          _nutritionists = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch data');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createAppointment() async {
    if (!_formKey.currentState!.validate()) return;
    if (_appointmentDate == null) {
      Get.snackbar('Error', 'Please select appointment date');
      return;
    }

    try {
      final response = await _apiService.post(
        '/front-desk/bc-nutrition-appointments',
        body: {
          'member_id': _memberIdController.text,
          'appointment_type': _appointmentType,
          'appointment_date': _appointmentDate!.toIso8601String().split('T')[0],
          'appointment_time': _appointmentTime,
          'nutritionist_id': _nutritionistId.isNotEmpty ? _nutritionistId : null,
          'notes': _notesController.text,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Appointment scheduled successfully');
        setState(() {
          _showForm = false;
          _memberIdController.clear();
          _notesController.clear();
          _appointmentDate = null;
          _appointmentTime = '';
          _nutritionistId = '';
        });
        _fetchData();
      } else {
        Get.snackbar('Error', 'Failed to schedule appointment');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to schedule appointment');
    }
  }

  @override
  Widget build(BuildContext context) {
    final upcomingAppointments = _appointments.where((apt) {
      final date = apt['appointment_date'] != null
          ? DateTime.tryParse(apt['appointment_date'].toString())
          : null;
      return date != null && date.isAfter(DateTime.now());
    }).length;

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'BC & Nutrition Appointments',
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
                  StatCard(
                    title: 'Upcoming',
                    value: '$upcomingAppointments',
                    icon: Icons.calendar_today,
                    color: AppTheme.primaryBlue,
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
                              'Schedule Appointment',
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
                            DropdownButtonFormField<String>(
                              value: _appointmentType,
                              decoration: InputDecoration(
                                labelText: 'Appointment Type',
                                prefixIcon: Icon(Icons.category),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'bc', child: Text('BC Only')),
                                DropdownMenuItem(value: 'nutrition', child: Text('Nutrition Only')),
                                DropdownMenuItem(value: 'both', child: Text('BC & Nutrition')),
                              ],
                              onChanged: (value) => setState(() => _appointmentType = value ?? 'bc'),
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now().add(Duration(days: 1)),
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(Duration(days: 365)),
                                );
                                if (date != null) {
                                  setState(() => _appointmentDate = date);
                                }
                              },
                              child: GlassTextField(
                                label: 'Appointment Date *',
                                controller: TextEditingController(
                                  text: _appointmentDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_appointmentDate!)
                                      : '',
                                ),
                                hintText: 'Select date',
                                prefixIcon: Icons.calendar_today,
                                enabled: false,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Appointment Time',
                              controller: TextEditingController(text: _appointmentTime),
                              hintText: 'e.g., 10:00 AM',
                              prefixIcon: Icons.access_time,
                              onChanged: (value) => setState(() => _appointmentTime = value),
                            ),
                            SizedBox(height: 16.h),
                            if (_nutritionists.isNotEmpty)
                              DropdownButtonFormField<String>(
                                value: _nutritionistId.isNotEmpty ? _nutritionistId : null,
                                decoration: InputDecoration(
                                  labelText: 'Nutritionist (Optional)',
                                  prefixIcon: Icon(Icons.person_outline),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                items: [
                                  DropdownMenuItem<String>(value: null, child: Text('None')),
                                  ..._nutritionists.map((n) => DropdownMenuItem(
                                        value: n['id']?.toString() ?? n['_id']?.toString(),
                                        child: Text(n['name'] ?? 'Unknown'),
                                      )),
                                ],
                                onChanged: (value) => setState(() => _nutritionistId = value ?? ''),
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
                                    onPressed: _createAppointment,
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

                  // Appointments List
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
                          Icon(Icons.calendar_today, size: 64.sp, color: AppTheme.mediumGray),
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
    final appointmentDate = appointment['appointment_date'] != null
        ? DateTime.tryParse(appointment['appointment_date'].toString())
        : null;
    final isUpcoming = appointmentDate != null && appointmentDate.isAfter(DateTime.now());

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
                child: Icon(Icons.calendar_today, color: AppTheme.primaryBlue, size: 24.sp),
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
                      'ID: ${appointment['member_id'] ?? 'N/A'}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GlassBadge(
                label: isUpcoming ? 'Upcoming' : 'Past',
                variant: isUpcoming ? BadgeVariant.info : BadgeVariant.defaultBadge,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Type', appointment['appointment_type'] ?? 'N/A'),
              _buildInfoItem('Date', appointmentDate != null
                  ? DateFormat('dd MMM yyyy').format(appointmentDate)
                  : 'N/A'),
            ],
          ),
          if (appointment['appointment_time'] != null) ...[
            SizedBox(height: 8.h),
            Text(
              'Time: ${appointment['appointment_time']}',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.darkGray,
                fontSize: 12.sp,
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
    _memberIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

