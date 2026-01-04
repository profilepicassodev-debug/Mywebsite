import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class PTManagerReportsPage extends StatefulWidget {
  const PTManagerReportsPage({super.key});

  @override
  State<PTManagerReportsPage> createState() => _PTManagerReportsPageState();
}

class _PTManagerReportsPageState extends State<PTManagerReportsPage> {
  Map<String, dynamic>? _reports;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _isLoading = true);
    try {
      print('📡 Fetching PT Manager reports...');
      final response = await api.ApiService().get('/pt_manager/reports');
      final data = api.ApiService().handleResponse(response);
      print('✅ Reports response: ${data.runtimeType}');
      
      setState(() {
        _reports = data is Map ? Map<String, dynamic>.from(data) : {};
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error fetching reports: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to load reports. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _reports = {};
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(20.w),
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Icon(icon, color: color, size: 32.sp),
          ),
          SizedBox(width: 20.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: NeonTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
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
        title: Text('Reports', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _loadReports,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple))
          : RefreshIndicator(
              onRefresh: _loadReports,
              color: NeonTheme.neonPurple,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    _buildStatCard(
                      title: 'Active Sessions',
                      value: '${_reports?['activeSessions']?.toString() ?? _reports?['active_sessions']?.toString() ?? '0'}',
                      icon: Icons.fitness_center_rounded,
                      color: NeonTheme.neonPurple,
                    ),
                    _buildStatCard(
                      title: 'Total Revenue',
                      value: '₹${_reports?['totalRevenue']?.toString() ?? _reports?['total_revenue']?.toString() ?? '0'}',
                      icon: Icons.currency_rupee_rounded,
                      color: NeonTheme.neonGreen,
                    ),
                    _buildStatCard(
                      title: 'Completed Sessions',
                      value: '${_reports?['completedSessions']?.toString() ?? _reports?['completed_sessions']?.toString() ?? '0'}',
                      icon: Icons.check_circle_rounded,
                      color: NeonTheme.neonGreen,
                    ),
                    _buildStatCard(
                      title: 'Pending Sessions',
                      value: '${_reports?['pendingSessions']?.toString() ?? _reports?['pending_sessions']?.toString() ?? '0'}',
                      icon: Icons.pending_rounded,
                      color: NeonTheme.neonYellow,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
