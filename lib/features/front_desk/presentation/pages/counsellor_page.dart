import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';

class CounsellorPage extends StatefulWidget {
  const CounsellorPage({super.key});

  @override
  State<CounsellorPage> createState() => _CounsellorPageState();
}

class _CounsellorPageState extends State<CounsellorPage> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final response = await _apiService.get('/front_desk/counsellor_profile');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _profile = data;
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
          'Counsellor Profile',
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
              onRefresh: _loadProfile,
              color: AppTheme.primaryBlue,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: GlassCard.strong(
                  padding: EdgeInsets.all(24.w),
                  child: Column(
                    children: [
                      Container(
                        width: 80.w,
                        height: 80.w,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryBlue.withValues(alpha: 0.3),
                              AppTheme.primaryBlue.withValues(alpha: 0.1),
                            ],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.person, size: 40.sp, color: AppTheme.primaryBlue),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        _profile?['name'] ?? 'N/A',
                        style: AppTheme.titleLarge.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 24.sp,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        _profile?['email'] ?? 'N/A',
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.darkGray,
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 24.h),
                      _buildInfoRow('Total Calls', _profile?['total_calls']?.toString() ?? '0'),
                      SizedBox(height: 12.h),
                      _buildInfoRow('Conversions', _profile?['conversions']?.toString() ?? '0'),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return GlassCard(
      padding: EdgeInsets.all(16.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.bodyMedium.copyWith(
              fontSize: 14.sp,
            ),
          ),
          Text(
            value,
            style: AppTheme.titleMedium.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 16.sp,
            ),
          ),
        ],
      ),
    );
  }
}
