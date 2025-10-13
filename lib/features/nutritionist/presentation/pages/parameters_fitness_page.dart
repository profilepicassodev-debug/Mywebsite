import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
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
      appBar: AppBar(
        title: const Text('Fitness Parameters'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: _showHistory,
            tooltip: 'View History',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Member Info Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.w),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppTheme.primary,
                      child: Text(
                        user?.name.substring(0, 1).toUpperCase() ?? 'M',
                        style: const TextStyle(fontSize: 24.sp, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'Member',
                            style: const TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4.h),
                          Text(
                            'ID: ${user?.id ?? 'N/A'}',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 4.h),
                          Text(
                            'Last Updated: ${DateFormat('MMM d, yyyy').format(_currentParameters['lastUpdated'])}',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12.sp),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24.h),
            
            // Body Composition Section
            _buildSectionHeader('Body Composition', Icons.monitor_weight),
            const SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildParameterCard('Weight', '${_currentParameters['weight']} kg', Icons.monitor_weight, Colors.blue)),
                const SizedBox(width: 12.w),
                Expanded(child: _buildParameterCard('Height', '${_currentParameters['height']} cm', Icons.height, Colors.green)),
              ],
            ),
            const SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildParameterCard('BMI', '${_currentParameters['bmi']}', Icons.calculate, Colors.orange, subtitle: _getBMICategory())),
                const SizedBox(width: 12.w),
                Expanded(child: _buildParameterCard('Body Fat', '${_currentParameters['bodyFat']}%', Icons.opacity, Colors.red)),
              ],
            ),
            const SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildParameterCard('Muscle Mass', '${_currentParameters['muscleMass']} kg', Icons.fitness_center, Colors.purple)),
                const SizedBox(width: 12.w),
                Expanded(child: _buildParameterCard('Body Water', '${_currentParameters['bodyWater']}%', Icons.water_drop, Colors.cyan)),
              ],
            ),
            const SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildParameterCard('Bone Mass', '${_currentParameters['boneMass']} kg', Icons.accessibility, Colors.brown)),
                const SizedBox(width: 12.w),
                Expanded(child: _buildParameterCard('Visceral Fat', '${_currentParameters['visceralFat']}', Icons.circle, Colors.amber)),
              ],
            ),
            
            const SizedBox(height: 24.h),
            
            // Metabolic Health Section
            _buildSectionHeader('Metabolic Health', Icons.local_fire_department),
            const SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildParameterCard('BMR', '${_currentParameters['bmr']} kcal', Icons.local_fire_department, Colors.deepOrange)),
                const SizedBox(width: 12.w),
                Expanded(child: _buildParameterCard('Metabolic Age', '${_currentParameters['metabolicAge']} yrs', Icons.cake, Colors.pink)),
              ],
            ),
            
            const SizedBox(height: 24.h),
            
            // Cardiovascular Section
            _buildSectionHeader('Cardiovascular', Icons.favorite),
            const SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildParameterCard('Resting HR', '${_currentParameters['restingHeartRate']} bpm', Icons.favorite, Colors.red)),
                const SizedBox(width: 12.w),
                Expanded(child: _buildParameterCard('VO2 Max', '${_currentParameters['vo2Max']} ml/kg/min', Icons.air, Colors.lightBlue)),
              ],
            ),
            const SizedBox(height: 12.h),
            _buildParameterCard(
              'Blood Pressure',
              '${_currentParameters['bloodPressureSystolic']}/${_currentParameters['bloodPressureDiastolic']} mmHg',
              Icons.monitor_heart,
              Colors.teal,
            ),
            
            const SizedBox(height: 24.h),
            
            // Fitness Scores Section
            _buildSectionHeader('Fitness Scores', Icons.star),
            const SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildScoreCard('Flexibility', _currentParameters['flexibilityScore'], 10, Colors.indigo)),
                const SizedBox(width: 12.w),
                Expanded(child: _buildScoreCard('Strength', _currentParameters['strengthScore'], 10, Colors.deepPurple)),
              ],
            ),
            const SizedBox(height: 12.h),
            _buildScoreCard('Endurance', _currentParameters['enduranceScore'], 10, Colors.blueGrey),
            
            const SizedBox(height: 24.h),
            
            // Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _updateParameters,
                icon: const Icon(Icons.edit),
                label: const Text('Update Parameters'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16.w),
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
        Icon(icon, color: AppTheme.primary, size: 24.sp),
        const SizedBox(width: 12.w),
        Text(
          title,
          style: const TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildParameterCard(String label, String value, IconData icon, Color color, {String? subtitle}) {
    return Container(
      padding: const EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24.sp),
          const SizedBox(height: 12.h),
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 12.sp),
          ),
          const SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4.h),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11.sp, color: Colors.black87),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScoreCard(String label, double score, double maxScore, Color color) {
    final percentage = (score / maxScore * 100).round();
    
    return Container(
      padding: const EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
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
          const SizedBox(height: 8.h),
          LinearProgressIndicator(
            value: score / maxScore,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation(color),
          ),
          const SizedBox(height: 4.h),
          Text(
            '$percentage% of maximum',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 11.sp),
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
        title: const Text('Update Parameters'),
        content: const Text('This feature allows you to update your fitness parameters. Your nutritionist will review and validate the changes.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                'Coming Soon',
                'Parameter update feature will be available soon',
                backgroundColor: AppTheme.primary.withValues(alpha: 0.2),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showHistory() {
    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Parameter History',
                    style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16.w),
                itemCount: 5,
                itemBuilder: (context, index) {
                  final date = DateTime.now().subtract(Duration(days: (index + 1) * 30));
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                        child: Text('${index + 1}', style: const TextStyle(color: AppTheme.primary)),
                      ),
                      title: Text(DateFormat('MMMM d, yyyy').format(date)),
                      subtitle: const Text('Tap to view details'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16.sp),
                      onTap: () {
                        Get.snackbar('History', 'Showing parameters from ${DateFormat('MMMM d, yyyy').format(date)}');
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

