import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class CafeStaffShiftTimingsPage extends StatefulWidget {
  const CafeStaffShiftTimingsPage({super.key});

  @override
  State<CafeStaffShiftTimingsPage> createState() => _CafeStaffShiftTimingsPageState();
}

class _CafeStaffShiftTimingsPageState extends State<CafeStaffShiftTimingsPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _staffShifts = [];
  final _formKey = GlobalKey<FormState>();
  final _staffNameController = TextEditingController();
  String _shiftType = 'morning';
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  List<String> _selectedDays = [];

  final List<String> _daysOfWeek = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _fetchShifts();
  }

  Future<void> _fetchShifts() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/cafe/staff-shift-timings');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _staffShifts = List<Map<String, dynamic>>.from(
            data['data'] ?? data ?? [],
          );
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch shift timings');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createShift() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startTime == null || _endTime == null) {
      Get.snackbar('Error', 'Please select start and end times');
      return;
    }
    if (_selectedDays.isEmpty) {
      Get.snackbar('Error', 'Please select at least one day');
      return;
    }

    try {
      final response = await _apiService.post(
        '/cafe/staff-shift-timings',
        body: {
          'staff_name': _staffNameController.text,
          'shift_type': _shiftType,
          'start_time': '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}',
          'end_time': '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}',
          'days': _selectedDays,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Shift timing created');
        setState(() {
          _showForm = false;
          _staffNameController.clear();
          _startTime = null;
          _endTime = null;
          _selectedDays = [];
        });
        _fetchShifts();
      } else {
        Get.snackbar('Error', 'Failed to create shift timing');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create shift timing');
    }
  }

  @override
  Widget build(BuildContext context) {
    final morningShifts = _staffShifts.where((s) => s['shift_type'] == 'morning').length;
    final eveningShifts = _staffShifts.where((s) => s['shift_type'] == 'evening').length;

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Cafe Staff Shift Timings',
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
                          title: 'Morning',
                          value: '$morningShifts',
                          icon: Icons.wb_sunny,
                          color: AppTheme.warning,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: StatCard(
                          title: 'Evening',
                          value: '$eveningShifts',
                          icon: Icons.nightlight,
                          color: AppTheme.info,
                        ),
                      ),
                    ],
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
                              'New Shift Timing',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Staff Name *',
                              controller: _staffNameController,
                              hintText: 'Enter staff name',
                              prefixIcon: Icons.person,
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _shiftType,
                              decoration: InputDecoration(
                                labelText: 'Shift Type',
                                prefixIcon: Icon(Icons.access_time),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'morning', child: Text('Morning (07:00 - 12:00)')),
                                DropdownMenuItem(value: 'evening', child: Text('Evening (17:00 - 21:00)')),
                                DropdownMenuItem(value: 'custom', child: Text('Custom')),
                              ],
                              onChanged: (value) => setState(() => _shiftType = value ?? 'morning'),
                            ),
                            SizedBox(height: 16.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () async {
                                      final time = await showTimePicker(
                                        context: context,
                                        initialTime: _startTime ?? TimeOfDay.now(),
                                      );
                                      if (time != null) {
                                        setState(() => _startTime = time);
                                      }
                                    },
                                    child: GlassTextField(
                                      label: 'Start Time *',
                                      controller: TextEditingController(
                                        text: _startTime != null
                                            ? _startTime!.format(context)
                                            : '',
                                      ),
                                      hintText: 'Select time',
                                      prefixIcon: Icons.schedule,
                                      enabled: false,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () async {
                                      final time = await showTimePicker(
                                        context: context,
                                        initialTime: _endTime ?? TimeOfDay.now(),
                                      );
                                      if (time != null) {
                                        setState(() => _endTime = time);
                                      }
                                    },
                                    child: GlassTextField(
                                      label: 'End Time *',
                                      controller: TextEditingController(
                                        text: _endTime != null
                                            ? _endTime!.format(context)
                                            : '',
                                      ),
                                      hintText: 'Select time',
                                      prefixIcon: Icons.schedule,
                                      enabled: false,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'Working Days *',
                              style: AppTheme.labelLarge.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Wrap(
                              spacing: 8.w,
                              runSpacing: 8.h,
                              children: _daysOfWeek.map((day) {
                                final isSelected = _selectedDays.contains(day);
                                return FilterChip(
                                  label: Text(day),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected) {
                                        _selectedDays.add(day);
                                      } else {
                                        _selectedDays.remove(day);
                                      }
                                    });
                                  },
                                  selectedColor: AppTheme.primaryBlue.withValues(alpha: 0.2),
                                  checkmarkColor: AppTheme.primaryBlue,
                                );
                              }).toList(),
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Create',
                                    onPressed: _createShift,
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
                    'Shift Timings',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_staffShifts.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.access_time_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No shift timings',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._staffShifts.map((shift) => _buildShiftCard(shift)),
                ],
              ),
            ),
    );
  }

  Widget _buildShiftCard(Map<String, dynamic> shift) {
    final days = List<String>.from(shift['days'] ?? []);
    final shiftType = shift['shift_type'] ?? 'morning';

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
                      (shiftType == 'morning' ? AppTheme.warning : AppTheme.info).withValues(alpha: 0.3),
                      (shiftType == 'morning' ? AppTheme.warning : AppTheme.info).withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  shiftType == 'morning' ? Icons.wb_sunny : Icons.nightlight,
                  color: shiftType == 'morning' ? AppTheme.warning : AppTheme.info,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shift['staff_name'] ?? 'Unknown Staff',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${shift['start_time'] ?? ''} - ${shift['end_time'] ?? ''}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GlassBadge(
                label: shiftType.toUpperCase(),
                variant: shiftType == 'morning' ? BadgeVariant.warning : BadgeVariant.info,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Text(
            'Working Days: ${days.join(', ')}',
            style: AppTheme.bodyMedium.copyWith(
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _staffNameController.dispose();
    super.dispose();
  }
}

