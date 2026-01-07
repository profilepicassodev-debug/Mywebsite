import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;

class TrainerSlotAllocationPage extends StatefulWidget {
  const TrainerSlotAllocationPage({super.key});

  @override
  State<TrainerSlotAllocationPage> createState() => _TrainerSlotAllocationPageState();
}

class _TrainerSlotAllocationPageState extends State<TrainerSlotAllocationPage> {
  final List<String> _days = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final List<String> _times = <String>['06:00', '07:00', '08:00', '09:00', '10:00', '17:00', '18:00', '19:00', '20:00'];
  final Set<String> _allocated = <String>{};
  bool _loading = true;
  bool _saving = false;
  List<Map<String, dynamic>> _existingSlots = [];

  String _keyOf(int dayIndex, int timeIndex) => '${_days[dayIndex]}-${_times[timeIndex]}';
  
  int _getDayOfWeek(String day) {
    const days = {'Mon': 1, 'Tue': 2, 'Wed': 3, 'Thu': 4, 'Fri': 5, 'Sat': 6, 'Sun': 7};
    return days[day] ?? 1;
  }

  @override
  void initState() {
    super.initState();
    _fetchSlots();
  }

  Future<void> _fetchSlots() async {
    setState(() => _loading = true);
    try {
      final response = await api.trainerApi.getPTSlots();
      List<Map<String, dynamic>> slotsList = [];
      if (response is List) {
        slotsList = List<Map<String, dynamic>>.from(response);
      } else if (response is Map) {
        final responseMap = response as Map<String, dynamic>;
        final responseData = responseMap['data'];
        if (responseData is List) {
          slotsList = (responseData as List).map<Map<String, dynamic>>((e) => e as Map<String, dynamic>).toList();
        }
      }
      
      setState(() {
        _existingSlots = slotsList;
        // Convert existing slots to allocated set
        for (var slot in slotsList) {
          final dayOfWeek = slot['day_of_week'] ?? slot['day'];
          final startTime = slot['start_time'] ?? slot['time'];
          if (dayOfWeek != null && startTime != null) {
            final dayName = _days[dayOfWeek - 1];
            final timeStr = startTime.toString().substring(0, 5); // Get HH:MM format
            _allocated.add('$dayName-$timeStr');
          }
        }
      });
    } catch (e) {
      print('❌ Error fetching slots: $e');
      Get.snackbar('Error', 'Failed to load slots', backgroundColor: NeonTheme.error, colorText: Colors.white);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      // Get current slots to delete ones that are no longer allocated
      final slotsToDelete = <String>[];
      for (var slot in _existingSlots) {
        final dayOfWeek = slot['day_of_week'] ?? slot['day'];
        final startTime = slot['start_time'] ?? slot['time'];
        if (dayOfWeek != null && startTime != null) {
          final dayName = _days[dayOfWeek - 1];
          final timeStr = startTime.toString().substring(0, 5);
          final key = '$dayName-$timeStr';
          if (!_allocated.contains(key)) {
            slotsToDelete.add(slot['id']?.toString() ?? '');
          }
        }
      }
      
      // Delete removed slots
      for (var slotId in slotsToDelete) {
        if (slotId.isNotEmpty) {
          try {
            await api.trainerApi.deletePTSlot(slotId);
          } catch (e) {
            print('⚠️ Error deleting slot $slotId: $e');
          }
        }
      }
      
      // Create new slots
      for (var allocatedKey in _allocated) {
        final parts = allocatedKey.split('-');
        if (parts.length == 2) {
          final dayName = parts[0];
          final timeStr = parts[1];
          final dayOfWeek = _getDayOfWeek(dayName);
          
          // Check if slot already exists
          final exists = _existingSlots.any((slot) {
            final slotDay = slot['day_of_week'] ?? slot['day'];
            final slotTime = slot['start_time'] ?? slot['time'];
            return slotDay == dayOfWeek && slotTime.toString().startsWith(timeStr);
          });
          
          if (!exists) {
            try {
              await api.trainerApi.createPTSlot({
                'day_of_week': dayOfWeek,
                'start_time': timeStr,
                'end_time': _calculateEndTime(timeStr),
                'is_available': true,
              });
            } catch (e) {
              print('⚠️ Error creating slot $allocatedKey: $e');
            }
          }
        }
      }
      
      Get.snackbar('Success', 'Slots saved successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
      _fetchSlots(); // Refresh to get updated list
    } catch (e) {
      Get.snackbar('Error', 'Failed to save slots: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
    } finally {
      setState(() => _saving = false);
    }
  }
  
  String _calculateEndTime(String startTime) {
    try {
      final parts = startTime.split(':');
      final hour = int.parse(parts[0]);
      final minute = parts.length > 1 ? int.parse(parts[1]) : 0;
      final endHour = (hour + 1) % 24;
      return '${endHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return startTime;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Slot Allocation',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
              child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
              child: Text(
                'Weekly Calendar',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Expanded(
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonGreen),
                child: Column(
                  children: [
                    Row(
                      children: [
                        SizedBox(width: 70.w),
                        ..._days.map((String d) => Expanded(
                              child: Center(
                                child: Text(
                                  d,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            )),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _times.length,
                        itemBuilder: (_, int t) {
                          return SizedBox(
                            height: 56.h,
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 70.w,
                                  child: Text(
                                    _times[t],
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ),
                                ...List<Widget>.generate(_days.length, (int d) {
                                  final String k = _keyOf(d, t);
                                  final bool on = _allocated.contains(k);
                                  return Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.all(4.w),
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: on ? NeonTheme.neonGreen : NeonTheme.bgCardLight,
                                          foregroundColor: on ? Colors.black : Colors.white,
                                          padding: EdgeInsets.zero,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8.r),
                                          ),
                                        ),
                                        onPressed: () => setState(() {
                                          if (on) {
                                            _allocated.remove(k);
                                          } else {
                                            _allocated.add(k);
                                          }
                                        }),
                                        child: Icon(
                                          on ? Icons.check_rounded : Icons.add_rounded,
                                          size: 18.sp,
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: NeonTheme.neonGreen,
                foregroundColor: Colors.black,
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: _saving
                  ? SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                      ),
                    )
                  : Text(
                      'Save Slots',
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}


