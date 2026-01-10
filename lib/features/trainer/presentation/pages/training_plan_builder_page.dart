import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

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
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: Row(
          children: [
            // Exercise Templates
            Expanded(
              child: Container(
                margin: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.neonBlue.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.fitness_center_rounded,
                            color: NeonTheme.neonBlue,
                            size: 28.sp,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TRAINING PLAN BUILDER',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Build custom training plans',
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _save,
                          icon: Icon(Icons.save_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    // Exercise Templates
                    Expanded(
                      child: PremiumCard(
                        padding: EdgeInsets.all(20.w),
                        borderRadius: 20.0,
                        accentColor: NeonTheme.neonBlue,
                        enableGlow: true,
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
                            ..._exercises.map((String e) => Padding(
                                  padding: EdgeInsets.only(bottom: 12.h),
                                  child: PremiumListCard(
                                    title: e,
                                    leadingIcon: Icons.fitness_center_rounded,
                                    accentColor: NeonTheme.neonGreen,
                                    onTap: () => _add(e),
                                    padding: EdgeInsets.all(16.w),
                                    customTrailing: IconButton(
                                      icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen),
                                      onPressed: () => _add(e),
                                    ),
                                  ),
                                )),
                            SizedBox(height: 24.h),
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
                                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                                    decoration: BoxDecoration(
                                      color: NeonTheme.bgCard,
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(color: NeonTheme.bgCardLight),
                                    ),
                                    child: TextField(
                                      controller: _custom,
                                      style: NeonTheme.bodyMedium,
                                      decoration: InputDecoration(
                                        hintText: 'Enter exercise name',
                                        hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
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
                  ],
                ),
              ),
            ),
            // Training Plan
            Expanded(
              child: Container(
                margin: EdgeInsets.fromLTRB(0, 20.w, 20.w, 20.w),
                child: PremiumCard(
                  padding: EdgeInsets.all(20.w),
                  borderRadius: 20.0,
                  accentColor: NeonTheme.neonPurple,
                  enableGlow: true,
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
                                    Icon(Icons.fitness_center_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                    SizedBox(height: 20.h),
                                    Text(
                                      'No exercises added yet',
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w700,
                                        color: NeonTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                itemCount: _plan.length,
                                itemBuilder: (_, int i) => Padding(
                                  padding: EdgeInsets.only(bottom: 12.h),
                                  child: PremiumListCard(
                                    title: _plan[i],
                                    subtitle: 'Exercise ${i + 1}',
                                    leadingIcon: Icons.fitness_center_rounded,
                                    accentColor: NeonTheme.neonPurple,
                                    padding: EdgeInsets.all(16.w),
                                    customTrailing: IconButton(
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
            ),
          ],
        ),
        ),
    );
  }
}


