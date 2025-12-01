import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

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

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Trainer Slot Allocation',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Weekly Calendar'),
            SizedBox(height: 12.h),
            Expanded(
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      SizedBox(width: 70.w),
                      ..._days.map((String d) => Expanded(child: Center(child: Text(d)))),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _times.length,
                      itemBuilder: (_, int t) {
                        return SizedBox(
                          height: 56.h,
                          child: Row(
                            children: <Widget>[
                              SizedBox(width: 70.w, child: Text(_times[t])),
                              ...List<Widget>.generate(_days.length, (int d) {
                                final String k = _keyOf(d, t);
                                final bool on = _allocated.contains(k);
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.all(4.w),
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(backgroundColor: on ? Colors.green : null),
                                      onPressed: () => setState(() {
                                        if (on) {
                                          _allocated.remove(k);
                                        } else {
                                          _allocated.add(k);
                                        }
                                      }),
                                      child: Icon(on ? Icons.check : Icons.add, size: 18.sp),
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
            SizedBox(height: 12.h),
            ElevatedButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Slots saved'))),
              child: const Text('Save Slots'),
            )
          ],
        ),
      ),
    );
  }
}


