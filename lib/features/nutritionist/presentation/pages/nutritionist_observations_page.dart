import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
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
    
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Nutritionist Observations',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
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
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.05),
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: AppTheme.primaryBlue,
                  child: Text(
                    user?.name.substring(0, 1).toUpperCase() ?? 'M',
                    style: TextStyle(fontSize: 20.sp, color: Colors.white),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Member',
                        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Total Observations: ${_observations.length}',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13.sp),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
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
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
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
      margin: EdgeInsets.only(bottom: 16),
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
            padding: EdgeInsets.all(16.w),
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
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        observation['title'],
                        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: priorityColor,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        (observation['priority'] as String).toUpperCase(),
                        style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14.sp, color: Colors.grey.shade600),
                    SizedBox(width: 4.w),
                    Text(
                      DateFormat('MMM d, yyyy').format(observation['date']),
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12.sp),
                    ),
                    SizedBox(width: 16.w),
                    Icon(Icons.person, size: 14.sp, color: Colors.grey.shade600),
                    SizedBox(width: 4.w),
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
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Observation Text
                Text('Observation:', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                SizedBox(height: 6.h),
                Text(
                  observation['observation'],
                  style: TextStyle(fontSize: 14.sp, height: 1.5),
                ),
                
                SizedBox(height: 16.h),
                
                // Recommendations
                Text('Recommendations:', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                SizedBox(height: 8.h),
                ...(observation['recommendations'] as List<String>).map((rec) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.arrow_right, color: priorityColor, size: 20.sp),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(rec, style: TextStyle(fontSize: 13.sp)),
                        ),
                      ],
                    ),
                  );
                }),
                
                SizedBox(height: 16.h),
                
                // Next Review
                Container(
                  padding: EdgeInsets.all(12.w),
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
        content: StatefulBuilder(
          builder: (context, setState) {
            String selectedFilter = 'all';
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text('All'),
                  leading: Icon(
                    selectedFilter == 'all' ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    color: selectedFilter == 'all' ? AppTheme.primary : Colors.grey,
                  ),
                  onTap: () {
                    setState(() {
                      selectedFilter = 'all';
                    });
                  },
                ),
                ListTile(
                  title: const Text('Progress'),
                  leading: Icon(
                    selectedFilter == 'progress' ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    color: selectedFilter == 'progress' ? AppTheme.primary : Colors.grey,
                  ),
                  onTap: () {
                    setState(() {
                      selectedFilter = 'progress';
                    });
                  },
                ),
                ListTile(
                  title: const Text('Concerns'),
                  leading: Icon(
                    selectedFilter == 'concern' ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    color: selectedFilter == 'concern' ? AppTheme.primary : Colors.grey,
                  ),
                  onTap: () {
                    setState(() {
                      selectedFilter = 'concern';
                    });
                  },
                ),
                ListTile(
                  title: const Text('Adjustments'),
                  leading: Icon(
                    selectedFilter == 'adjustment' ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    color: selectedFilter == 'adjustment' ? AppTheme.primary : Colors.grey,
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
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.all(20.w),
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
                  SizedBox(height: 20.h),
                  Text(
                    observation['title'],
                    style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    observation['observation'],
                    style: TextStyle(fontSize: 15.sp, height: 1.6),
                  ),
                  SizedBox(height: 24.h),
                  Text('Detailed Recommendations:', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12.h),
                  ...(observation['recommendations'] as List<String>).map((rec) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: EdgeInsets.only(top: 4),
                            width: 6.w,
                            height: 6.h,
                            decoration: const BoxDecoration(
                              color: AppTheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(rec, style: TextStyle(fontSize: 14.sp, height: 1.5)),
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

