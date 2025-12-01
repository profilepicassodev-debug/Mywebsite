import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class PTSlotSheetPage extends StatefulWidget {
  const PTSlotSheetPage({super.key});

  @override
  State<PTSlotSheetPage> createState() => _PTSlotSheetPageState();
}

class _PTSlotSheetPageState extends State<PTSlotSheetPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _slots = [];
  List<Map<String, dynamic>> _trainers = [];
  DateTime _selectedWeek = DateTime.now();
  final _formKey = GlobalKey<FormState>();
  final _trainerIdController = TextEditingController();
  final _memberIdController = TextEditingController();
  final _timeSlotController = TextEditingController();
  String _sessionType = 'regular';
  String _status = 'scheduled';
  DateTime? _slotDate;

  final List<String> _timeSlots = [
    '06:00', '07:00', '08:00', '09:00', '10:00', '11:00', '12:00',
    '13:00', '14:00', '15:00', '16:00', '17:00', '18:00', '19:00', '20:00', '21:00'
  ];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  DateTime _getWeekStart(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  DateTime _getWeekEnd(DateTime date) {
    return date.add(Duration(days: 7 - date.weekday));
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final weekStart = _getWeekStart(_selectedWeek);
      final weekEnd = _getWeekEnd(_selectedWeek);

      final slotsResponse = await _apiService.get(
        '/accountant/pt-slot-sheet',
        queryParams: {
          'dateFrom': DateFormat('yyyy-MM-dd').format(weekStart),
          'dateTo': DateFormat('yyyy-MM-dd').format(weekEnd),
        },
      );
      final trainersResponse = await _apiService.get('/staff');

      if (slotsResponse.statusCode == 200) {
        final data = json.decode(slotsResponse.body);
        setState(() {
          _slots = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
      if (trainersResponse.statusCode == 200) {
        final data = json.decode(trainersResponse.body);
        final allStaff = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        setState(() {
          _trainers = allStaff.where((s) =>
            s['role']?.toString().toLowerCase().contains('trainer') == true ||
            s['department']?.toString().toLowerCase() == 'fitness'
          ).toList();
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch data');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createSlot() async {
    if (!_formKey.currentState!.validate()) return;
    if (_slotDate == null) {
      Get.snackbar('Error', 'Please select date');
      return;
    }

    try {
      final response = await _apiService.post(
        '/accountant/pt-slot-sheet',
        body: {
          'trainer_id': _trainerIdController.text,
          'member_id': _memberIdController.text,
          'date': _slotDate!.toIso8601String().split('T')[0],
          'time_slot': _timeSlotController.text,
          'session_type': _sessionType,
          'status': _status,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'PT slot created');
        setState(() {
          _showForm = false;
          _trainerIdController.clear();
          _memberIdController.clear();
          _timeSlotController.clear();
          _slotDate = null;
        });
        _fetchData();
      } else {
        Get.snackbar('Error', 'Failed to create slot');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create slot');
    }
  }

  @override
  Widget build(BuildContext context) {
    final weekStart = _getWeekStart(_selectedWeek);
    final weekEnd = _getWeekEnd(_selectedWeek);

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'PT Slot Sheet',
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
                  GlassCard.strong(
                    padding: EdgeInsets.all(16.w),
                    margin: EdgeInsets.only(bottom: 16.h),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, color: AppTheme.primaryBlue, size: 24.sp),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            '${DateFormat('MMM dd').format(weekStart)} - ${DateFormat('MMM dd, yyyy').format(weekEnd)}',
                            style: AppTheme.titleMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 16.sp,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.chevron_left, color: AppTheme.primaryBlue),
                          onPressed: () {
                            setState(() {
                              _selectedWeek = _selectedWeek.subtract(Duration(days: 7));
                              _fetchData();
                            });
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.chevron_right, color: AppTheme.primaryBlue),
                          onPressed: () {
                            setState(() {
                              _selectedWeek = _selectedWeek.add(Duration(days: 7));
                              _fetchData();
                            });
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
                              'Create PT Slot',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            DropdownButtonFormField<String>(
                              value: _trainerIdController.text.isNotEmpty ? _trainerIdController.text : null,
                              decoration: InputDecoration(
                                labelText: 'Trainer *',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: _trainers.map((t) => DropdownMenuItem(
                                value: t['id']?.toString() ?? t['_id']?.toString(),
                                child: Text(t['name'] ?? 'Unknown'),
                              )).toList(),
                              onChanged: (value) => setState(() => _trainerIdController.text = value ?? ''),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Member ID *',
                              controller: _memberIdController,
                              hintText: 'Enter member ID',
                              prefixIcon: Icons.person_outline,
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: _selectedWeek,
                                  firstDate: weekStart,
                                  lastDate: weekEnd,
                                );
                                if (date != null) {
                                  setState(() => _slotDate = date);
                                }
                              },
                              child: GlassTextField(
                                label: 'Date *',
                                controller: TextEditingController(
                                  text: _slotDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_slotDate!)
                                      : '',
                                ),
                                hintText: 'Select date',
                                prefixIcon: Icons.calendar_today,
                                enabled: false,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _timeSlotController.text.isNotEmpty ? _timeSlotController.text : null,
                              decoration: InputDecoration(
                                labelText: 'Time Slot *',
                                prefixIcon: Icon(Icons.access_time),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: _timeSlots.map((slot) => DropdownMenuItem(
                                value: slot,
                                child: Text(slot),
                              )).toList(),
                              onChanged: (value) => setState(() => _timeSlotController.text = value ?? ''),
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _sessionType,
                              decoration: InputDecoration(
                                labelText: 'Session Type',
                                prefixIcon: Icon(Icons.category),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'regular', child: Text('Regular')),
                                DropdownMenuItem(value: 'trial', child: Text('Trial')),
                                DropdownMenuItem(value: 'renewal', child: Text('Renewal')),
                              ],
                              onChanged: (value) => setState(() => _sessionType = value ?? 'regular'),
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Create',
                                    onPressed: _createSlot,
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
                  StatCard(
                    title: 'Total Slots',
                    value: '${_slots.length}',
                    icon: Icons.event,
                    color: AppTheme.primaryBlue,
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'PT Slots',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_slots.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.event_busy, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No slots',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._slots.map((slot) => _buildSlotCard(slot)),
                ],
              ),
            ),
    );
  }

  Widget _buildSlotCard(Map<String, dynamic> slot) {
    final trainer = _trainers.firstWhere(
      (t) => (t['id'] ?? t['_id']) == slot['trainer_id'],
      orElse: () => {'name': 'Unknown'},
    );
    final slotDate = slot['date'] != null
        ? DateTime.tryParse(slot['date'].toString())
        : null;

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
                child: Icon(Icons.fitness_center, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trainer['name'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Member: ${slot['member_name'] ?? slot['member_id'] ?? 'N/A'}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GlassBadge(
                label: slot['status'] ?? 'scheduled',
                variant: slot['status'] == 'completed'
                    ? BadgeVariant.success
                    : slot['status'] == 'cancelled'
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
              _buildInfoItem('Date', slotDate != null
                  ? DateFormat('dd MMM yyyy').format(slotDate)
                  : 'N/A'),
              _buildInfoItem('Time', slot['time_slot'] ?? 'N/A'),
            ],
          ),
          SizedBox(height: 8.h),
          _buildInfoItem('Type', slot['session_type'] ?? 'N/A'),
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
    _trainerIdController.dispose();
    _memberIdController.dispose();
    _timeSlotController.dispose();
    super.dispose();
  }
}

