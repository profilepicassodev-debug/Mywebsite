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

class _SpiviDetailPageState extends State<SpiviDetailPage> {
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
  Widget build(BuildContext context) {
    final data = widget.sessionData ?? _sessionData;
    
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 200.h,
            pinned: true,
            backgroundColor: NeonTheme.bgCard,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new, color: NeonTheme.textPrimary, size: 20.sp),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'INDOOR CYCLING',
                style: NeonTheme.headlineSmall.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w900,
                ),
              ),
              centerTitle: true,
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      NeonTheme.neonBlue.withOpacity(0.3),
                      NeonTheme.neonPurple.withOpacity(0.3),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // INFO Section
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
              child: PremiumCard(
                child: Row(
                  children: [
                    Icon(Icons.emoji_events_rounded, color: NeonTheme.neonYellow, size: 32.sp),
                    SizedBox(width: 16.w),
                    Text(
                      '${data['total_points'] ?? 0} TOTAL POINTS',
                      style: NeonTheme.headlineSmall.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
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
                    ),
                  ),
                  SizedBox(height: 16.h),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12.w,
                    crossAxisSpacing: 12.h,
                    childAspectRatio: 1.5,
                    children: [
                      _buildMetricCard(
                        'Max Power',
                        '${data['max_power'] ?? 0}',
                        Icons.bolt_rounded,
                        NeonTheme.neonYellow,
                      ),
                      _buildMetricCard(
                        'Average Power',
                        '${data['average_power'] ?? 0} (WATT)',
                        Icons.bolt_rounded,
                        NeonTheme.neonYellow,
                      ),
                      _buildMetricCard(
                        'Max RPM',
                        '${data['max_rpm'] ?? 0}',
                        Icons.speed_rounded,
                        NeonTheme.neonBlue,
                      ),
                      _buildMetricCard(
                        'Average Cadence',
                        '${data['average_cadence'] ?? 0} (RPM)',
                        Icons.speed_rounded,
                        NeonTheme.neonBlue,
                      ),
                      _buildMetricCard(
                        'Max Heart Rate',
                        data['max_heart_rate'] != null && (data['max_heart_rate'] as num) > 0
                            ? '${data['max_heart_rate']}'
                            : '0',
                        Icons.favorite_rounded,
                        NeonTheme.error,
                      ),
                      _buildMetricCard(
                        'Average Heart Rate',
                        data['average_heart_rate'] != null && (data['average_heart_rate'] as num) > 0
                            ? '${data['average_heart_rate']} (BPM)'
                            : 'N/A',
                        Icons.favorite_rounded,
                        NeonTheme.error,
                      ),
                      _buildMetricCard(
                        'Total Distance',
                        '${data['total_distance_miles'] ?? 0} MILES',
                        Icons.directions_bike_rounded,
                        NeonTheme.neonGreen,
                      ),
                      _buildMetricCard(
                        'Burned Cals',
                        '${data['burned_cals'] ?? 0} (EST)',
                        Icons.local_fire_department_rounded,
                        NeonTheme.neonOrange,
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
                    ),
                  ),
                  SizedBox(height: 16.h),
                  PremiumCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'HEART RATE',
                          style: NeonTheme.bodyMedium.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: NeonTheme.textSecondary,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        SizedBox(
                          height: 200.h,
                          child: _buildHeartRateChart(data['heart_rate_data'] ?? []),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                  PremiumCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'POWER (WATT)',
                          style: NeonTheme.bodyMedium.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: NeonTheme.textSecondary,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        SizedBox(
                          height: 200.h,
                          child: _buildPowerChart(data['power_data'] ?? []),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          SliverToBoxAdapter(child: SizedBox(height: 32.h)),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return PremiumCard(
      padding: EdgeInsets.all(16.w),
      accentColor: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  title,
                  style: NeonTheme.bodySmall.copyWith(
                    fontSize: 11.sp,
                    color: NeonTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: NeonTheme.headlineSmall.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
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
          drawVerticalLine: false,
          horizontalInterval: 0.5,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: NeonTheme.textSecondary.withOpacity(0.1),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40.w,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toStringAsFixed(1)} BPM',
                  style: NeonTheme.bodySmall.copyWith(
                    fontSize: 10.sp,
                    color: NeonTheme.textSecondary,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30.h,
              interval: 8,
              getTitlesWidget: (value, meta) {
                final minutes = (value / 60).floor();
                return Text(
                  '${minutes}M',
                  style: NeonTheme.bodySmall.copyWith(
                    fontSize: 10.sp,
                    color: NeonTheme.textSecondary,
                  ),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: NeonTheme.error,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: NeonTheme.error.withOpacity(0.1),
            ),
          ),
        ],
        minY: 0,
        maxY: 2,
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

    final maxWatt = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final minWatt = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 20,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: NeonTheme.textSecondary.withOpacity(0.1),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40.w,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}',
                  style: NeonTheme.bodySmall.copyWith(
                    fontSize: 10.sp,
                    color: NeonTheme.textSecondary,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30.h,
              interval: 8,
              getTitlesWidget: (value, meta) {
                final minutes = (value / 60).floor();
                return Text(
                  '${minutes}M',
                  style: NeonTheme.bodySmall.copyWith(
                    fontSize: 10.sp,
                    color: NeonTheme.textSecondary,
                  ),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: NeonTheme.neonYellow,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: NeonTheme.neonYellow.withOpacity(0.1),
            ),
          ),
        ],
        minY: (minWatt - 20).clamp(0, double.infinity),
        maxY: maxWatt + 20,
      ),
    );
  }
}

