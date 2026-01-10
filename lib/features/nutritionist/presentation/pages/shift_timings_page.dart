import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class ShiftTimingsPage extends StatefulWidget {
  const ShiftTimingsPage({super.key});

  @override
  State<ShiftTimingsPage> createState() => _ShiftTimingsPageState();
}

class _ShiftTimingsPageState extends State<ShiftTimingsPage> {
  Map<String, dynamic>? _shiftTimings;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadShiftTimings();
  }

  Future<void> _loadShiftTimings() async {
    try {
      final apiService = api.ApiService();
      final response = await apiService.get('/nutrition/shift-timings');
      final data = apiService.handleResponse(response);
      setState(() {
        if (data is Map<String, dynamic>) {
          _shiftTimings = data['data'] is Map<String, dynamic> 
              ? Map<String, dynamic>.from(data['data'])
              : Map<String, dynamic>.from(data);
        } else {
          _shiftTimings = {};
        }
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading shift timings: $e');
      setState(() {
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
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _loadShiftTimings,
                color: NeonTheme.neonGreen,
                backgroundColor: NeonTheme.bgCard,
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
                                color: NeonTheme.neonYellow.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.access_time_rounded,
                                color: NeonTheme.neonYellow,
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
                                    'SHIFT TIMINGS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'View shift schedules',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Content
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: _shiftTimings != null
                            ? Column(
                                children: [
                                  PremiumCard(
                                    padding: EdgeInsets.all(20.w),
                                    borderRadius: 20.0,
                                    accentColor: NeonTheme.neonYellow,
                                    enableGlow: true,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(Icons.access_time_rounded, color: NeonTheme.neonYellow, size: 24.sp),
                                            SizedBox(width: 12.w),
                                            Text(
                                              'Shift Start',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 16.sp,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          _shiftTimings!['start_time'] ?? 'N/A',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16.sp,
                                            color: NeonTheme.neonYellow,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  PremiumCard(
                                    padding: EdgeInsets.all(20.w),
                                    borderRadius: 20.0,
                                    accentColor: NeonTheme.neonBlue,
                                    enableGlow: true,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(Icons.access_time_rounded, color: NeonTheme.neonBlue, size: 24.sp),
                                            SizedBox(width: 12.w),
                                            Text(
                                              'Shift End',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 16.sp,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          _shiftTimings!['end_time'] ?? 'N/A',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16.sp,
                                            color: NeonTheme.neonBlue,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : PremiumCard(
                                padding: EdgeInsets.all(40.w),
                                borderRadius: 20.0,
                                accentColor: NeonTheme.neonYellow,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.access_time_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                    SizedBox(height: 20.h),
                                    Text(
                                      'No shift timings set',
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w700,
                                        color: NeonTheme.textSecondary,
                                      ),
                                    ),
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
}
