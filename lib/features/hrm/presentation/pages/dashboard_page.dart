import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import 'dart:convert';

class HRMDashboardPage extends StatefulWidget {
  const HRMDashboardPage({super.key});

  @override
  State<HRMDashboardPage> createState() => _HRMDashboardPageState();
}

class _HRMDashboardPageState extends State<HRMDashboardPage> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final response = await _apiService.get('/hrm/dashboard');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _stats = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'HRM Dashboard',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.pureBlack),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadStats,
              color: AppTheme.primaryBlue,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    StatCard(
                      title: 'Total Staff',
                      value: '${_stats?['totalStaff']?.toString() ?? '0'}',
                      icon: Icons.people,
                      color: AppTheme.primaryBlue,
                    ),
                    SizedBox(height: 12.h),
                    StatCard(
                      title: 'Pending Offers',
                      value: '${_stats?['pendingOffers']?.toString() ?? '0'}',
                      icon: Icons.mail,
                      color: AppTheme.warning,
                    ),
                    SizedBox(height: 12.h),
                    StatCard(
                      title: 'Appointments',
                      value: '${_stats?['appointments']?.toString() ?? '0'}',
                      icon: Icons.assignment,
                      color: AppTheme.success,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
