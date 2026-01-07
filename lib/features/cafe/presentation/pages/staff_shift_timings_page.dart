import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import 'package:intl/intl.dart';

class CafeStaffShiftTimingsPage extends StatefulWidget {
  const CafeStaffShiftTimingsPage({super.key});

  @override
  State<CafeStaffShiftTimingsPage> createState() => _CafeStaffShiftTimingsPageState();
}

class _CafeStaffShiftTimingsPageState extends State<CafeStaffShiftTimingsPage> {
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
      final apiService = api.ApiService();
      final response = await apiService.get('/cafe/staff-shift-timings');
      final data = apiService.handleResponse(response);
      List<Map<String, dynamic>> shiftsList = [];
      if (data is Map<String, dynamic>) {
        final shiftsData = data['data'];
        if (shiftsData is List) {
          shiftsList = (shiftsData as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      } else if (data is List) {
        shiftsList = (data as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      }
      setState(() {
        _staffShifts = shiftsList;
      });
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
      final apiService = api.ApiService();
      final response = await apiService.post(
        '/cafe/staff-shift-timings',
        body: {
          'staff_name': _staffNameController.text,
          'shift_type': _shiftType,
          'start_time': '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}',
          'end_time': '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}',
          'days': _selectedDays,
        },
      );

      final result = apiService.handleResponse(response);
      if (result['success'] != false) {
        Get.snackbar('Success', 'Shift timing created', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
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
    final morningShifts = _staffShifts.where((s) => s['shift_type'] == 'morning').length;
    final eveningShifts = _staffShifts.where((s) => s['shift_type'] == 'evening').length;

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Cafe Staff Shift Timings',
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
              onRefresh: _fetchShifts,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            title: 'Morning',
                            value: '$morningShifts',
                            icon: Icons.wb_sunny_rounded,
                            color: NeonTheme.neonYellow,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildStatCard(
                            title: 'Evening',
                            value: '$eveningShifts',
                            icon: Icons.nightlight_round_rounded,
                            color: NeonTheme.neonBlue,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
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
                                'New Shift Timing',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18.sp,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 20.h),
                              TextFormField(
                                controller: _staffNameController,
                                style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                decoration: InputDecoration(
                                  labelText: 'Staff Name *',
                                  hintText: 'Enter staff name',
                                  prefixIcon: Icon(Icons.person_rounded),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter staff name';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 16.h),
                              DropdownButtonFormField<String>(
                                value: _shiftType,
                                style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                decoration: InputDecoration(
                                  labelText: 'Shift Type',
                                  prefixIcon: Icon(Icons.access_time_rounded, color: Colors.black),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                                dropdownColor: Colors.white,
                                items: [
                                  DropdownMenuItem(value: 'morning', child: Text('Morning (07:00 - 12:00)', style: TextStyle(color: Colors.black))),
                                  DropdownMenuItem(value: 'evening', child: Text('Evening (17:00 - 21:00)', style: TextStyle(color: Colors.black))),
                                  DropdownMenuItem(value: 'custom', child: Text('Custom', style: TextStyle(color: Colors.black))),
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
                                    child: TextFormField(
                                      controller: TextEditingController(
                                        text: _startTime != null
                                            ? _startTime!.format(context)
                                            : '',
                                      ),
                                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                      enabled: false,
                                      decoration: InputDecoration(
                                        labelText: 'Start Time *',
                                        hintText: 'Select time',
                                        prefixIcon: Icon(Icons.schedule_rounded, color: Colors.black),
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12.r),
                                        ),
                                      ),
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
                                    child: TextFormField(
                                      controller: TextEditingController(
                                        text: _endTime != null
                                            ? _endTime!.format(context)
                                            : '',
                                      ),
                                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                                      enabled: false,
                                      decoration: InputDecoration(
                                        labelText: 'End Time *',
                                        hintText: 'Select time',
                                        prefixIcon: Icon(Icons.schedule_rounded, color: Colors.black),
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12.r),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'Working Days *',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Wrap(
                              spacing: 8.w,
                              runSpacing: 8.h,
                              children: _daysOfWeek.map((day) {
                                final isSelected = _selectedDays.contains(day);
                                return FilterChip(
                                  label: Text(day, style: TextStyle(color: isSelected ? Colors.white : Colors.white)),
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
                                  backgroundColor: NeonTheme.bgCardLight,
                                  selectedColor: NeonTheme.neonBlue.withOpacity(0.5),
                                  checkmarkColor: Colors.white,
                                );
                              }).toList(),
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _createShift,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: NeonTheme.neonGreen,
                                      foregroundColor: Colors.black,
                                      padding: EdgeInsets.symmetric(vertical: 16.h),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    child: Text('Create', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => setState(() => _showForm = false),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: NeonTheme.bgCardLight,
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(vertical: 16.h),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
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
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    if (_staffShifts.isEmpty)
                      Container(
                        padding: EdgeInsets.all(40.w),
                        decoration: NeonTheme.modernCard(),
                        child: Column(
                          children: [
                            Icon(Icons.access_time_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: 16.h),
                            Text(
                              'No shift timings',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: NeonTheme.textSecondary,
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
    final accentColor = shiftType == 'morning' ? NeonTheme.neonYellow : NeonTheme.neonBlue;

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: NeonTheme.modernCard(accentColor: accentColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: NeonTheme.iconContainer(accentColor),
                child: Icon(
                  shiftType == 'morning' ? Icons.wb_sunny_rounded : Icons.nightlight_round_rounded,
                  color: accentColor,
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
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${shift['start_time'] ?? ''} - ${shift['end_time'] ?? ''}',
                      style: TextStyle(
                        color: NeonTheme.textSecondary,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(shiftType.toUpperCase(), style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold)),
                backgroundColor: accentColor.withOpacity(0.2),
                labelStyle: TextStyle(color: accentColor),
                side: BorderSide(color: accentColor.withOpacity(0.5)),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Text(
            'Working Days: ${days.join(', ')}',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.white,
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

