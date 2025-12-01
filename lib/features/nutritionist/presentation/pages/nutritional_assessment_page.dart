import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/providers/auth_controller.dart';

class NutritionalAssessmentPage extends StatefulWidget {
  const NutritionalAssessmentPage({super.key});

  @override
  State<NutritionalAssessmentPage> createState() => _NutritionalAssessmentPageState();
}

class _NutritionalAssessmentPageState extends State<NutritionalAssessmentPage> {
  final _authController = Get.find<AuthController>();
  
  final Map<String, dynamic> _assessment = {
    'lastUpdated': DateTime.now().subtract(const Duration(days: 3)),
    'dietaryPreference': 'Vegetarian',
    'allergies': ['Nuts', 'Dairy'],
    'waterIntake': 3.5, // liters per day
    'mealFrequency': 5,
    'snackingHabits': 'Occasional',
    'sleepHours': 7,
    'stressLevel': 'Moderate',
    'activityLevel': 'High',
    'supplementsUsed': ['Whey Protein', 'Multivitamin'],
    'currentCalorieIntake': 2200,
    'recommendedCalorieIntake': 2400,
    'proteinIntake': 120,
    'carbIntake': 280,
    'fatIntake': 65,
    'fiberIntake': 28,
    'sugarIntake': 45,
  };

  @override
  Widget build(BuildContext context) {
    final user = _authController.currentUser;
    
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Nutritional Assessment',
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
            icon: Icon(Icons.history),
            onPressed: _showHistory,
            tooltip: 'View History',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Member Info Card
            Card(
              elevation: 2,
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppTheme.primary,
                      child: Text(
                        user?.name.substring(0, 1).toUpperCase() ?? 'M',
                        style: TextStyle(fontSize: 24.sp, color: Colors.white),
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'Member',
                            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'ID: ${user?.id ?? 'N/A'}',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Last Assessment: ${DateFormat('MMM d, yyyy').format(_assessment['lastUpdated'])}',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12.sp),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 24.h),
            
            // Dietary Information
            _buildSectionHeader('Dietary Information', Icons.restaurant_menu),
            SizedBox(height: 12.h),
            _buildInfoCard('Dietary Preference', _assessment['dietaryPreference'], Icons.dining, Colors.green),
            _buildInfoCard('Meal Frequency', '${_assessment['mealFrequency']} meals/day', Icons.schedule, Colors.blue),
            _buildInfoCard('Snacking Habits', _assessment['snackingHabits'], Icons.cookie, Colors.orange),
            _buildInfoCard('Water Intake', '${_assessment['waterIntake']} L/day', Icons.water_drop, Colors.cyan),
            
            // Allergies
            Container(
              margin: EdgeInsets.only(bottom: 12),
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning_amber, color: Colors.red, size: 20.sp),
                      SizedBox(width: 8.w),
                      Text('Allergies & Restrictions', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (_assessment['allergies'] as List<String>).map((allergy) {
                      return Chip(
                        label: Text(allergy),
                        backgroundColor: Colors.red.withValues(alpha: 0.1),
                        deleteIcon: Icon(Icons.close, size: 16.sp),
                        onDeleted: () {
                          // Handle removal
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 24.h),
            
            // Lifestyle Factors
            _buildSectionHeader('Lifestyle Factors', Icons.accessibility_new),
            SizedBox(height: 12.h),
            _buildInfoCard('Activity Level', _assessment['activityLevel'], Icons.directions_run, Colors.purple),
            _buildInfoCard('Sleep Duration', '${_assessment['sleepHours']} hours/night', Icons.bedtime, Colors.indigo),
            _buildInfoCard('Stress Level', _assessment['stressLevel'], Icons.mood, Colors.amber),
            
            SizedBox(height: 24.h),
            
            // Current Nutrition Intake
            _buildSectionHeader('Daily Nutrition Intake', Icons.pie_chart),
            SizedBox(height: 12.h),
            
            // Calorie Intake
            _buildNutritionBar(
              'Calories',
              _assessment['currentCalorieIntake'],
              _assessment['recommendedCalorieIntake'],
              'kcal',
              Colors.orange,
            ),
            
            // Macronutrients
            _buildNutritionBar('Protein', _assessment['proteinIntake'], 150, 'g', Colors.red),
            _buildNutritionBar('Carbs', _assessment['carbIntake'], 300, 'g', Colors.blue),
            _buildNutritionBar('Fats', _assessment['fatIntake'], 70, 'g', Colors.yellow),
            
            // Micronutrients
            _buildNutritionBar('Fiber', _assessment['fiberIntake'], 30, 'g', Colors.brown),
            _buildNutritionBar('Sugar', _assessment['sugarIntake'], 50, 'g', Colors.pink, isWarning: true),
            
            SizedBox(height: 24.h),
            
            // Supplements
            _buildSectionHeader('Supplements', Icons.medication),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Currently Using:', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
                  SizedBox(height: 12.h),
                  ...(_assessment['supplementsUsed'] as List<String>).map((supplement) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 20.sp),
                          SizedBox(width: 12.w),
                          Text(supplement),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            
            SizedBox(height: 24.h),
            
            // Recommendations Card
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primary.withValues(alpha: 0.1), AppTheme.secondary.withValues(alpha: 0.1)],
                ),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.tips_and_updates, color: AppTheme.primary, size: 24.sp),
                      SizedBox(width: 12.w),
                      Text('Nutritionist Recommendations', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  _buildRecommendation('Increase protein intake by 30g/day'),
                  _buildRecommendation('Reduce sugar consumption'),
                  _buildRecommendation('Increase water intake to 4L/day'),
                  _buildRecommendation('Add more fiber-rich foods'),
                ],
              ),
            ),
            
            SizedBox(height: 24.h),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _exportAssessment,
                    icon: const Icon(Icons.download),
                    label: const Text('Export'),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _updateAssessment,
                    icon: const Icon(Icons.edit),
                    label: const Text('Update'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primary, size: 24.sp),
        SizedBox(width: 12.w),
        Text(
          title,
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon, Color color) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24.sp),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 12.sp),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionBar(String label, num current, num target, String unit, Color color, {bool isWarning = false}) {
    final percentage = (current / target * 100).clamp(0, 150).toInt();
    final isOver = current > target;
    
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
              Text(
                '$current / $target $unit',
                style: TextStyle(
                  color: isOver && isWarning ? Colors.red : color,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          LinearProgressIndicator(
            value: (current / target).clamp(0, 1),
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation(isOver && isWarning ? Colors.red : color),
          ),
          SizedBox(height: 4.h),
          Text(
            '$percentage% of target${isOver && isWarning ? ' (Reduce!)' : ''}',
            style: TextStyle(
              color: isOver && isWarning ? Colors.red : Colors.grey.shade600,
              fontSize: 11.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendation(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.arrow_right, color: AppTheme.primary, size: 20.sp),
          SizedBox(width: 8.w),
          Expanded(child: Text(text, style: TextStyle(fontSize: 14.sp))),
        ],
      ),
    );
  }

  void _updateAssessment() {
    Get.snackbar(
      'Coming Soon',
      'Assessment update feature will be available soon',
      backgroundColor: AppTheme.primary.withValues(alpha: 0.2),
    );
  }

  void _exportAssessment() {
    Get.snackbar(
      'Exporting',
      'Your nutritional assessment is being exported...',
      icon: Icon(Icons.download, color: Colors.white),
      backgroundColor: AppTheme.primary,
      colorText: Colors.white,
    );
  }

  void _showHistory() {
    Get.snackbar('History', 'Viewing assessment history...');
  }
}

