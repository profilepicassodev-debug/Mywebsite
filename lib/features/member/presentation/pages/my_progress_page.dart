import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/widgets/premium_card.dart';

class MyProgressPage extends StatefulWidget {
  const MyProgressPage({super.key});

  @override
  State<MyProgressPage> createState() => _MyProgressPageState();
}

class _MyProgressPageState extends State<MyProgressPage> {
  final RxList<dynamic> _inbodyMeasurements = <dynamic>[].obs;
  final RxList<dynamic> _bodyMeasurements = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final RxMap<String, dynamic> _summary = <String, dynamic>{}.obs;

  @override
  void initState() {
    super.initState();
    _fetchProgress();
  }

  Future<void> _fetchProgress() async {
    _isLoading.value = true;
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      
      if (memberId == null) {
        Get.snackbar('Error', 'Member ID not found');
        return;
      }

      // Fetch InBody measurements
      try {
        final inbodyResponse = await api.inbodyApi.getAll(
          params: {'member_id': memberId},
        );
        List<dynamic> inbodyList = [];
        if (inbodyResponse is List) {
          inbodyList = (inbodyResponse as List).map((e) => e as Map<String, dynamic>).toList();
        } else if (inbodyResponse is Map) {
          final data = (inbodyResponse as Map<String, dynamic>)['data'];
          if (data != null && data is List) {
            inbodyList = (data as List).map((e) => e as Map<String, dynamic>).toList();
          }
        }
        
        // Sort by date (newest first)
        inbodyList.sort((a, b) {
          final dateA = a['measurement_date'] ?? a['created_at'];
          final dateB = b['measurement_date'] ?? b['created_at'];
          if (dateA == null || dateB == null) return 0;
          try {
            return DateTime.parse(dateB.toString()).compareTo(DateTime.parse(dateA.toString()));
          } catch (e) {
            return 0;
          }
        });
        
        _inbodyMeasurements.value = inbodyList;
        
        // Calculate summary from latest and first measurements
        if (inbodyList.length >= 2) {
          final latest = inbodyList.first;
          final first = inbodyList.last;
          
          final latestWeight = (latest['weight_kg'] ?? 0) as num;
          final firstWeight = (first['weight_kg'] ?? 0) as num;
          final weightLost = firstWeight - latestWeight;
          
          final latestMuscle = (latest['muscle_mass_kg'] ?? 0) as num;
          final firstMuscle = (first['muscle_mass_kg'] ?? 0) as num;
          final muscleGained = latestMuscle - firstMuscle;
          
          final latestBodyFat = (latest['body_fat_percentage'] ?? 0) as num;
          final firstBodyFat = (first['body_fat_percentage'] ?? 0) as num;
          final bodyFatChange = firstBodyFat - latestBodyFat;
          
          _summary.value = {
            'weight_lost': weightLost.toDouble(),
            'muscle_gained': muscleGained.toDouble(),
            'body_fat_change': bodyFatChange.toDouble(),
            'current_weight': latestWeight.toDouble(),
            'current_body_fat': latestBodyFat.toDouble(),
            'current_muscle': latestMuscle.toDouble(),
          };
        } else if (inbodyList.isNotEmpty) {
          final latest = inbodyList.first;
          _summary.value = {
            'weight_lost': 0.0,
            'muscle_gained': 0.0,
            'body_fat_change': 0.0,
            'current_weight': (latest['weight_kg'] ?? 0).toDouble(),
            'current_body_fat': (latest['body_fat_percentage'] ?? 0).toDouble(),
            'current_muscle': (latest['muscle_mass_kg'] ?? 0).toDouble(),
          };
        } else {
          _summary.value = {
            'weight_lost': 0.0,
            'muscle_gained': 0.0,
            'body_fat_change': 0.0,
            'current_weight': 0.0,
            'current_body_fat': 0.0,
            'current_muscle': 0.0,
          };
        }
      } catch (e) {
        print('Error fetching InBody: $e');
        _inbodyMeasurements.value = [];
        _summary.value = {
          'weight_lost': 0.0,
          'muscle_gained': 0.0,
          'body_fat_change': 0.0,
          'current_weight': 0.0,
          'current_body_fat': 0.0,
          'current_muscle': 0.0,
        };
      }

      // Fetch body measurements (manual measurements)
      try {
        final memberData = await api.membersApi.getById(memberId);
        final measurements = memberData['body_measurements'] ?? memberData['measurements'] ?? [];
        if (measurements is List) {
          _bodyMeasurements.value = (measurements as List).map((e) => e as Map<String, dynamic>).toList();
        } else {
          _bodyMeasurements.value = [];
        }
      } catch (e) {
        _bodyMeasurements.value = [];
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch progress: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: NeonTheme.neonGreen),
          );
        }

        return RefreshIndicator(
          onRefresh: _fetchProgress,
          color: NeonTheme.neonGreen,
          backgroundColor: NeonTheme.bgCard,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Aesthetic Header - Full Width
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        NeonTheme.neonPurple.withOpacity(0.3),
                        NeonTheme.neonBlue.withOpacity(0.3),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonPurple.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.analytics_rounded,
                          color: NeonTheme.neonPurple,
                          size: 28.sp,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ANALYTICS',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Track your fitness progress',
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
              
              SliverToBoxAdapter(
                child: _buildGeneralTab(),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildGeneralTab() {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            // Date Range Selector
            PremiumCard(
              padding: EdgeInsets.all(16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_today_rounded, 
                        color: NeonTheme.neonGreen, size: 20.sp),
                      SizedBox(width: 12.w),
                      Text(
                        DateFormat('dd/MM/yy').format(DateTime.now().subtract(const Duration(days: 7))),
                        style: NeonTheme.bodyMedium.copyWith(
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                  Icon(Icons.arrow_forward_rounded, 
                    color: NeonTheme.textSecondary, size: 20.sp),
                  Row(
                    children: [
                      Text(
                        DateFormat('dd/MM/yy').format(DateTime.now()),
                        style: NeonTheme.bodyMedium.copyWith(
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Icon(Icons.calendar_today_rounded, 
                        color: NeonTheme.neonGreen, size: 20.sp),
                    ],
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 24.h),
            
            // KPI Indicators
            Row(
              children: [
                  Expanded(
                    child: _buildKPICard(
                      'Power',
                      '68%',
                      NeonTheme.neonPurple,
                      Icons.fitness_center_rounded,
                    ),
                  ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildKPICard(
                    'Cardio',
                    '18%',
                    NeonTheme.neonOrange,
                    Icons.directions_run_rounded,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildKPICard(
                    'Stretching',
                    '14%',
                    NeonTheme.neonBlue,
                    Icons.self_improvement_rounded,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 24.h),
            
            // Donut Chart
            PremiumCard(
              padding: EdgeInsets.all(24.w),
              child: Column(
                children: [
                  SizedBox(
                    height: 200.h,
                    child: _buildDonutChart(),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 24.h),
            
            // Best Results Section
            Text(
              'THE BEST RESULTS',
              style: NeonTheme.headlineSmall.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            SizedBox(height: 16.h),
            
            // Best Muscle Group
            _buildBestResultCard(
              icon: Icons.fitness_center_rounded,
              title: 'The best muscle group',
              value: 'Biceps',
              change: '+6 cm',
              fromTo: 'from 22 cm to 28 cm',
              color: NeonTheme.neonGreen,
            ),
            SizedBox(height: 12.h),
            
            // Best Cardio Result
            _buildBestResultCard(
              icon: Icons.directions_run_rounded,
              title: 'The best cardio result',
              value: 'Distance running',
              change: '8 km',
              fromTo: 'from 5 km to 8 km',
              color: NeonTheme.neonGreen,
            ),
          ],
        ),
      );
  }


  Widget _buildKPICard(String label, String value, Color color, IconData icon) {
    return PremiumCard(
      padding: EdgeInsets.all(16.w),
      accentColor: color,
      borderRadius: 16,
      child: Column(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            value,
            style: NeonTheme.headlineMedium.copyWith(
              fontSize: 20.sp,
              fontWeight: FontWeight.w800,
              color: color,
              height: 1.2,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: NeonTheme.bodySmall.copyWith(
              fontSize: 11.sp,
              color: NeonTheme.textSecondary,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDonutChart() {
    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 60.r,
        sections: [
          PieChartSectionData(
            value: 68,
            color: NeonTheme.neonPurple,
            title: '68%',
            radius: 50.r,
            titleStyle: NeonTheme.labelMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          PieChartSectionData(
            value: 18,
            color: NeonTheme.neonOrange,
            title: '18%',
            radius: 50.r,
            titleStyle: NeonTheme.labelMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          PieChartSectionData(
            value: 14,
            color: NeonTheme.neonBlue,
            title: '14%',
            radius: 50.r,
            titleStyle: NeonTheme.labelMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBestResultCard({
    required IconData icon,
    required String title,
    required String value,
    required String change,
    required String fromTo,
    required Color color,
  }) {
    return PremiumCard(
      padding: EdgeInsets.all(20.w),
      accentColor: color,
      borderRadius: 16,
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: NeonTheme.bodyMedium.copyWith(
                    fontSize: 12.sp,
                    color: NeonTheme.textSecondary,
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: NeonTheme.headlineSmall.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  fromTo,
                  style: NeonTheme.bodySmall.copyWith(
                    fontSize: 11.sp,
                    color: NeonTheme.textSecondary,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withOpacity(0.8)],
              ),
              borderRadius: BorderRadius.circular(100.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.trending_up_rounded, 
                  color: Colors.white, size: 16.sp),
                SizedBox(width: 4.w),
                Text(
                  change,
                  style: NeonTheme.labelMedium.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementSection(
    String label,
    dynamic currentValue,
    String period,
    String change,
    String past,
    String current,
  ) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: NeonTheme.modernCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: NeonTheme.headlineSmall.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              Row(
                children: [
                  Text(
                    period,
                    style: NeonTheme.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: NeonTheme.textSecondary,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [NeonTheme.neonGreen, NeonTheme.neonGreen.withOpacity(0.8)],
                      ),
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.trending_up_rounded, 
                          color: Colors.white, size: 14.sp),
                        SizedBox(width: 4.w),
                        Text(
                          change,
                          style: NeonTheme.labelSmall.copyWith(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                past,
                style: NeonTheme.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  color: NeonTheme.textSecondary,
                ),
              ),
              Icon(Icons.arrow_forward_rounded, 
                color: NeonTheme.neonPurple, size: 20.sp),
              Text(
                current,
                style: NeonTheme.titleMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          // Chart placeholder
          Container(
            height: 120.h,
            decoration: BoxDecoration(
              color: NeonTheme.bgCardLight,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Center(
              child: Icon(Icons.show_chart_rounded, 
                size: 32.sp, color: NeonTheme.textTertiary),
            ),
          ),
        ],
      ),
    );
  }
}
