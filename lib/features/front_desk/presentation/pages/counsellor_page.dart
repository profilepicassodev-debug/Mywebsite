import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class CounsellorPage extends StatefulWidget {
  const CounsellorPage({super.key});

  @override
  State<CounsellorPage> createState() => _CounsellorPageState();
}

class _CounsellorPageState extends State<CounsellorPage> {
  Map<String, dynamic>? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      print('📡 Fetching counsellor profile...');
      final response = await api.ApiService().get('/front_desk/counsellor_profile');
      final data = api.ApiService().handleResponse(response);
      print('✅ Counsellor profile response: ${data.runtimeType}');
      
      setState(() {
        _profile = data is Map ? data : <String, dynamic>{};
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error loading counsellor profile: $e');
      Get.snackbar('Error', 'Failed to load profile: ${e.toString()}');
      setState(() {
        _profile = <String, dynamic>{};
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
            : RefreshIndicator(
                onRefresh: _loadProfile,
                color: NeonTheme.neonBlue,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Aesthetic Header - Full Width (Member Design System Style)
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonPurple.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.person_outline_rounded,
                                color: NeonTheme.neonPurple,
                                size: 28.sp,
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'COUNSELLOR PROFILE',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'View counsellor stats',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonPurple),
                              onPressed: _loadProfile,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Profile Card
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: PremiumCard(
                          padding: EdgeInsets.all(24.w),
                          borderRadius: 20.0,
                          accentColor: NeonTheme.neonPurple,
                          enableGlow: true,
                          child: Column(
                            children: [
                              Container(
                                width: 100.w,
                                height: 100.w,
                                decoration: BoxDecoration(
                                  color: NeonTheme.neonPurple.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: NeonTheme.neonPurple.withOpacity(0.3), width: 2),
                                ),
                                child: Icon(Icons.person_rounded, size: 50.sp, color: NeonTheme.neonPurple),
                              ),
                              SizedBox(height: 20.h),
                              Text(
                                _profile?['name'] ?? 'N/A',
                                style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                _profile?['email'] ?? 'N/A',
                                style: TextStyle(fontSize: 14.sp, color: NeonTheme.textSecondary),
                              ),
                              SizedBox(height: 32.h),
                              _buildInfoRow('Total Calls', _profile?['total_calls']?.toString() ?? '0', Icons.phone_rounded, NeonTheme.neonBlue),
                              SizedBox(height: 16.h),
                              _buildInfoRow('Conversions', _profile?['conversions']?.toString() ?? '0', Icons.trending_up_rounded, NeonTheme.neonGreen),
                              if (_profile?['conversion_rate'] != null) ...[
                                SizedBox(height: 16.h),
                                _buildInfoRow('Conversion Rate', '${(_profile?['conversion_rate'] ?? 0).toStringAsFixed(1)}%', Icons.percent_rounded, NeonTheme.neonPurple),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCardLight,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(icon, color: color, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Text(
                label,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
