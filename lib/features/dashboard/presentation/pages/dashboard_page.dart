import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:thexl_gym/core/constants/app_colors.dart';
import 'package:thexl_gym/core/constants/app_text_styles.dart';
import 'package:thexl_gym/core/widgets/glass_widgets.dart';
import 'package:thexl_gym/features/dashboard/presentation/widgets/quick_actions.dart';
import 'package:thexl_gym/features/dashboard/presentation/widgets/upcoming_classes.dart';
import 'package:thexl_gym/features/dashboard/presentation/widgets/workout_summary.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              const QuickActions(),
              const SizedBox(height: 24),
              const WorkoutSummary(),
              const SizedBox(height: 24),
              const UpcomingClasses(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back,',
                  style: AppTextStyles.subtitle1,
                ),
                const SizedBox(height: 4),
                Consumer<AuthProvider>(
                  builder: (context, auth, _) {
                    final userName = auth.user?.name ?? 'Member';
                    return Text(
                      userName,
                      style: AppTextStyles.headline4.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
              ],
            ),
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary,
              child: Icon(
                Icons.person_outline,
                color: AppColors.white,
                size: 28,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.fitness_center,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Next Workout',
                      style: AppTextStyles.subtitle2,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Chest & Back Day',
                      style: AppTextStyles.bodyText1.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Today at 6:00 PM',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ],
    );
  }
}
