import 'package:flutter/material.dart';
import 'package:thexl_gym/core/constants/app_colors.dart';
import 'package:thexl_gym/core/constants/app_text_styles.dart';

class QuickActionItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  QuickActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.primary,
  });
}

class QuickActions extends StatelessWidget {
  const QuickActions({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final actions = [
      QuickActionItem(
        icon: Icons.calendar_today,
        label: 'Book Class',
        onTap: () {
          // Navigate to class booking
          Navigator.pushNamed(context, '/book-class');
        },
      ),
      QuickActionItem(
        icon: Icons.fitness_center,
        label: 'Workout',
        onTap: () {
          // Navigate to workout plans
          Navigator.pushNamed(context, '/workouts');
        },
      ),
      QuickActionItem(
        icon: Icons.restaurant_menu,
        label: 'Nutrition',
        onTap: () {
          // Navigate to nutrition
          Navigator.pushNamed(context, '/nutrition');
        },
      ),
      QuickActionItem(
        icon: Icons.payment,
        label: 'Payments',
        onTap: () {
          // Navigate to payments
          Navigator.pushNamed(context, '/payments');
        },
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: AppTextStyles.subtitle1.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return _buildActionItem(context, action);
          },
        ),
      ],
    );
  }

  Widget _buildActionItem(BuildContext context, QuickActionItem action) {
    return GestureDetector(
      onTap: action.onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: action.color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              action.icon,
              color: action.color,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              action.label,
              style: AppTextStyles.caption.copyWith(
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
