import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class HRMDashboardPage extends StatefulWidget {
  const HRMDashboardPage({super.key});

  @override
  State<HRMDashboardPage> createState() => _HRMDashboardPageState();
}

class _HRMDashboardPageState extends State<HRMDashboardPage> {
  Map<String, dynamic>? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final apiService = api.ApiService();
      final response = await apiService.get('/hrm/dashboard');
      final data = apiService.handleResponse(response);
      setState(() {
        _stats = data is Map<String, dynamic> ? data : {};
        _isLoading = false;
      });
    } catch (e) {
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
      decoration: NeonTheme.statCard(color),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: NeonTheme.iconContainer(color),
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
          'HRM Dashboard',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(color: NeonTheme.neonGreen),
            )
          : RefreshIndicator(
              onRefresh: _loadStats,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    _buildStatCard(
                      title: 'Total Staff',
                      value: '${_stats?['totalStaff']?.toString() ?? '0'}',
                      icon: Icons.people_rounded,
                      color: NeonTheme.neonBlue,
                    ),
                    SizedBox(height: 12.h),
                    _buildStatCard(
                      title: 'Pending Offers',
                      value: '${_stats?['pendingOffers']?.toString() ?? '0'}',
                      icon: Icons.mail_rounded,
                      color: NeonTheme.neonYellow,
                    ),
                    SizedBox(height: 12.h),
                    _buildStatCard(
                      title: 'Appointments',
                      value: '${_stats?['appointments']?.toString() ?? '0'}',
                      icon: Icons.assignment_rounded,
                      color: NeonTheme.neonGreen,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
