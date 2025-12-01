import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/services/spivi_service.dart' as spivi;
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class TrainingPlanViewPage extends StatelessWidget {
  const TrainingPlanViewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> plan = <Map<String, String>>[
      <String, String>{'name': 'Squat', 'reps': '5x5', 'day': 'Mon'},
      <String, String>{'name': 'Bench Press', 'reps': '5x5', 'day': 'Wed'},
      <String, String>{'name': 'Deadlift', 'reps': '1x5', 'day': 'Fri'},
    ];
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'My Training Plan',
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
      body: Column(
        children: [
          // SPIVI CTA Banner
          _buildSpiviCtaBanner(),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
              itemCount: plan.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, int i) {
                final Map<String, String> e = plan[i];
                return ListTile(
                  leading: CircleAvatar(child: Text(e['day']![0])),
                  title: Text(e['name']!),
                  subtitle: Text('${e['reps']} • ${e['day']}'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpiviCtaBanner() {
    return Container(
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6B46C1), Color(0xFF9333EA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.directions_bike, color: Colors.white, size: 40.sp),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Book SPIVI Cycling', style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Reserve your spot for interactive cycling sessions',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await spivi.SPIVIService.launchSPIVIApp();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF9333EA),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
            ),
            child: const Text('Book Now'),
          ),
        ],
      ),
    );
  }
}


