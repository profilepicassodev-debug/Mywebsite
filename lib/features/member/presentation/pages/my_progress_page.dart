import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
// Removed lucide_icons - using Material Icons instead
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class MyProgressPage extends StatefulWidget {
  const MyProgressPage({super.key});

  @override
  State<MyProgressPage> createState() => _MyProgressPageState();
}

class _MyProgressPageState extends State<MyProgressPage> {
  final RxList<dynamic> _inbodyMeasurements = <dynamic>[].obs;
  final RxList<dynamic> _bodyMeasurements = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;

  @override
  void initState() {
    super.initState();
    _fetchProgress();
  }

  Future<void> _fetchProgress() async {
    _isLoading.value = true;
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      
      if (memberId == null) {
        Get.snackbar('Error', 'Member ID not found');
        return;
      }

      // Fetch InBody measurements
      try {
        final inbodyResponse = await api.inBodyApi.getMemberMeasurements(memberId, 10);
        _inbodyMeasurements.value = inbodyResponse is List ? inbodyResponse : [];
      } catch (e) {
        print('Error fetching InBody: $e');
        _inbodyMeasurements.value = [];
      }

      // Fetch body measurements (manual measurements)
      try {
        // This endpoint may need to be created
        _bodyMeasurements.value = [];
      } catch (e) {
        _bodyMeasurements.value = [];
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch progress: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'My Progress',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: [
          IconButton(
            onPressed: _fetchProgress,
            icon: Icon(Icons.refresh_rounded, size: 24.sp),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Latest InBody Stats
              if (_inbodyMeasurements.isNotEmpty) ...[
                Text(
                  'Latest InBody Measurement',
                  style: AppTheme.titleLarge.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 20.sp,
                  ),
                ),
                SizedBox(height: 16.h),
                _buildLatestMeasurementCard(_inbodyMeasurements.first),
                SizedBox(height: 20.h),
              ],

              // InBody History
              if (_inbodyMeasurements.isNotEmpty) ...[
                Text(
                  'InBody History',
                  style: AppTheme.titleLarge.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 20.sp,
                  ),
                ),
                SizedBox(height: 16.h),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _inbodyMeasurements.length,
                  itemBuilder: (context, index) {
                    final measurement = _inbodyMeasurements[index];
                    return _buildMeasurementCard(measurement);
                  },
                ),
              ],

              if (_inbodyMeasurements.isEmpty && _bodyMeasurements.isEmpty)
                GlassCard.strong(
                  padding: EdgeInsets.all(40.w),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.trending_up_rounded, size: 48.sp, color: AppTheme.mediumGray),
                        SizedBox(height: 16.h),
                        Text(
                          'No progress data available',
                          style: AppTheme.bodyLarge.copyWith(color: AppTheme.darkGray),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Complete an InBody scan to track your progress',
                          style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildLatestMeasurementCard(Map<String, dynamic> measurement) {
    final weight = measurement['weight'] ?? 'N/A';
    final bodyFat = measurement['body_fat_percentage'] ?? measurement['body_fat'] ?? 'N/A';
    final muscleMass = measurement['muscle_mass'] ?? 'N/A';
    final bmi = measurement['bmi'] ?? 'N/A';
    final date = measurement['measurement_date'] ?? measurement['created_at'];

    return GlassCard.strong(
      padding: EdgeInsets.all(20.w),
      child: Column(
        children: [
          if (date != null)
            Text(
              DateFormat('MMM dd, yyyy').format(DateTime.parse(date.toString())),
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.darkGray),
            ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetricColumn('Weight', '$weight kg', Icons.scale_rounded),
              _buildMetricColumn('Body Fat', '$bodyFat%', Icons.percent_rounded),
              _buildMetricColumn('Muscle', '$muscleMass kg', Icons.trending_up_rounded),
              _buildMetricColumn('BMI', '$bmi', Icons.fitness_center_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementCard(Map<String, dynamic> measurement) {
    final weight = measurement['weight'] ?? 'N/A';
    final bodyFat = measurement['body_fat_percentage'] ?? measurement['body_fat'] ?? 'N/A';
    final bmi = measurement['bmi'] ?? 'N/A';
    final date = measurement['measurement_date'] ?? measurement['created_at'];

    return GlassCard.strong(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: AppTheme.info.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Icon(Icons.fitness_center_rounded, color: AppTheme.info, size: 24.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date != null
                      ? DateFormat('MMM dd, yyyy').format(DateTime.parse(date.toString()))
                      : 'N/A',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Weight: $weight kg • Body Fat: $bodyFat% • BMI: $bmi',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray),
                ),
              ],
            ),
          ),
          GlassButton(
            onPressed: () {
              Get.snackbar('Info', 'View detailed report coming soon');
            },
            label: 'View',
            icon: Icons.visibility_rounded,
            variant: GlassButtonVariant.secondary,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricColumn(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 24.sp, color: AppTheme.primaryBlue),
        SizedBox(height: 8.h),
        Text(
          value,
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w900,
            fontSize: 18.sp,
          ),
        ),
        Text(
          label,
          style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
        ),
      ],
    );
  }
}

