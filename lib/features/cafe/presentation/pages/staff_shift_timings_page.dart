import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_card.dart';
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
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Close Form' : 'New Shift',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(color: NeonTheme.neonGreen),
              )
            : RefreshIndicator(
                onRefresh: _fetchShifts,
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
                                Icons.access_time_rounded,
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
                                    'CAFE STAFF SHIFT TIMINGS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage staff schedules',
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
                    // Stats
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: PremiumStatCard(
                                title: 'Morning',
                                value: '$morningShifts',
                                icon: Icons.wb_sunny_rounded,
                                accentColor: NeonTheme.neonYellow,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: PremiumStatCard(
                                title: 'Evening',
                                value: '$eveningShifts',
                                icon: Icons.nightlight_round_rounded,
                                accentColor: NeonTheme.neonBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Form
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Container(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonBlue,
                            enableGlow: true,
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
                                  prefixIcon: Icon(Icons.person_rounded, size: 20.sp),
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
                    // Section Header
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Text(
                          'SHIFT TIMINGS',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18.sp,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Shift Timings List
                    _staffShifts.isEmpty
                        ? SliverToBoxAdapter(
                            child: Container(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                              child: PremiumCard(
                                padding: EdgeInsets.all(40.w),
                                borderRadius: 20.0,
                                accentColor: NeonTheme.neonGreen,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.access_time_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                    SizedBox(height: 20.h),
                                    Text(
                                      'No shift timings',
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w700,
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
                                  child: _buildShiftCard(_staffShifts[index]),
                                );
                              },
                              childCount: _staffShifts.length,
                            ),
                          ),
                    // Bottom padding for FAB
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)),
                  ],
                ),
              ),
            ),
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

