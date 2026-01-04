import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';

class TrainingPlanBuilderPage extends StatefulWidget {
  const TrainingPlanBuilderPage({super.key});

  @override
  State<TrainingPlanBuilderPage> createState() => _TrainingPlanBuilderPageState();
}

class _TrainingPlanBuilderPageState extends State<TrainingPlanBuilderPage> {
  final List<String> _exercises = <String>['Squat', 'Bench Press', 'Deadlift', 'Pull-ups', 'Plank'];
  final List<String> _plan = <String>[];
  final TextEditingController _custom = TextEditingController();

  void _add(String name) {
    if (name.trim().isEmpty) return;
    setState(() => _plan.add(name));
  }

  void _save() {
    Get.snackbar('Success', 'Training plan saved', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
  }

  void _remove(int index) {
    setState(() {
      _plan.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Training Plan Builder',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _save,
            icon: Icon(Icons.save_rounded, color: NeonTheme.neonGreen),
          )
        ],
      ),
      body: Row(
        children: [
          Expanded(
            child: Container(
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(16.w),
              decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
              child: ListView(
                children: [
                  Text(
                    'Exercise Templates',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  ..._exercises.map((String e) => Container(
                        margin: EdgeInsets.only(bottom: 8.h),
                        decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonGreen),
                        child: ListTile(
                          title: Text(
                            e,
                            style: TextStyle(color: Colors.white, fontSize: 15.sp, fontWeight: FontWeight.w600),
                          ),
                          trailing: IconButton(
                            icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen),
                            onPressed: () => _add(e),
                          ),
                        ),
                      )),
                  Divider(color: NeonTheme.bgCardLight, height: 32.h),
                  Text(
                    'Custom Exercise',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: TextField(
                            controller: _custom,
                            style: TextStyle(color: Colors.black, fontSize: 15.sp),
                            decoration: InputDecoration(
                              hintText: 'Enter exercise name',
                              hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      ElevatedButton(
                        onPressed: () {
                          _add(_custom.text);
                          _custom.clear();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.neonGreen,
                          foregroundColor: Colors.black,
                          padding: EdgeInsets.all(14.w),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        ),
                        child: Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          VerticalDivider(width: 1, color: NeonTheme.bgCardLight),
          Expanded(
            child: Container(
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(16.w),
              decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonPurple),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Training Plan',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Expanded(
                    child: _plan.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.fitness_center_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: 16.h),
                                Text(
                                  'No exercises added yet',
                                  style: TextStyle(fontSize: 16.sp, color: NeonTheme.textSecondary),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: _plan.length,
                            itemBuilder: (_, int i) => Container(
                              margin: EdgeInsets.only(bottom: 8.h),
                              decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonPurple),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: NeonTheme.neonPurple.withOpacity(0.2),
                                  child: Text(
                                    '${i + 1}',
                                    style: TextStyle(
                                      color: NeonTheme.neonPurple,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  _plan[i],
                                  style: TextStyle(color: Colors.white, fontSize: 15.sp, fontWeight: FontWeight.w600),
                                ),
                                trailing: IconButton(
                                  icon: Icon(Icons.delete_outline_rounded, color: NeonTheme.neonRed),
                                  onPressed: () => _remove(i),
                                ),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


