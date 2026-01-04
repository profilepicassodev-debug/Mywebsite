import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';

class TrainerSlotAllocationPage extends StatefulWidget {
  const TrainerSlotAllocationPage({super.key});

  @override
  State<TrainerSlotAllocationPage> createState() => _TrainerSlotAllocationPageState();
}

class _TrainerSlotAllocationPageState extends State<TrainerSlotAllocationPage> {
  final List<String> _days = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  final List<String> _times = <String>['07:00', '08:00', '09:00', '17:00', '18:00'];
  final Set<String> _allocated = <String>{'Mon-08:00', 'Wed-17:00'};

  String _keyOf(int dayIndex, int timeIndex) => '${_days[dayIndex]}-${_times[timeIndex]}';

  void _save() {
    Get.snackbar('Success', 'Slots saved', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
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
      body: Padding(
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
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: NeonTheme.neonGreen,
                foregroundColor: Colors.black,
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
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


