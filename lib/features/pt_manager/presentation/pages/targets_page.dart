import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';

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
      backgroundColor: NeonTheme.bgPrimary,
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
                                    'PT TARGETS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage PT targets and goals',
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
                                      Icon(Icons.track_changes_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No targets found',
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
                                                color: NeonTheme.neonPurple.withOpacity(0.2),
                                                borderRadius: BorderRadius.circular(8.r),
                                                border: Border.all(color: NeonTheme.neonPurple.withOpacity(0.5)),
                                              ),
                                              child: Text(
                                                '${achieved.toInt()}/${targetValue.toInt()}',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16.sp,
                                                  color: NeonTheme.neonPurple,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 16.h),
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
