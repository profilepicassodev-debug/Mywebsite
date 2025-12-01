import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import 'dart:convert';

class ShiftTimingsPage extends StatefulWidget {
  const ShiftTimingsPage({super.key});

  @override
  State<ShiftTimingsPage> createState() => _ShiftTimingsPageState();
}

class _ShiftTimingsPageState extends State<ShiftTimingsPage> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _shiftTimings;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadShiftTimings();
  }

  Future<void> _loadShiftTimings() async {
    try {
      final response = await _apiService.get('/nutritionist/shift_timings');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _shiftTimings = data;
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
          'Shift Timings',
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
              onRefresh: _loadShiftTimings,
              color: AppTheme.primaryBlue,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    if (_shiftTimings != null)
                      GlassCard.strong(
                        padding: EdgeInsets.all(16.w),
                        margin: EdgeInsets.only(bottom: 12.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Shift Start',
                              style: AppTheme.titleMedium.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 16.sp,
                              ),
                            ),
                            Text(
                              _shiftTimings!['start_time'] ?? 'N/A',
                              style: AppTheme.titleMedium.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 16.sp,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_shiftTimings != null)
                      GlassCard.strong(
                        padding: EdgeInsets.all(16.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Shift End',
                              style: AppTheme.titleMedium.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 16.sp,
                              ),
                            ),
                            Text(
                              _shiftTimings!['end_time'] ?? 'N/A',
                              style: AppTheme.titleMedium.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 16.sp,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
