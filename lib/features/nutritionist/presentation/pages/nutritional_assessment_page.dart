import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/neon_theme.dart';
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
                        Icons.assessment_rounded,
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
                            'NUTRITIONAL ASSESSMENT',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'View member assessment',
                            style: NeonTheme.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.history_rounded, color: NeonTheme.neonPurple),
                      onPressed: _showHistory,
                      tooltip: 'View History',
                    ),
                  ],
                ),
              ),
            ),
            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Member Info Card
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30.r,
                    backgroundColor: NeonTheme.neonBlue,
                    child: Text(
                      user?.name.substring(0, 1).toUpperCase() ?? 'M',
                      style: TextStyle(fontSize: 24.sp, color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Member',
                          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'ID: ${user?.id ?? 'N/A'}',
                          style: TextStyle(color: NeonTheme.textSecondary),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Last Assessment: ${DateFormat('MMM d, yyyy').format(_assessment['lastUpdated'])}',
                          style: TextStyle(color: NeonTheme.textSecondary, fontSize: 12.sp),
                        ),
                      ],
                    ),
                  ),
                ],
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
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.all(16.w),
              decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonRed),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning_amber, color: Colors.red, size: 20.sp),
                      SizedBox(width: 8.w),
                      Text('Allergies & Restrictions', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.white)),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (_assessment['allergies'] as List<String>).map((allergy) {
                      return Chip(
                        label: Text(allergy, style: TextStyle(color: NeonTheme.neonRed)),
                        backgroundColor: NeonTheme.neonRed.withOpacity(0.15),
                        deleteIcon: Icon(Icons.close_rounded, size: 16.sp, color: NeonTheme.neonRed),
                        side: BorderSide(color: NeonTheme.neonRed.withOpacity(0.3)),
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
              decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonGreen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Currently Using:', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.white)),
                  SizedBox(height: 12.h),
                  ...(_assessment['supplementsUsed'] as List<String>).map((supplement) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle_rounded, color: NeonTheme.neonGreen, size: 20.sp),
                          SizedBox(width: 12.w),
                          Text(supplement, style: TextStyle(color: Colors.white, fontSize: 14.sp)),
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
              decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonYellow),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.tips_and_updates_rounded, color: NeonTheme.neonYellow, size: 24.sp),
                      SizedBox(width: 12.w),
                      Text('Nutritionist Recommendations', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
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
                    icon: Icon(Icons.download_rounded, color: NeonTheme.neonBlue),
                    label: Text('Export', style: TextStyle(color: NeonTheme.neonBlue)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: NeonTheme.neonBlue),
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _updateAssessment,
                    icon: Icon(Icons.edit_rounded),
                    label: Text(
                      'Update',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NeonTheme.neonGreen,
                      foregroundColor: Colors.black,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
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
        Icon(icon, color: NeonTheme.neonGreen, size: 24.sp),
        SizedBox(width: 12.w),
        Text(
          title,
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon, Color color) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: NeonTheme.modernCard(accentColor: color),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: NeonTheme.iconContainer(color),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: NeonTheme.textSecondary, fontSize: 12.sp),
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
    final warningColor = isOver && isWarning ? NeonTheme.neonRed : color;
    
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: NeonTheme.modernCard(accentColor: warningColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.white)),
              Text(
                '$current / $target $unit',
                style: TextStyle(
                  color: warningColor,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          LinearProgressIndicator(
            value: (current / target).clamp(0, 1),
            backgroundColor: NeonTheme.bgCardLight,
            valueColor: AlwaysStoppedAnimation(warningColor),
            minHeight: 6.h,
          ),
          SizedBox(height: 4.h),
          Text(
            '$percentage% of target${isOver && isWarning ? ' (Reduce!)' : ''}',
            style: TextStyle(
              color: isOver && isWarning ? NeonTheme.neonRed : NeonTheme.textSecondary,
              fontSize: 11.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendation(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.arrow_right_rounded, color: NeonTheme.neonYellow, size: 20.sp),
          SizedBox(width: 8.w),
          Expanded(child: Text(text, style: TextStyle(fontSize: 14.sp, color: Colors.white))),
        ],
      ),
    );
  }

  void _updateAssessment() {
    Get.snackbar(
      'Coming Soon',
      'Assessment update feature will be available soon',
      backgroundColor: NeonTheme.neonYellow.withOpacity(0.2),
      colorText: Colors.white,
    );
  }

  void _exportAssessment() {
    Get.snackbar(
      'Exporting',
      'Your nutritional assessment is being exported...',
      icon: Icon(Icons.download_rounded, color: Colors.white),
      backgroundColor: NeonTheme.neonBlue,
      colorText: Colors.white,
    );
  }

  void _showHistory() {
    Get.snackbar('History', 'Viewing assessment history...', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
  }
}

