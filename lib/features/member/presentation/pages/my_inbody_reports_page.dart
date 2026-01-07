import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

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

      final response = await api.inbodyApi.getAll(
        params: {'member_id': memberId},
      );
      
      List<dynamic> reportsList = [];
      if (response is List) {
        reportsList = (response as List).map((e) => e as Map<String, dynamic>).toList();
      } else if (response is Map) {
        final data = (response as Map<String, dynamic>)['data'];
        if (data != null && data is List) {
          reportsList = (data as List).map((e) => e as Map<String, dynamic>).toList();
        }
      }

      _reports.value = reportsList;
    } catch (e) {
      print('❌ Error fetching InBody reports: $e');
      Get.snackbar('Error', 'Failed to load InBody reports', backgroundColor: NeonTheme.error, colorText: Colors.white);
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: NeonTheme.neonGreen),
          );
        }

        return RefreshIndicator(
          onRefresh: _fetchReports,
          color: NeonTheme.neonGreen,
          backgroundColor: NeonTheme.bgCard,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Aesthetic Header
              SliverToBoxAdapter(
                child: Container(
                  margin: EdgeInsets.all(20.w),
                  padding: EdgeInsets.all(24.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        NeonTheme.neonPurple.withOpacity(0.3),
                        NeonTheme.neonBlue.withOpacity(0.3),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.1),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios_new, color: NeonTheme.textPrimary, size: 20.sp),
                        onPressed: () => Get.back(),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonPurple.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.analytics_rounded,
                          color: NeonTheme.neonPurple,
                          size: 28.sp,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'INBODY REPORTS',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Your body composition analysis',
                              style: NeonTheme.bodySmall.copyWith(
                                fontSize: 12.sp,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _fetchReports,
                        icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Content
              Obx(() {
                if (_reports.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: EdgeInsets.all(24.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.bgCard,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.analytics_outlined, size: 64.sp, color: NeonTheme.textTertiary),
                            ),
                            SizedBox(height: 24.h),
                            Text(
                              'No InBody reports available',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w800,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Your InBody scan reports will appear here',
                              style: NeonTheme.bodyMedium.copyWith(
                                fontSize: 14.sp,
                                color: NeonTheme.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index >= _reports.length) return null;
                      final report = _reports[index];
                      return Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
                        child: _buildReportCard(report, index),
                      );
                    },
                    childCount: _reports.length,
                  ),
                );
              }),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildReportCard(dynamic report, int index) {
    final date = report['measurement_date'] ?? report['date'] ?? report['created_at'];
    final weight = report['weight_kg']?.toStringAsFixed(1) ?? 'N/A';
    final bmi = report['bmi']?.toStringAsFixed(1) ?? 'N/A';
    final bodyFat = report['body_fat_percentage']?.toStringAsFixed(1) ?? 'N/A';
    final muscleMass = report['muscle_mass_kg']?.toStringAsFixed(1) ?? 'N/A';

    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: NeonTheme.neonBlue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(Icons.analytics_rounded, color: NeonTheme.neonBlue, size: 24.sp),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'InBody Report ${index + 1}',
                      style: NeonTheme.titleMedium.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      _formatDate(date?.toString() ?? ''),
                      style: NeonTheme.bodySmall.copyWith(
                        fontSize: 12.sp,
                        color: NeonTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: NeonTheme.textSecondary),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetric('Weight', '$weight kg', NeonTheme.neonBlue, Icons.monitor_weight_rounded),
              _buildMetric('BMI', bmi, NeonTheme.neonGreen, Icons.accessibility_new_rounded),
              _buildMetric('Body Fat', '$bodyFat%', NeonTheme.neonOrange, Icons.fitness_center_rounded),
              if (muscleMass != 'N/A')
                _buildMetric('Muscle', '$muscleMass kg', NeonTheme.neonPink, Icons.trending_up_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(String label, String value, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20.sp),
        SizedBox(height: 8.h),
        Text(
          value,
          style: NeonTheme.titleMedium.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w800,
            color: color,
            height: 1.2,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: NeonTheme.bodySmall.copyWith(
            fontSize: 11.sp,
            color: NeonTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  String _formatDate(String dateString) {
    if (dateString.isEmpty) return 'N/A';
    try {
      return DateFormat('MMM dd, yyyy').format(DateTime.parse(dateString));
    } catch (e) {
      return dateString;
    }
  }
}
