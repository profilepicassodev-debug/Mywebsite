import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import 'dart:convert';

class PTManagerReportsPage extends StatefulWidget {
  const PTManagerReportsPage({super.key});

  @override
  State<PTManagerReportsPage> createState() => _PTManagerReportsPageState();
}

class _PTManagerReportsPageState extends State<PTManagerReportsPage> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _reports;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    try {
      final response = await _apiService.get('/pt_manager/reports');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _reports = data;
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
          'Reports',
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
              onRefresh: _loadReports,
              color: AppTheme.primaryBlue,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    StatCard(
                      title: 'Active Sessions',
                      value: '${_reports?['activeSessions']?.toString() ?? '0'}',
                      icon: Icons.fitness_center,
                      color: AppTheme.primaryBlue,
                    ),
                    SizedBox(height: 12.h),
                    StatCard(
                      title: 'Total Revenue',
                      value: '₹${_reports?['totalRevenue']?.toString() ?? '0'}',
                      icon: Icons.currency_rupee,
                      color: AppTheme.success,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

                child: Column(
                  children: [
                    StatCard(
                      title: 'Active Sessions',
                      value: '${_reports?['activeSessions']?.toString() ?? '0'}',
                      icon: Icons.fitness_center,
                      color: AppTheme.primaryBlue,
                    ),
                    SizedBox(height: 12.h),
                    StatCard(
                      title: 'Total Revenue',
                      value: '₹${_reports?['totalRevenue']?.toString() ?? '0'}',
                      icon: Icons.currency_rupee,
                      color: AppTheme.success,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
