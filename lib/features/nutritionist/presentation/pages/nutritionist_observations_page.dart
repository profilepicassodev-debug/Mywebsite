import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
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
      appBar: AppBar(
        title: const Text('Nutritionist Observations'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
            tooltip: 'Filter',
          ),
        ],
      ),
      body: Column(
        children: [
          // Member Info Header
          Container(
            padding: const EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.05),
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: AppTheme.primary,
                  child: Text(
                    user?.name.substring(0, 1).toUpperCase() ?? 'M',
                    style: const TextStyle(fontSize: 20.sp, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Member',
                        style: const TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Total Observations: ${_observations.length}',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13.sp),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.trending_up, color: Colors.green, size: 16.sp),
                      SizedBox(width: 4.w),
                      Text('Progressing', style: TextStyle(color: Colors.green, fontSize: 12.sp, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Observations List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16.w),
              itemCount: _observations.length,
              itemBuilder: (context, index) {
                final observation = _observations[index];
                return _buildObservationCard(observation);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addObservation,
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Observation'),
      ),
    );
  }

  Widget _buildObservationCard(Map<String, dynamic> observation) {
    final priorityColor = _getPriorityColor(observation['priority']);
    final categoryIcon = _getCategoryIcon(observation['category']);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: priorityColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: priorityColor.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(categoryIcon, color: priorityColor, size: 20.sp),
                    const SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        observation['title'],
                        style: const TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: priorityColor,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        (observation['priority'] as String).toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.h),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14.sp, color: Colors.grey.shade600),
                    const SizedBox(width: 4.w),
                    Text(
                      DateFormat('MMM d, yyyy').format(observation['date']),
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12.sp),
                    ),
                    const SizedBox(width: 16.w),
                    Icon(Icons.person, size: 14.sp, color: Colors.grey.shade600),
                    const SizedBox(width: 4.w),
                    Text(
                      observation['nutritionist'],
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12.sp),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Content
          Padding(
            padding: const EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Observation Text
                const Text(
                  'Observation:',
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 6.h),
                Text(
                  observation['observation'],
                  style: const TextStyle(fontSize: 14.sp, height: 1.5),
                ),
                
                const SizedBox(height: 16.h),
                
                // Recommendations
                const Text(
                  'Recommendations:',
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 8.h),
                ...(observation['recommendations'] as List<String>).map((rec) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.arrow_right, color: priorityColor, size: 20.sp),
                        const SizedBox(width: 8.w),
                        Expanded(
                          child: Text(rec, style: const TextStyle(fontSize: 13.sp)),
                        ),
                      ],
                    ),
                  );
                }),
                
                const SizedBox(height: 16.h),
                
                // Next Review
                Container(
                  padding: const EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.event, color: Colors.blue, size: 18.sp),
                      const SizedBox(width: 8.w),
                      Text(
                        'Next Review: ${DateFormat('MMM d, yyyy').format(observation['nextReview'])}',
                        style: const TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.blue),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 12.h),
                
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _viewDetails(observation),
                        icon: const Icon(Icons.visibility, size: 16.sp),
                        label: const Text('View Details'),
                      ),
                    ),
                    const SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _markAsRead(observation),
                        icon: const Icon(Icons.check, size: 16.sp),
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

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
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

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Observations'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('All'),
              leading: Radio(value: 'all', groupValue: 'all', onChanged: (v) {}),
            ),
            ListTile(
              title: const Text('Progress'),
              leading: Radio(value: 'progress', groupValue: 'all', onChanged: (v) {}),
            ),
            ListTile(
              title: const Text('Concerns'),
              leading: Radio(value: 'concern', groupValue: 'all', onChanged: (v) {}),
            ),
            ListTile(
              title: const Text('Adjustments'),
              leading: Radio(value: 'adjustment', groupValue: 'all', onChanged: (v) {}),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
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
          initialChildsize: 0.75.sp,
          minChildsize: 0.5.sp,
          maxChildsize: 0.95.sp,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20.h),
                  Text(
                    observation['title'],
                    style: const TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16.h),
                  Text(
                    observation['observation'],
                    style: const TextStyle(fontSize: 15.sp, height: 1.6),
                  ),
                  const SizedBox(height: 24.h),
                  const Text(
                    'Detailed Recommendations:',
                    style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12.h),
                  ...(observation['recommendations'] as List<String>).map((rec) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            width: 6.w,
                            height: 6.h,
                            decoration: const BoxDecoration(
                              color: AppTheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12.w),
                          Expanded(
                            child: Text(rec, style: const TextStyle(fontSize: 14.sp, height: 1.5)),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _markAsRead(Map<String, dynamic> observation) {
    Get.snackbar(
      'Marked as Read',
      'Observation "${observation['title']}" marked as read',
      backgroundColor: Colors.green.withValues(alpha: 0.2),
      icon: const Icon(Icons.check_circle, color: Colors.green),
    );
  }

  void _addObservation() {
    Get.snackbar(
      'Coming Soon',
      'Add observation feature (Nutritionist only)',
      backgroundColor: AppTheme.primary.withValues(alpha: 0.2),
    );
  }
}

