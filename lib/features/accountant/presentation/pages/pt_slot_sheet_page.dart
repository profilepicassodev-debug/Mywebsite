import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class PTSlotSheetPage extends StatefulWidget {
  const PTSlotSheetPage({super.key});

  @override
  State<PTSlotSheetPage> createState() => _PTSlotSheetPageState();
}

class _PTSlotSheetPageState extends State<PTSlotSheetPage> {
  final RxList<dynamic> _slots = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final RxBool _showForm = false.obs;
  final Rx<DateTime> _selectedDate = DateTime.now().obs;
  final TextEditingController _timeSlotController = TextEditingController();
  final TextEditingController _trainerIdController = TextEditingController();
  final RxString _sessionType = 'regular'.obs;
  final RxString _status = 'available'.obs;

  @override
  void initState() {
    super.initState();
    _fetchSlots();
  }

  @override
  void dispose() {
    _timeSlotController.dispose();
    _trainerIdController.dispose();
    super.dispose();
  }

  Future<void> _fetchSlots() async {
    _isLoading.value = true;
    try {
      print('📡 Fetching PT slots...');
      final response = await api.accountantApi.getPTSlotSheet(
        params: {
          'dateFrom': DateFormat('yyyy-MM-dd').format(_selectedDate.value.subtract(const Duration(days: 7))),
          'dateTo': DateFormat('yyyy-MM-dd').format(_selectedDate.value.add(const Duration(days: 7))),
        },
      );
      print('✅ PT slots response: ${response.runtimeType}');
      
      if (response is List) {
        _slots.value = response;
        print('✅ Loaded ${_slots.length} PT slots');
      } else if (response is Map) {
        final data = (response as Map)['data'];
        _slots.value = data != null && data is List ? data : <dynamic>[];
        print('✅ Loaded ${_slots.length} PT slots from data');
      } else {
        _slots.value = <dynamic>[];
        print('⚠️ Unexpected response format');
      }
    } catch (e) {
      print('❌ Error fetching PT slots: $e');
      Get.snackbar('Error', 'Failed to fetch slots: ${e.toString()}');
      _slots.value = <dynamic>[];
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _createSlot() async {
    if (_timeSlotController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill time slot.');
      return;
    }

    try {
      final payload = {
        'date': DateFormat('yyyy-MM-dd').format(_selectedDate.value),
        'time_slot': _timeSlotController.text,
        'trainer_id': _trainerIdController.text.isEmpty ? null : _trainerIdController.text,
        'session_type': _sessionType.value,
        'status': _status.value,
      };
      print('📤 Creating PT slot: $payload');
      await api.accountantApi.createPTSlot(payload);
      Get.snackbar('Success', 'Slot created successfully!');
      _showForm.value = false;
      _clearForm();
      _fetchSlots();
    } catch (e) {
      print('❌ Error creating PT slot: $e');
      Get.snackbar('Error', 'Failed to create slot: ${e.toString()}');
    }
  }

  void _clearForm() {
    _timeSlotController.clear();
    _trainerIdController.clear();
    _sessionType.value = 'regular';
    _status.value = 'available';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return NeonTheme.neonGreen;
      case 'booked':
        return NeonTheme.warning;
      case 'completed':
        return NeonTheme.neonBlue;
      default:
        return NeonTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('PT Slot Sheet', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () => _showForm.value = !_showForm.value,
            icon: Icon(_showForm.value ? Icons.close_rounded : Icons.add_rounded, color: Colors.white, size: 24.sp),
            tooltip: _showForm.value ? 'Close Form' : 'Add Slot',
          ),
          IconButton(
            onPressed: _fetchSlots,
            icon: Icon(Icons.refresh_rounded, color: Colors.white, size: 24.sp),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple));
        }

        return RefreshIndicator(
          onRefresh: _fetchSlots,
          color: NeonTheme.neonPurple,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(16.w),
                  margin: EdgeInsets.only(bottom: 16.h),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: NeonTheme.bgCardLight, width: 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonBlue.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(Icons.calendar_today_rounded, size: 24.sp, color: NeonTheme.neonBlue),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate.value,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2025),
                              builder: (context, child) {
                                return Theme(
                                  data: ThemeData.dark().copyWith(
                                    primaryColor: NeonTheme.neonBlue,
                                    colorScheme: ColorScheme.dark(primary: NeonTheme.neonBlue),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (date != null) {
                              _selectedDate.value = date;
                              _fetchSlots();
                            }
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Selected Date',
                                style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                DateFormat('MMM dd, yyyy').format(_selectedDate.value),
                                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: NeonTheme.textSecondary),
                    ],
                  ),
                ),

