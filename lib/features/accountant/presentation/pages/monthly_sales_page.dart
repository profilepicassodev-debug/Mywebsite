import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import 'dart:convert';

class MonthlySalesPage extends StatefulWidget {
  const MonthlySalesPage({super.key});

  @override
  State<MonthlySalesPage> createState() => _MonthlySalesPageState();
}

class _MonthlySalesPageState extends State<MonthlySalesPage> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _sales;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSales();
  }

  Future<void> _loadSales() async {
    try {
      final response = await _apiService.get('/accountant/monthly_sales');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _sales = data;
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
          'Monthly Sales',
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
              onRefresh: _loadSales,
              color: AppTheme.primaryBlue,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    StatCard(
                      title: 'Total Sales',
                      value: '₹${_sales?['totalSales']?.toString() ?? '0'}',
                      icon: Icons.currency_rupee,
                      color: AppTheme.success,
                    ),
                    SizedBox(height: 12.h),
                    StatCard(
                      title: 'New Members',
                      value: '${_sales?['newMembers']?.toString() ?? '0'}',
                      icon: Icons.person_add,
                      color: AppTheme.primaryBlue,
                    ),
                    SizedBox(height: 12.h),
                    StatCard(
                      title: 'Renewals',
                      value: '${_sales?['renewals']?.toString() ?? '0'}',
                      icon: Icons.refresh,
                      color: AppTheme.warning,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
