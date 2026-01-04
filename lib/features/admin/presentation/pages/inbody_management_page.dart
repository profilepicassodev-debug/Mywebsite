import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/routing/app_routes.dart';
import 'package:intl/intl.dart';

class InBodyManagementPage extends StatefulWidget {
  const InBodyManagementPage({super.key});

  @override
  State<InBodyManagementPage> createState() => _InBodyManagementPageState();
}

class _InBodyManagementPageState extends State<InBodyManagementPage> {
  List<Map<String, dynamic>> _measurements = [];
  List<Map<String, dynamic>> _devices = [];
  bool _loading = true;
  String _searchQuery = '';
  Map<String, dynamic> _stats = {
    'today_measurements': 0,
    'total_measurements': 0,
    'total_members_with_measurements': 0,
  };

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final [measurementsRes, devicesRes, statsRes] = await Future.wait([
        api.inBodyApi.getMeasurements().catchError((e) => []),
        api.inBodyApi.getDevices().catchError((e) => []),
        Future.value({}).catchError((e) => {}),
      ]);

      setState(() {
        _measurements = measurementsRes is List ? List<Map<String, dynamic>>.from(measurementsRes) : [];
        _devices = devicesRes is List ? List<Map<String, dynamic>>.from(devicesRes) : [];
        _stats = statsRes is Map ? Map<String, dynamic>.from(statsRes) : _stats;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load InBody data: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredMeasurements {
    if (_searchQuery.isEmpty) return _measurements;
    return _measurements.where((m) {
      final memberName = (m['member_name'] ?? m['member']?['name'] ?? '').toString().toLowerCase();
      final query = _searchQuery.toLowerCase();
      return memberName.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: Text(
          'INBODY MANAGEMENT',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontSize: 18.sp,
            letterSpacing: 2.0,
          ),
        ),
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.settings_rounded, color: NeonTheme.neonGreen, size: 24.sp),
            onPressed: () => Get.toNamed(AppRoutes.adminInBodyUserMapping),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchData,
        color: NeonTheme.neonGreen,
        backgroundColor: NeonTheme.bgCard,
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(20.w),
              color: const Color(0xFF000000),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildStatCard('Today', '${_stats['today_measurements'] ?? 0}', Icons.today_rounded, NeonTheme.neonBlue)),
                      SizedBox(width: 12.w),
                      Expanded(child: _buildStatCard('Total', '${_stats['total_measurements'] ?? _measurements.length}', Icons.analytics_rounded, NeonTheme.neonGreen)),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: TextField(
                      onChanged: (value) => setState(() => _searchQuery = value),
                      style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: 'Search measurements...',
                        hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                        prefixIcon: Icon(Icons.search, color: Colors.black, size: 22.sp),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                        strokeWidth: 3,
                      ),
                    )
                  : _filteredMeasurements.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.monitor_weight_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                              SizedBox(height: 20.h),
                              Text(
                                'No measurements found',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w700,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Pull down to refresh',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: NeonTheme.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.all(20.w),
                          itemCount: _filteredMeasurements.length,
                          itemBuilder: (context, index) {
                            return _buildMeasurementCard(_filteredMeasurements[index]);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 22.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -1.0,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: NeonTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementCard(Map<String, dynamic> measurement) {
    return GestureDetector(
      onTap: () => Get.toNamed('/admin/inbody/${measurement['id']}'),
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(18.w),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: NeonTheme.neonPink.withOpacity(0.2), width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 60.w,
              height: 60.w,
              decoration: BoxDecoration(
                color: NeonTheme.neonPink.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Icon(Icons.monitor_weight_rounded, color: NeonTheme.neonPink, size: 28.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    measurement['member_name'] ?? measurement['member']?['name'] ?? 'Unknown',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  if (measurement['created_at'] != null)
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                        SizedBox(width: 6.w),
                        Text(
                          DateFormat('MMM dd, yyyy HH:mm').format(DateTime.parse(measurement['created_at'])),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: NeonTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: NeonTheme.textTertiary, size: 24.sp),
          ],
        ),
      ),
    );
  }
}

