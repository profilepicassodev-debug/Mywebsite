import 'package:flutter/material.dart';
import 'package:thexl_gym/core/constants/app_colors.dart';
import 'package:thexl_gym/core/constants/app_text_styles.dart';

class WorkoutData {
  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;

  WorkoutData({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    this.color = AppColors.primary,
  });
}

class WorkoutSummary extends StatelessWidget {
  const WorkoutSummary({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final workoutData = [
      WorkoutData(
        label: 'Workouts',
        value: '12',
        unit: 'this week',
        icon: Icons.fitness_center,
      ),
      WorkoutData(
        label: 'Calories',
        value: '1,250',
        unit: 'kcal',
        icon: Icons.local_fire_department,
        color: Colors.orange,
      ),
      WorkoutData(
        label: 'Active Time',
        value: '8',
        unit: 'hours',
        icon: Icons.timer,
        color: Colors.green,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Workout Summary',
              style: AppTextStyles.subtitle1.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                // View all stats
                Navigator.pushNamed(context, '/workout-stats');
              },
              child: Text(
                'View All',
                style: AppTextStyles.button.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: workoutData
                .map((data) => _buildStatItem(context, data))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(BuildContext context, WorkoutData data) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: data.color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            data.icon,
            color: data.color,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          data.value,
          style: AppTextStyles.headline6.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          data.label,
          style: AppTextStyles.caption.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          data.unit,
          style: AppTextStyles.overline.copyWith(
            color: Colors.grey[500],
          ),
        ),
      ],
    );
  }
}