                Obx(() => _showForm.value
                    ? Container(
                        padding: EdgeInsets.all(20.w),
                        margin: EdgeInsets.only(bottom: 16.h),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: NeonTheme.bgCardLight, width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Add New Slot', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                            SizedBox(height: 20.h),
                            TextFormField(
                              controller: _timeSlotController,
                              style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                              decoration: InputDecoration(
                                labelText: 'Time Slot (HH:mm)',
                                labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                prefixIcon: Icon(Icons.access_time_rounded, color: NeonTheme.neonBlue),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.95),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                                contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            TextFormField(
                              controller: _trainerIdController,
                              style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                              decoration: InputDecoration(
                                labelText: 'Trainer ID (Optional)',
                                labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                prefixIcon: Icon(Icons.person_rounded, color: NeonTheme.neonBlue),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.95),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2)),
                                contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: DropdownButtonFormField<String>(
                                value: _sessionType.value,
                                decoration: InputDecoration(
                                  labelText: 'Session Type',
                                  labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                  border: InputBorder.none,
                                ),
                                dropdownColor: Colors.white,
                                style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                items: const [
                                  DropdownMenuItem(value: 'regular', child: Text('Regular')),
                                  DropdownMenuItem(value: 'trial', child: Text('Trial')),
                                  DropdownMenuItem(value: 'assessment', child: Text('Assessment')),
                                ],
                                onChanged: (value) => _sessionType.value = value ?? 'regular',
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: DropdownButtonFormField<String>(
                                value: _status.value,
                                decoration: InputDecoration(
                                  labelText: 'Status',
                                  labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                  border: InputBorder.none,
                                ),
                                dropdownColor: Colors.white,
                                style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                items: const [
                                  DropdownMenuItem(value: 'available', child: Text('Available')),
                                  DropdownMenuItem(value: 'booked', child: Text('Booked')),
                                  DropdownMenuItem(value: 'completed', child: Text('Completed')),
                                ],
                                onChanged: (value) => _status.value = value ?? 'available',
                              ),
                            ),
                            SizedBox(height: 24.h),
                            ElevatedButton(
                              onPressed: _createSlot,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: NeonTheme.neonGreen,
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                                elevation: 0,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check_rounded, color: Colors.black, size: 20.sp),
                                  SizedBox(width: 8.w),
                                  Text('Add Slot', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink()),

                if (_slots.isEmpty)
                  Container(
                    padding: EdgeInsets.all(40.w),
                    margin: EdgeInsets.only(top: 20.h),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.calendar_today_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                          SizedBox(height: 16.h),
                          Text(
                            'No slots found',
                            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...(_slots.map((slot) {
                    return _buildSlotCard(slot as Map<String, dynamic>);
                  }).toList()),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSlotCard(Map<String, dynamic> slot) {
    final date = slot['date'] ?? slot['slot_date'] ?? 'N/A';
    final timeSlot = slot['time_slot'] ?? slot['start_time'] ?? 'N/A';
    final status = (slot['status'] ?? 'available').toString();
    final sessionType = slot['session_type'] ?? 'regular';
    final statusColor = _getStatusColor(status);

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: statusColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: NeonTheme.neonPurple.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonPurple, size: 28.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  timeSlot.toString(),
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 6.h),
                Text(
                  date.toString(),
                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                ),
                SizedBox(height: 4.h),
                Text(
                  '$sessionType • ${status.toUpperCase()}',
                  style: TextStyle(fontSize: 12.sp, color: NeonTheme.textTertiary),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              status.toUpperCase(),
              style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: statusColor),
            ),
          ),
        ],
      ),
    );
  }
}
