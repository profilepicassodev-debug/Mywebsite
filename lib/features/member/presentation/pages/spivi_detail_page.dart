import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class SpiviDetailPage extends StatefulWidget {
  final Map<String, dynamic>? sessionData;
  
  const SpiviDetailPage({super.key, this.sessionData});

  @override
  State<SpiviDetailPage> createState() => _SpiviDetailPageState();
}

class _SpiviDetailPageState extends State<SpiviDetailPage> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  
  // Mock data - replace with actual API data
  final Map<String, dynamic> _sessionData = {
    'total_points': 553,
    'max_power': 159,
    'average_power': 150,
    'max_rpm': 71,
    'average_cadence': 69,
    'max_heart_rate': 0,
    'average_heart_rate': 0,
    'total_distance_miles': 13.9,
    'burned_cals': 489,
    'session_date': DateTime.now().toString(),
    'heart_rate_data': List.generate(58, (i) => {'time': i, 'bpm': 0.5}),
    'power_data': List.generate(58, (i) => {'time': i, 'watt': 120 + (i % 20)}),
  };

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.sessionData ?? _sessionData;
    
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: FadeTransition(
        opacity: _fadeAnimation,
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
                      NeonTheme.neonBlue.withOpacity(0.3),
                      NeonTheme.neonGreen.withOpacity(0.3),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios_new, color: NeonTheme.textPrimary, size: 20.sp),
                      onPressed: () => Get.back(),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: NeonTheme.neonGreen.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.directions_bike_rounded,
                        color: NeonTheme.neonGreen,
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
                            'INDOOR CYCLING',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Your session performance',
                            style: NeonTheme.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: NeonTheme.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // INFO Section with Animation
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: PremiumCard(
                    padding: EdgeInsets.all(20.w),
                    accentColor: NeonTheme.neonGreen,
                    enableGlow: true,
                    borderRadius: 20,
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.neonGreen.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12.r),
                            boxShadow: [
                              BoxShadow(
                                color: NeonTheme.neonGreen.withOpacity(0.4),
                                blurRadius: 12,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.emoji_events_rounded,
                            color: NeonTheme.neonGreen,
                            size: 32.sp,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TOTAL POINTS',
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                '${data['total_points'] ?? 0}',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // METRICS Section
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'METRICS',
                      style: NeonTheme.headlineSmall.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12.w,
                      crossAxisSpacing: 12.h,
                      childAspectRatio: 1.8,
                      children: [
                        _buildAnimatedMetricCard(
                          'Max Power',
                          '${data['max_power'] ?? 0}',
                          'WATT',
                          Icons.flash_on_rounded,
                          NeonTheme.neonOrange,
                        ),
                        _buildAnimatedMetricCard(
                          'Average Power',
                          '${data['average_power'] ?? 150}',
                          'WATT',
                          Icons.flash_on_rounded,
                          NeonTheme.neonOrange,
                        ),
                        _buildAnimatedMetricCard(
                          'Max RPM',
                          '${data['max_rpm'] ?? 0}',
                          'RPM',
                          Icons.speed_rounded,
                          NeonTheme.neonBlue,
                        ),
                        _buildAnimatedMetricCard(
                          'Average Cadence',
                          '${data['average_cadence'] ?? 0}',
                          'RPM',
                          Icons.speed_rounded,
                          NeonTheme.neonBlue,
                        ),
                        _buildAnimatedMetricCard(
                          'Max Heart Rate',
                          data['max_heart_rate'] != null && (data['max_heart_rate'] as num) > 0
                              ? '${data['max_heart_rate']}'
                              : '0',
                          'BPM',
                          Icons.favorite_rounded,
                          NeonTheme.error,
                        ),
                        _buildAnimatedMetricCard(
                          'Average Heart Rate',
                          data['average_heart_rate'] != null && (data['average_heart_rate'] as num) > 0
                              ? '${data['average_heart_rate']}'
                              : 'N/A',
                          'BPM',
                          Icons.favorite_rounded,
                          NeonTheme.error,
                        ),
                        _buildAnimatedMetricCard(
                          'Total Distance',
                          '${data['total_distance_miles'] ?? 0}',
                          'MILES',
                          Icons.directions_bike_rounded,
                          NeonTheme.neonGreen,
                        ),
                        _buildAnimatedMetricCard(
                          'Burned Cals',
                          '${data['burned_cals'] ?? 0}',
                          'EST',
                          Icons.local_fire_department_rounded,
                          NeonTheme.neonPink,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // PERFORMANCE Section
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PERFORMANCE',
                      style: NeonTheme.headlineSmall.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    PremiumCard(
                      padding: EdgeInsets.all(20.w),
                      accentColor: NeonTheme.error,
                      enableGlow: true,
                      borderRadius: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'HEART RATE (BPM)',
                            style: NeonTheme.titleMedium.copyWith(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          SizedBox(
                            height: 180.h,
                            child: _buildHeartRateChart(data['heart_rate_data'] ?? []),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                    PremiumCard(
                      padding: EdgeInsets.all(20.w),
                      accentColor: NeonTheme.neonOrange,
                      enableGlow: true,
                      borderRadius: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'POWER (WATT)',
                            style: NeonTheme.titleMedium.copyWith(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          SizedBox(
                            height: 180.h,
                            child: _buildPowerChart(data['power_data'] ?? []),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            SliverToBoxAdapter(child: SizedBox(height: 80.h)),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedMetricCard(String title, String value, String unit, IconData icon, Color color) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: PremiumCard(
            padding: EdgeInsets.all(16.w),
            accentColor: color,
            enableGlow: true,
            borderRadius: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: color, size: 20.sp),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        title,
                        style: NeonTheme.bodySmall.copyWith(
                          fontSize: 12.sp,
                          color: NeonTheme.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  value,
                  style: NeonTheme.headlineSmall.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  unit,
                  style: NeonTheme.bodySmall.copyWith(
                    fontSize: 11.sp,
                    color: NeonTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeartRateChart(List<dynamic> data) {
    if (data.isEmpty) {
      return Center(
        child: Text(
          'No heart rate data available',
          style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
        ),
      );
    }

    final spots = data.asMap().entries.map((entry) {
      final time = entry.key.toDouble();
      final bpm = (entry.value['bpm'] ?? 0.5) as num;
      return FlSpot(time, bpm.toDouble());
    }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          getDrawingHorizontalLine: (value) => FlLine(
            color: NeonTheme.textSecondary.withOpacity(0.2),
            strokeWidth: 1,
          ),
          getDrawingVerticalLine: (value) => FlLine(
            color: NeonTheme.textSecondary.withOpacity(0.2),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                switch (value.toInt()) {
                  case 0: return Text('0S', style: NeonTheme.bodySmall);
                  case 8: return Text('8M', style: NeonTheme.bodySmall);
                  case 16: return Text('16M', style: NeonTheme.bodySmall);
                  case 25: return Text('25M', style: NeonTheme.bodySmall);
                  case 33: return Text('33M', style: NeonTheme.bodySmall);
                  case 41: return Text('41M', style: NeonTheme.bodySmall);
                  case 50: return Text('50M', style: NeonTheme.bodySmall);
                  case 58: return Text('58M', style: NeonTheme.bodySmall);
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                if (value == 0.5) return Text('0.5 BPM', style: NeonTheme.bodySmall);
                if (value == 1) return Text('1 BPM', style: NeonTheme.bodySmall);
                return const Text('');
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: NeonTheme.textSecondary.withOpacity(0.3), width: 1),
        ),
        minX: 0,
        maxX: 58,
        minY: 0,
        maxY: 1.5,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: NeonTheme.error,
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: NeonTheme.error.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPowerChart(List<dynamic> data) {
    if (data.isEmpty) {
      return Center(
        child: Text(
          'No power data available',
          style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
        ),
      );
    }

    final spots = data.asMap().entries.map((entry) {
      final time = entry.key.toDouble();
      final watt = (entry.value['watt'] ?? 0) as num;
      return FlSpot(time, watt.toDouble());
    }).toList();

    final maxWatt = spots.isNotEmpty ? spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) : 160.0;
    final minWatt = spots.isNotEmpty ? spots.map((s) => s.y).reduce((a, b) => a < b ? a : b) : 0.0;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          getDrawingHorizontalLine: (value) => FlLine(
            color: NeonTheme.textSecondary.withOpacity(0.2),
            strokeWidth: 1,
          ),
          getDrawingVerticalLine: (value) => FlLine(
            color: NeonTheme.textSecondary.withOpacity(0.2),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                switch (value.toInt()) {
                  case 0: return Text('0S', style: NeonTheme.bodySmall);
                  case 8: return Text('8M', style: NeonTheme.bodySmall);
                  case 16: return Text('16M', style: NeonTheme.bodySmall);
                  case 25: return Text('25M', style: NeonTheme.bodySmall);
                  case 33: return Text('33M', style: NeonTheme.bodySmall);
                  case 41: return Text('41M', style: NeonTheme.bodySmall);
                  case 50: return Text('50M', style: NeonTheme.bodySmall);
                  case 58: return Text('58M', style: NeonTheme.bodySmall);
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                if (value == 50) return Text('50W', style: NeonTheme.bodySmall);
                if (value == 100) return Text('100W', style: NeonTheme.bodySmall);
                if (value == 150) return Text('150W', style: NeonTheme.bodySmall);
                return const Text('');
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: NeonTheme.textSecondary.withOpacity(0.3), width: 1),
        ),
        minX: 0,
        maxX: 58,
        minY: (minWatt - 20).clamp(0, double.infinity),
        maxY: maxWatt + 20,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: NeonTheme.neonOrange,
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: NeonTheme.neonOrange.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }
}
