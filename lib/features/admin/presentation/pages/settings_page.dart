import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import 'dart:convert';

class AdminSettingsPage extends StatefulWidget {
  const AdminSettingsPage({super.key});

  @override
  State<AdminSettingsPage> createState() => _AdminSettingsPageState();
}

class _AdminSettingsPageState extends State<AdminSettingsPage> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _settings;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final response = await _apiService.get('/admin/settings');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _settings = data;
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
          'Settings',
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
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                children: [
                  GlassCard.strong(
                    padding: EdgeInsets.all(16.w),
                    margin: EdgeInsets.only(bottom: 12.h),
                    child: ListTile(
                      leading: Container(
                        width: 48.w,
                        height: 48.w,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryBlue.withValues(alpha: 0.3),
                              AppTheme.primaryBlue.withValues(alpha: 0.1),
                            ],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.business, color: AppTheme.primaryBlue, size: 24.sp),
                      ),
                      title: Text(
                        'General Settings',
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 16.sp,
                        ),
                      ),
                      trailing: Icon(Icons.arrow_forward, color: AppTheme.primaryBlue, size: 24.sp),
                      onTap: () {
                        // TODO: Navigate to general settings
                      },
                    ),
                  ),
                  GlassCard.strong(
                    padding: EdgeInsets.all(16.w),
                    margin: EdgeInsets.only(bottom: 12.h),
                    child: ListTile(
                      leading: Container(
                        width: 48.w,
                        height: 48.w,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryBlue.withValues(alpha: 0.3),
                              AppTheme.primaryBlue.withValues(alpha: 0.1),
                            ],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.email, color: AppTheme.primaryBlue, size: 24.sp),
                      ),
                      title: Text(
                        'Email Settings',
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 16.sp,
                        ),
                      ),
                      trailing: Icon(Icons.arrow_forward, color: AppTheme.primaryBlue, size: 24.sp),
                      onTap: () {
                        // TODO: Navigate to email settings
                      },
                    ),
                  ),
                  GlassCard.strong(
                    padding: EdgeInsets.all(16.w),
                    margin: EdgeInsets.only(bottom: 12.h),
                    child: ListTile(
                      leading: Container(
                        width: 48.w,
                        height: 48.w,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryBlue.withValues(alpha: 0.3),
                              AppTheme.primaryBlue.withValues(alpha: 0.1),
                            ],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.integration_instructions, color: AppTheme.primaryBlue, size: 24.sp),
                      ),
                      title: Text(
                        'Integrations',
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 16.sp,
                        ),
                      ),
                      trailing: Icon(Icons.arrow_forward, color: AppTheme.primaryBlue, size: 24.sp),
                      onTap: () {
                        // TODO: Navigate to integrations
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
