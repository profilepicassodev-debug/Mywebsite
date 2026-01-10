import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/providers/auth_controller.dart';

class NutritionistObservationsPage extends StatefulWidget {
  const NutritionistObservationsPage({super.key});

  @override
  State<NutritionistObservationsPage> createState() => _NutritionistObservationsPageState();
}

class _NutritionistObservationsPageState extends State<NutritionistObservationsPage> {
  final _authController = Get.find<AuthController>();
  
  final List<Map<String, dynamic>> _observations = [
    {
      'id': 1,
      'date': DateTime(2025, 1, 10),
      'nutritionist': 'Dr. Priya Sharma',
      'category': 'Progress',
      'title': 'Excellent Progress on Current Diet Plan',
      'observation': 'Member is showing excellent adherence to the prescribed diet plan. Weight loss of 2.5kg in last month is healthy and sustainable. Body fat percentage decreased by 1.8%. Continue with current macro distribution.',
      'recommendations': [
        'Continue with current meal plan',
        'Increase protein by 10g/day to support muscle growth',
        'Add more green vegetables for micronutrients',
      ],
      'nextReview': DateTime(2025, 2, 10),
      'priority': 'low',
    },
    {
      'id': 2,
      'date': DateTime(2025, 1, 5),
      'nutritionist': 'Dr. Priya Sharma',
      'category': 'Concern',
      'title': 'Low Water Intake Observed',
      'observation': 'Member is not meeting daily water intake targets. Currently consuming only 2L/day against recommended 4L/day. This may affect metabolism and recovery.',
      'recommendations': [
        'Set hourly water intake reminders',
        'Carry water bottle at all times',
        'Track water intake in app',
        'Increase intake gradually',
      ],
      'nextReview': DateTime(2025, 1, 20),
      'priority': 'high',
    },
    {
      'id': 3,
      'date': DateTime(2024, 12, 28),
      'nutritionist': 'Dr. Priya Sharma',
      'category': 'Adjustment',
      'title': 'Diet Plan Adjustment for Increased Activity',
      'observation': 'Member has increased training intensity. Current calorie intake may be insufficient. Adjusted daily calorie target from 2200 to 2400 kcal. Added pre-workout and post-workout nutrition.',
      'recommendations': [
        'Consume complex carbs 2 hours before training',
        'Take protein shake within 30 min after workout',
        'Add healthy fats for sustained energy',
        'Monitor energy levels throughout day',
      ],
      'nextReview': DateTime(2025, 1, 15),
      'priority': 'medium',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final user = _authController.currentUser;
    
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Aesthetic Header - Full Width (Member Design System Style)
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: NeonTheme.neonPurple.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.visibility_rounded,
                        color: NeonTheme.neonPurple,
                        size: 28.sp,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'NUTRITIONIST OBSERVATIONS',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'View nutrition observations',
                            style: NeonTheme.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.filter_list_rounded, color: NeonTheme.neonPurple),
                      onPressed: _showFilterDialog,
                      tooltip: 'Filter',
                    ),
                  ],
                ),
              ),
            ),
            // Member Info Card
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                child: PremiumCard(
                  padding: EdgeInsets.all(20.w),
                  borderRadius: 20.0,
                  accentColor: NeonTheme.neonPurple,
                  enableGlow: true,
                  child: Row(
                    children: [
                      Container(
                        width: 60.w,
                        height: 60.w,
                        decoration: BoxDecoration(
                          color: NeonTheme.neonPurple.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            user?.name.substring(0, 1).toUpperCase() ?? 'M',
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.bold,
                              color: NeonTheme.neonPurple,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? 'Member',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'ID: ${user?.id ?? 'N/A'}',
                              style: TextStyle(
                                color: NeonTheme.textSecondary,
                                fontSize: 14.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Observations List
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                    child: _buildObservationCard(_observations[index]),
                  );
                },
                childCount: _observations.length,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildObservationCard(Map<String, dynamic> observation) {
    final priority = observation['priority'] ?? 'low';
    final priorityColor = priority == 'high'
        ? NeonTheme.neonRed
        : priority == 'medium'
            ? NeonTheme.neonYellow
            : NeonTheme.neonGreen;
    final category = observation['category'] ?? 'General';
    final date = observation['date'] as DateTime?;
    final subtitle = date != null
        ? '${DateFormat('dd MMM yyyy').format(date)} • $category'
        : category;

    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 20.0,
      accentColor: priorityColor,
      enableGlow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      observation['title'] ?? 'Observation',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: NeonTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: priorityColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: priorityColor.withOpacity(0.5)),
                ),
                child: Text(
                  priority.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: priorityColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            observation['observation'] ?? '',
            style: TextStyle(
              fontSize: 14.sp,
              color: NeonTheme.textSecondary,
              height: 1.5,
            ),
          ),
          if (observation['recommendations'] != null && (observation['recommendations'] as List).isNotEmpty) ...[
            SizedBox(height: 16.h),
            Divider(color: NeonTheme.bgCardLight),
            SizedBox(height: 12.h),
            Text(
              'Recommendations:',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8.h),
            ...(observation['recommendations'] as List).map<Widget>((rec) {
              return Padding(
                padding: EdgeInsets.only(bottom: 6.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle_outline, size: 16.sp, color: priorityColor),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        rec.toString(),
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: NeonTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
          if (observation['nextReview'] != null) ...[
            SizedBox(height: 16.h),
            Divider(color: NeonTheme.bgCardLight),
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded, size: 16.sp, color: NeonTheme.neonBlue),
                SizedBox(width: 8.w),
                Text(
                  'Next Review: ${DateFormat('dd MMM yyyy').format(observation['nextReview'] as DateTime)}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: NeonTheme.neonBlue,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showFilterDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text('Filter Observations', style: TextStyle(color: Colors.white)),
        content: Text('Filter functionality coming soon', style: TextStyle(color: NeonTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Close', style: TextStyle(color: NeonTheme.neonGreen)),
          ),
        ],
      ),
    );
  }
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.event, color: Colors.blue, size: 18.sp),
                      SizedBox(width: 8.w),
                      Text(
                        'Next Review: ${DateFormat('MMM d, yyyy').format(observation['nextReview'])}',
                        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.blue),
                      ),
                    ],
                  ),
                ),
                
                SizedBox(height: 12.h),
                
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _viewDetails(observation),
                        icon: Icon(Icons.visibility, size: 16.sp),
                        label: const Text('View Details'),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _markAsRead(observation),
                        icon: Icon(Icons.check, size: 16.sp),
                        label: const Text('Mark Read'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: priorityColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

    switch (category) {
      case 'Progress':
        return Icons.trending_up;
      case 'Concern':
        return Icons.warning_amber;
      case 'Adjustment':
        return Icons.tune;
      default:
        return Icons.notes;
    }
  }

                  leading: Icon(
                    selectedFilter == 'adjustment' ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    color: selectedFilter == 'adjustment' ? NeonTheme.neonGreen : Colors.grey,
                  ),
                  onTap: () {
                    setState(() {
                      selectedFilter = 'adjustment';
                    });
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: NeonTheme.neonGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _viewDetails(Map<String, dynamic> observation) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: NeonTheme.bgCard,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
              ),
              child: Column(
                children: [
                  Container(
                    margin: EdgeInsets.only(top: 12.h, bottom: 20.h),
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: NeonTheme.textSecondary,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      children: [
                        Text(
                          'Observation Details',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          observation['notes'] ?? 'No details available',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: NeonTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

