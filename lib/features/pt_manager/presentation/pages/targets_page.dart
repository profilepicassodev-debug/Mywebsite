import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;

class PTManagerTargetsPage extends StatefulWidget {
  const PTManagerTargetsPage({super.key});

  @override
  State<PTManagerTargetsPage> createState() => _PTManagerTargetsPageState();
}

class _PTManagerTargetsPageState extends State<PTManagerTargetsPage> {
  List<Map<String, dynamic>> _targets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchTargets();
  }

  Future<void> _fetchTargets() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching PT targets...');
      final response = await api.ptManagerApi.getPTTargets();
      print('✅ PT targets response: ${response.runtimeType}');
      
      List<Map<String, dynamic>> targetsList = [];
      if (response is List) {
        targetsList = List<Map<String, dynamic>>.from(response);
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            targetsList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
          }
        } catch (e) {
          targetsList = [];
        }
      }
      
      print('✅ Found ${targetsList.length} targets');
      setState(() {
        _targets = targetsList;
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching targets: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to load targets. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _targets = [];
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('PT Targets', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _fetchTargets,
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple))
          : RefreshIndicator(
              onRefresh: _fetchTargets,
              color: NeonTheme.neonPurple,
              child: _targets.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.track_changes_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                          SizedBox(height: 16.h),
                          Text('No targets found', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(16.w),
                      itemCount: _targets.length,
                      itemBuilder: (context, index) {
                        final target = _targets[index];
                        final achieved = (target['achieved'] ?? 0) as num;
                        final targetValue = (target['target'] ?? target['monthly_target'] ?? 1) as num;
                        final progress = (achieved / targetValue * 100).clamp(0, 100);
                        
                        final trainerName = target['trainer_name'] ?? target['trainer']?['name'] ?? 'Unknown';
                        final period = target['period'] ?? 'Monthly';
                        
                        // Get initials for avatar
                        final initials = trainerName.isNotEmpty
                            ? trainerName.split(' ').map((n) => n.isNotEmpty ? n[0].toUpperCase() : '').take(2).join()
                            : '?';
                        
                        return Container(
                          margin: EdgeInsets.only(bottom: 12.h),
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.bgCard,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(color: NeonTheme.neonPurple.withOpacity(0.2), width: 1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 56.w,
                                    height: 56.w,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [NeonTheme.neonPurple, NeonTheme.neonPurple.withOpacity(0.8)],
                                      ),
                                      borderRadius: BorderRadius.circular(28.r),
                                      border: Border.all(color: NeonTheme.neonPurple.withOpacity(0.3), width: 2),
                                    ),
                                    child: Center(
                                      child: Text(
                                        initials,
                                        style: TextStyle(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 16.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          trainerName,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16.sp,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          'Period: $period',
                                          style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                    decoration: BoxDecoration(
                                      color: NeonTheme.neonPurple.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    child: Text(
                                      '${achieved.toInt()}/${targetValue.toInt()}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18.sp,
                                        color: NeonTheme.neonPurple,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(8.r),
                                          child: LinearProgressIndicator(
                                            value: progress / 100,
                                            backgroundColor: NeonTheme.bgCardLight,
                                            valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonPurple),
                                            minHeight: 8.h,
                                          ),
                                        ),
                                        SizedBox(height: 8.h),
                                        Text(
                                          '${progress.toStringAsFixed(1)}% complete',
                                          style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
