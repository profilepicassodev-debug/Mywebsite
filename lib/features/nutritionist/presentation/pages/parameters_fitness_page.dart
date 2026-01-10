import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/providers/auth_controller.dart';

class ParametersFitnessPage extends StatefulWidget {
  const ParametersFitnessPage({super.key});

  @override
  State<ParametersFitnessPage> createState() => _ParametersFitnessPageState();
}

class _ParametersFitnessPageState extends State<ParametersFitnessPage> {
  final _authController = Get.find<AuthController>();
  
  final Map<String, dynamic> _currentParameters = {
    'lastUpdated': DateTime.now().subtract(const Duration(days: 7)),
    'weight': 75.5,
    'height': 175,
    'bmi': 24.7,
    'bodyFat': 18.5,
    'muscleMass': 58.2,
    'bodyWater': 55.3,
    'boneMass': 3.2,
    'visceralFat': 8,
    'metabolicAge': 32,
    'bmr': 1650,
    'restingHeartRate': 68,
    'bloodPressureSystolic': 120,
    'bloodPressureDiastolic': 80,
    'vo2Max': 45,
    'flexibilityScore': 7.5,
    'strengthScore': 8.2,
    'enduranceScore': 7.8,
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
                        color: NeonTheme.neonYellow.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.fitness_center_rounded,
                        color: NeonTheme.neonYellow,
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
                            'FITNESS PARAMETERS',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'View fitness metrics',
                            style: NeonTheme.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.history_rounded, color: NeonTheme.neonYellow),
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
                    radius: 30,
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
                          'Last Updated: ${DateFormat('MMM d, yyyy').format(_currentParameters['lastUpdated'])}',
                          style: TextStyle(color: NeonTheme.textSecondary, fontSize: 12.sp),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 24.h),
            
            // Body Composition Section
            _buildSectionHeader('Body Composition', Icons.monitor_weight),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildParameterCard('Weight', '${_currentParameters['weight']} kg', Icons.monitor_weight, Colors.blue)),
                SizedBox(width: 12.w),
                Expanded(child: _buildParameterCard('Height', '${_currentParameters['height']} cm', Icons.height, Colors.green)),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildParameterCard('BMI', '${_currentParameters['bmi']}', Icons.calculate, Colors.orange, subtitle: _getBMICategory())),
                SizedBox(width: 12.w),
                Expanded(child: _buildParameterCard('Body Fat', '${_currentParameters['bodyFat']}%', Icons.opacity, Colors.red)),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildParameterCard('Muscle Mass', '${_currentParameters['muscleMass']} kg', Icons.fitness_center, Colors.purple)),
                SizedBox(width: 12.w),
                Expanded(child: _buildParameterCard('Body Water', '${_currentParameters['bodyWater']}%', Icons.water_drop, Colors.cyan)),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildParameterCard('Bone Mass', '${_currentParameters['boneMass']} kg', Icons.accessibility, Colors.brown)),
                SizedBox(width: 12.w),
                Expanded(child: _buildParameterCard('Visceral Fat', '${_currentParameters['visceralFat']}', Icons.circle, Colors.amber)),
              ],
            ),
            
            SizedBox(height: 24.h),
            
            // Metabolic Health Section
            _buildSectionHeader('Metabolic Health', Icons.local_fire_department),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildParameterCard('BMR', '${_currentParameters['bmr']} kcal', Icons.local_fire_department, Colors.deepOrange)),
                SizedBox(width: 12.w),
                Expanded(child: _buildParameterCard('Metabolic Age', '${_currentParameters['metabolicAge']} yrs', Icons.cake, Colors.pink)),
              ],
            ),
            
            SizedBox(height: 24.h),
            
            // Cardiovascular Section
            _buildSectionHeader('Cardiovascular', Icons.favorite),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildParameterCard('Resting HR', '${_currentParameters['restingHeartRate']} bpm', Icons.favorite, Colors.red)),
                SizedBox(width: 12.w),
                Expanded(child: _buildParameterCard('VO2 Max', '${_currentParameters['vo2Max']} ml/kg/min', Icons.air, Colors.lightBlue)),
              ],
            ),
            SizedBox(height: 12.h),
            _buildParameterCard(
              'Blood Pressure',
              '${_currentParameters['bloodPressureSystolic']}/${_currentParameters['bloodPressureDiastolic']} mmHg',
              Icons.monitor_heart,
              Colors.teal,
            ),
            
            SizedBox(height: 24.h),
            
            // Fitness Scores Section
            _buildSectionHeader('Fitness Scores', Icons.star),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildScoreCard('Flexibility', _currentParameters['flexibilityScore'], 10, Colors.indigo)),
                SizedBox(width: 12.w),
                Expanded(child: _buildScoreCard('Strength', _currentParameters['strengthScore'], 10, Colors.deepPurple)),
              ],
            ),
            SizedBox(height: 12.h),
            _buildScoreCard('Endurance', _currentParameters['enduranceScore'], 10, Colors.blueGrey),
            
            SizedBox(height: 24.h),
            
            // Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _updateParameters,
                icon: Icon(Icons.edit_rounded),
                label: Text('Update Parameters'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: NeonTheme.neonGreen,
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.all(16.w),
                ),
              ),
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

  Widget _buildParameterCard(String label, String value, IconData icon, Color color, {String? subtitle}) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: NeonTheme.modernCard(accentColor: color),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: NeonTheme.iconContainer(color),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            label,
            style: TextStyle(color: NeonTheme.textSecondary, fontSize: 12.sp),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitle != null) ...[
            SizedBox(height: 4.h),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScoreCard(String label, double score, double maxScore, Color color) {
    final percentage = (score / maxScore * 100).round();
    
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: NeonTheme.modernCard(accentColor: color),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.white),
              ),
              Text(
                '$score / $maxScore',
                style: TextStyle(
                  color: color,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          LinearProgressIndicator(
            value: score / maxScore,
            backgroundColor: NeonTheme.bgCardLight,
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 6.h,
          ),
          SizedBox(height: 4.h),
          Text(
            '$percentage% of maximum',
            style: TextStyle(color: NeonTheme.textSecondary, fontSize: 11.sp),
          ),
        ],
      ),
    );
  }

  String _getBMICategory() {
    final bmi = _currentParameters['bmi'];
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  void _updateParameters() {
    Get.dialog(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text('Update Parameters', style: TextStyle(color: Colors.white)),
        content: Text('This feature allows you to update your fitness parameters. Your nutritionist will review and validate the changes.', style: TextStyle(color: NeonTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel', style: TextStyle(color: NeonTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                'Coming Soon',
                'Parameter update feature will be available soon',
                backgroundColor: NeonTheme.neonYellow.withOpacity(0.2),
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: NeonTheme.neonGreen,
              foregroundColor: Colors.black,
            ),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showHistory() {
    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: NeonTheme.bgCardLight,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Parameter History', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(16.w),
                itemCount: 5,
                itemBuilder: (context, index) {
                  final date = DateTime.now().subtract(Duration(days: (index + 1) * 30));
                  return Container(
                    margin: EdgeInsets.only(bottom: 12.h),
                    decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonBlue),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: NeonTheme.neonBlue.withOpacity(0.2),
                        child: Text('${index + 1}', style: TextStyle(color: NeonTheme.neonBlue, fontWeight: FontWeight.bold)),
                      ),
                      title: Text(DateFormat('MMMM d, yyyy').format(date), style: TextStyle(color: Colors.white)),
                      subtitle: Text('Tap to view details', style: TextStyle(color: NeonTheme.textSecondary)),
                      trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16.sp, color: NeonTheme.neonBlue),
                      onTap: () {
                        Get.snackbar('History', 'Showing parameters from ${DateFormat('MMMM d, yyyy').format(date)}', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}

