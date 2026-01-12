import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';

class FloorSupervisorTargetsPage extends StatefulWidget {
  const FloorSupervisorTargetsPage({super.key});

  @override
  State<FloorSupervisorTargetsPage> createState() => _FloorSupervisorTargetsPageState();
}

class _FloorSupervisorTargetsPageState extends State<FloorSupervisorTargetsPage> {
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
      final response = await api.floorSupervisorApi.getPTTargets();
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
      backgroundColor: NeonTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: NeonTheme.bgPrimary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24.sp),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Trainer Targets',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple))
            : RefreshIndicator(
                onRefresh: _fetchTargets,
                color: NeonTheme.neonPurple,
                backgroundColor: NeonTheme.bgCard,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Header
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
                                Icons.track_changes_rounded,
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
                                    'TRAINER TARGETS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'View PT targets and goals',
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
                              onPressed: _fetchTargets,
                              tooltip: 'Refresh',
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Targets List
                    _targets.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonPurple,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.track_changes_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No targets found',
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
                                ),
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final target = _targets[index];
                                final achieved = (target['achieved'] ?? 0) as num;
                                final targetValue = (target['target'] ?? target['monthly_target'] ?? 1) as num;
                                final progress = (achieved / targetValue * 100).clamp(0, 100);
                                
                                final trainerName = target['trainer_name'] ?? target['trainer']?['name'] ?? 'Unknown';
                                final period = target['period'] ?? 'Monthly';
                                
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: PremiumCard(
                                    padding: EdgeInsets.all(20.w),
                                    borderRadius: 20.0,
                                    accentColor: NeonTheme.neonPurple,
                                    enableGlow: true,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    trainerName,
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 18.sp,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  SizedBox(height: 8.h),
                                                  Container(
                                                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                                    decoration: BoxDecoration(
                                                      color: NeonTheme.neonPurple.withOpacity(0.2),
                                                      borderRadius: BorderRadius.circular(6.r),
                                                      border: Border.all(color: NeonTheme.neonPurple.withOpacity(0.5)),
                                                    ),
                                                    child: Text(
                                                      period,
                                                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: NeonTheme.neonPurple),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 16.h),
                                        Divider(color: NeonTheme.bgCardLight),
                                        SizedBox(height: 12.h),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Achieved:',
                                              style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                                            ),
                                            Text(
                                              '${achieved.toStringAsFixed(0)} / ${targetValue.toStringAsFixed(0)}',
                                              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.white),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 12.h),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(8.r),
                                          child: LinearProgressIndicator(
                                            value: progress / 100,
                                            minHeight: 8.h,
                                            backgroundColor: NeonTheme.bgCardLight,
                                            valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonPurple),
                                          ),
                                        ),
                                        SizedBox(height: 8.h),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: Text(
                                            '${progress.toStringAsFixed(1)}%',
                                            style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                              childCount: _targets.length,
                            ),
                          ),
                  ],
                ),
              ),
      ),
    );
  }
}
