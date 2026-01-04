import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
// Removed lucide_icons - using Material Icons instead
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class MyInBodyReportsPage extends StatefulWidget {
  const MyInBodyReportsPage({super.key});

  @override
  State<MyInBodyReportsPage> createState() => _MyInBodyReportsPageState();
}

class _MyInBodyReportsPageState extends State<MyInBodyReportsPage> {
  final RxList<dynamic> _reports = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  Future<void> _fetchReports() async {
    _isLoading.value = true;
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      
      if (memberId == null) {
        Get.snackbar('Error', 'Member ID not found');
        return;
      }

      final response = await api.inBodyApi.getMemberMeasurements(memberId, 50);
      if (response is List) {
        _reports.value = response;
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            _reports.value = data as List;
          }
        } catch (e) {
          _reports.value = [];
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch InBody reports: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'My InBody Reports',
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
            onPressed: _fetchReports,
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
              // Latest Report
              if (_reports.isNotEmpty) ...[
                Text(
                  'Latest Report',
                  style: AppTheme.titleLarge.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 20.sp,
                  ),
                ),
                SizedBox(height: 16.h),
                _buildLatestReportCard(_reports.first),
                SizedBox(height: 20.h),
              ],

              // All Reports
              Text(
                'All Reports',
                style: AppTheme.titleLarge.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 20.sp,
                ),
              ),
              SizedBox(height: 16.h),

              if (_reports.isEmpty)
                GlassCard.strong(
                  padding: EdgeInsets.all(40.w),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.fitness_center_rounded, size: 48.sp, color: AppTheme.mediumGray),
                        SizedBox(height: 16.h),
                        Text(
                          'No InBody reports found',
                          style: AppTheme.bodyLarge.copyWith(color: AppTheme.darkGray),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Complete an InBody scan to see your reports',
                          style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _reports.length,
                  itemBuilder: (context, index) {
                    final report = _reports[index];
                    return _buildReportCard(report);
                  },
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildLatestReportCard(Map<String, dynamic> report) {
    final weight = report['weight'] ?? 'N/A';
    final bodyFat = report['body_fat_percentage'] ?? report['body_fat'] ?? 'N/A';
    final muscleMass = report['muscle_mass'] ?? 'N/A';
    final bmi = report['bmi'] ?? 'N/A';
    final date = report['measurement_date'] ?? report['created_at'];

    return GlassCard.strong(
      padding: EdgeInsets.all(20.w),
      child: Column(
        children: [
          if (date != null)
            Text(
              DateFormat('MMM dd, yyyy').format(DateTime.parse(date.toString())),
              style: AppTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 18.sp,
              ),
            ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetricColumn('Weight', '$weight kg', Icons.scale_rounded, AppTheme.primaryBlue),
              _buildMetricColumn('Body Fat', '$bodyFat%', Icons.percent_rounded, AppTheme.warning),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetricColumn('Muscle', '$muscleMass kg', Icons.trending_up_rounded, AppTheme.success),
              _buildMetricColumn('BMI', '$bmi', Icons.fitness_center_rounded, AppTheme.info),
            ],
          ),
          SizedBox(height: 20.h),
          GlassButton(
            onPressed: () {
              Get.snackbar('Info', 'View detailed report coming soon');
            },
            label: 'View Full Report',
            icon: Icons.description_rounded,
            variant: GlassButtonVariant.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(Map<String, dynamic> report) {
    final weight = report['weight'] ?? 'N/A';
    final bodyFat = report['body_fat_percentage'] ?? report['body_fat'] ?? 'N/A';
    final bmi = report['bmi'] ?? 'N/A';
    final date = report['measurement_date'] ?? report['created_at'];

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

  Widget _buildMetricColumn(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, size: 28.sp, color: color),
        SizedBox(height: 8.h),
        Text(
          value,
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w900,
            fontSize: 20.sp,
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

