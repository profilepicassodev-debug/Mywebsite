import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import 'dart:convert';

class AccountantReportsPage extends StatefulWidget {
  const AccountantReportsPage({super.key});

  @override
  State<AccountantReportsPage> createState() => _AccountantReportsPageState();
}

class _AccountantReportsPageState extends State<AccountantReportsPage> {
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
      final response = await _apiService.get('/accountant/reports');
      if (response.statusCode == 200) {
        setState(() {
          _reports = json.decode(response.body);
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
                      title: 'Total Revenue',
                      value: '₹${_reports?['totalRevenue']?.toString() ?? '0'}',
                      icon: Icons.currency_rupee,
                      color: AppTheme.success,
                    ),
                    SizedBox(height: 12.h),
                    StatCard(
                      title: 'Total Expenses',
                      value: '₹${_reports?['totalExpenses']?.toString() ?? '0'}',
                      icon: Icons.money_off,
                      color: AppTheme.error,
                    ),
                    SizedBox(height: 12.h),
                    StatCard(
                      title: 'Net Profit',
                      value: '₹${_reports?['netProfit']?.toString() ?? '0'}',
                      icon: Icons.trending_up,
                      color: AppTheme.primaryBlue,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
