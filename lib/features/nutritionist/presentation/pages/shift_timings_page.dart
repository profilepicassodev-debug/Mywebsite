import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Shift Timings',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
          : RefreshIndicator(
              onRefresh: _loadShiftTimings,
              color: NeonTheme.neonGreen,
              backgroundColor: NeonTheme.bgCard,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    if (_shiftTimings != null)
                      Container(
                        padding: EdgeInsets.all(16.w),
                        margin: EdgeInsets.only(bottom: 12.h),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.2), width: 1),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Shift Start',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16.sp,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              _shiftTimings!['start_time'] ?? 'N/A',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16.sp,
                                color: NeonTheme.neonBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_shiftTimings != null)
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.2), width: 1),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Shift End',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16.sp,
                                color: Colors.white,
                              ),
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
                ),
              ),
            ),
    );
  }
}
