import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/neon_theme.dart';

class MemberMedicalViewPage extends StatelessWidget {
  const MemberMedicalViewPage({super.key});

  @override
  Widget build(BuildContext context) {
    // In a real app, this would fetch member medical data from API
    // For now, using placeholder data
    final allergies = 'Peanuts, Lactose';
    final injuries = 'Knee ACL (2019), Shoulder impingement';
    final notes = 'Avoid deep squats; prefer leg press.';

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Member Medical Details',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            margin: EdgeInsets.only(bottom: 12.h),
            decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonRed),
            child: ListTile(
              leading: Container(
                padding: EdgeInsets.all(12.w),
                decoration: NeonTheme.iconContainer(NeonTheme.neonRed),
                child: Icon(Icons.warning_rounded, color: NeonTheme.neonRed, size: 24.sp),
              ),
              title: Text(
                'Allergies',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  color: Colors.white,
                ),
              ),
              subtitle: Text(
                allergies,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: NeonTheme.textSecondary,
                ),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.all(16.w),
            margin: EdgeInsets.only(bottom: 12.h),
            decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonOrange),
            child: ListTile(
              leading: Container(
                padding: EdgeInsets.all(12.w),
                decoration: NeonTheme.iconContainer(NeonTheme.neonOrange),
                child: Icon(Icons.healing_rounded, color: NeonTheme.neonOrange, size: 24.sp),
              ),
              title: Text(
                'Injuries',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  color: Colors.white,
                ),
              ),
              subtitle: Text(
                injuries,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: NeonTheme.textSecondary,
                ),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.all(16.w),
            margin: EdgeInsets.only(bottom: 12.h),
            decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
            child: ListTile(
              leading: Container(
                padding: EdgeInsets.all(12.w),
                decoration: NeonTheme.iconContainer(NeonTheme.neonBlue),
                child: Icon(Icons.note_rounded, color: NeonTheme.neonBlue, size: 24.sp),
              ),
              title: Text(
                'Notes',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  color: Colors.white,
                ),
              ),
              subtitle: Text(
                notes,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: NeonTheme.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


