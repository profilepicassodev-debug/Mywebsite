import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class BCReportsPage extends StatefulWidget {
  const BCReportsPage({super.key});

  @override
  State<BCReportsPage> createState() => _BCReportsPageState();
}

class _BCReportsPageState extends State<BCReportsPage> {
  final RxList<dynamic> _reports = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final RxString _filter = 'all'.obs;

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  Future<void> _fetchReports() async {
    _isLoading.value = true;
    try {
      final response = await api.nutritionistApi.getBCReports();
      if (response is List) {
        _reports.value = response;
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          _reports.value = data != null && data is List ? data : <dynamic>[];
        } catch (e) {
          _reports.value = <dynamic>[];
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch BC reports: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 28.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            title,
            style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'BC Reports',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: _fetchReports,
            icon: Icon(Icons.refresh_rounded, size: 24.sp, color: NeonTheme.neonGreen),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: NeonTheme.neonGreen),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: 'Total Reports',
                      value: '${_reports.length}',
                      icon: Icons.description_rounded,
                      color: NeonTheme.neonBlue,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _buildStatCard(
                      title: 'This Month',
                      value: '${_reports.where((r) {
                        final date = r['measurement_date'] ?? r['created_at'];
                        if (date == null) return false;
                        try {
                          final reportDate = DateTime.parse(date.toString());
                          final now = DateTime.now();
                          return reportDate.year == now.year && reportDate.month == now.month;
                        } catch (e) {
                          return false;
                        }
                      }).length}',
                      icon: Icons.calendar_today_rounded,
                      color: NeonTheme.neonGreen,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              if (_reports.isEmpty)
                Container(
                  padding: EdgeInsets.all(40.w),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.description_rounded, size: 48.sp, color: NeonTheme.textSecondary),
                        SizedBox(height: 16.h),
                        Text(
                          'No BC reports found',
                          style: TextStyle(fontSize: 16.sp, color: NeonTheme.textSecondary),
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

  Widget _buildReportCard(Map<String, dynamic> report) {
    final memberName = report['member_name'] ?? report['name'] ?? 'Unknown';
    final measurementDate = report['measurement_date'] ?? report['created_at'] ?? '';
    final weight = report['weight'] ?? 'N/A';
    final bodyFat = report['body_fat_percentage'] ?? report['body_fat'] ?? 'N/A';
    final bmi = report['bmi'] ?? 'N/A';

    String formatDate(dynamic date) {
      if (date == null) return 'N/A';
      try {
        return DateFormat('MMM dd, yyyy').format(DateTime.parse(date.toString()));
      } catch (e) {
        return date.toString();
      }
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50.w,
                height: 50.w,
                decoration: BoxDecoration(
                  color: NeonTheme.neonBlue.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(Icons.trending_up_rounded, color: NeonTheme.neonBlue, size: 24.sp),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      memberName,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      formatDate(measurementDate),
                      style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _buildMetricRow('Weight', '$weight kg', Icons.scale_rounded),
              ),
              Expanded(
                child: _buildMetricRow('Body Fat', '$bodyFat%', Icons.percent_rounded),
              ),
              Expanded(
                child: _buildMetricRow('BMI', '$bmi', Icons.trending_up_rounded),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ElevatedButton(
            onPressed: () {
              Get.snackbar('Info', 'View detailed report coming soon');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: NeonTheme.neonBlue,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 12.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.visibility_rounded, size: 18.sp),
                SizedBox(width: 6.w),
                Text('View Report', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20.sp, color: NeonTheme.neonBlue),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14.sp,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary),
        ),
      ],
    );
  }
}
