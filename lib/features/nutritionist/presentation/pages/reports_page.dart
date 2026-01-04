import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class NutritionistReportsPage extends StatefulWidget {
  const NutritionistReportsPage({super.key});

  @override
  State<NutritionistReportsPage> createState() => _NutritionistReportsPageState();
}

class _NutritionistReportsPageState extends State<NutritionistReportsPage> {
  Map<String, dynamic>? _reports;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    try {
      final apiService = api.ApiService();
      final response = await apiService.get('/nutrition/reports');
      final data = apiService.handleResponse(response);
      setState(() {
        if (data is Map<String, dynamic>) {
          _reports = data['data'] is Map<String, dynamic>
              ? Map<String, dynamic>.from(data['data'])
              : Map<String, dynamic>.from(data);
        } else {
          _reports = {};
        }
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading reports: $e');
      setState(() {
        _isLoading = false;
      });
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
      margin: EdgeInsets.only(bottom: 12.h),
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
          'Reports',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : RefreshIndicator(
              onRefresh: _loadReports,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    _buildStatCard(
                      title: 'Total Appointments',
                      value: '${_reports?['totalAppointments']?.toString() ?? '0'}',
                      icon: Icons.calendar_today_rounded,
                      color: NeonTheme.neonBlue,
                    ),
                    _buildStatCard(
                      title: 'Pending Members',
                      value: '${_reports?['pendingMembers']?.toString() ?? '0'}',
                      icon: Icons.person_rounded,
                      color: NeonTheme.neonYellow,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
