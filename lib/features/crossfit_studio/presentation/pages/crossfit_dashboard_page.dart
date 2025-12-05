import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class CrossfitDashboardPage extends StatefulWidget {
  const CrossfitDashboardPage({super.key});

  @override
  State<CrossfitDashboardPage> createState() => _CrossfitDashboardPageState();
}

class _CrossfitDashboardPageState extends State<CrossfitDashboardPage> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser;

    return GlassScaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: GlassCard.strong(
                  margin: EdgeInsets.all(16.w),
                  padding: EdgeInsets.all(20.w),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B35), Color(0xFFE85A24)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56.w,
                          height: 56.w,
                          decoration: const BoxDecoration(color: AppTheme.pureWhite, shape: BoxShape.circle),
                          child: Icon(Icons.fitness_center_rounded, size: 28.sp, color: const Color(0xFFFF6B35)),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('CrossFit & Spinning', style: AppTheme.headlineSmall.copyWith(color: AppTheme.pureWhite, fontWeight: FontWeight.w900, fontSize: 20.sp)),
                              SizedBox(height: 4.h),
                              Text(user?.name ?? 'Studio Manager', style: AppTheme.bodySmall.copyWith(color: AppTheme.pureWhite.withValues(alpha: 0.9), fontSize: 13.sp)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.notifications_rounded, color: AppTheme.pureWhite, size: 24.sp),
                          onPressed: () => Get.toNamed('/notification-center'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Stats Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Today's Schedule", style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800, fontSize: 18.sp)),
                      SizedBox(height: 16.h),
                      Row(
                        children: [
                          Expanded(child: _StatCard(title: 'Classes Today', value: '8', icon: Icons.event_rounded, color: Colors.blue)),
                          SizedBox(width: 12.w),
                          Expanded(child: _StatCard(title: 'Total Booked', value: '124', icon: Icons.people_rounded, color: Colors.green)),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(child: _StatCard(title: 'Available Spots', value: '36', icon: Icons.event_available_rounded, color: Colors.orange)),
                          SizedBox(width: 12.w),
                          Expanded(child: _StatCard(title: 'Active Instructors', value: '5', icon: Icons.person_rounded, color: Colors.purple)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              SliverToBoxAdapter(child: SizedBox(height: 24.h)),
              
              // Quick Actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Quick Actions', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800, fontSize: 18.sp)),
                      SizedBox(height: 16.h),
                    ],
                  ),
                ),
              ),
              
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12.h,
                    crossAxisSpacing: 12.w,
                    childAspectRatio: 1.4,
                  ),
                  delegate: SliverChildListDelegate([
                    _ActionCard(
                      title: 'Schedule Class',
                      icon: Icons.add_circle_rounded,
                      color: const Color(0xFFFF6B35),
                      onTap: () => Get.toNamed('/crossfit-schedule-class'),
                    ),
                    _ActionCard(
                      title: 'Class List',
                      icon: Icons.list_alt_rounded,
                      color: const Color(0xFF2196F3),
                      onTap: () => Get.toNamed('/crossfit-classes'),
                    ),
                    _ActionCard(
                      title: 'Instructors',
                      icon: Icons.people_alt_rounded,
                      color: const Color(0xFF4CAF50),
                      onTap: () => Get.toNamed('/crossfit-instructors'),
                    ),
                    _ActionCard(
                      title: 'Bookings',
                      icon: Icons.book_online_rounded,
                      color: const Color(0xFF9C27B0),
                      onTap: () => Get.toNamed('/crossfit-bookings'),
                    ),
                    _ActionCard(
                      title: 'Equipment',
                      icon: Icons.build_rounded,
                      color: const Color(0xFF607D8B),
                      onTap: () => Get.toNamed('/crossfit-equipment'),
                    ),
                    _ActionCard(
                      title: 'Checklists',
                      icon: Icons.checklist_rounded,
                      color: const Color(0xFF00BCD4),
                      onTap: () => Get.toNamed('/crossfit-checklists'),
                    ),
                    _ActionCard(
                      title: 'Reports',
                      icon: Icons.analytics_rounded,
                      color: const Color(0xFFFF9800),
                      onTap: () => Get.toNamed('/crossfit-reports'),
                    ),
                    _ActionCard(
                      title: 'Maintenance',
                      icon: Icons.handyman_rounded,
                      color: const Color(0xFFF44336),
                      onTap: () => Get.toNamed('/crossfit-maintenance'),
                    ),
                  ]),
                ),
              ),
              
              SliverToBoxAdapter(child: SizedBox(height: 24.h)),
              
              // Upcoming Classes
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Upcoming Classes', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800, fontSize: 18.sp)),
                          TextButton(
                            onPressed: () => Get.toNamed('/crossfit-classes'),
                            child: Text('View All', style: TextStyle(color: const Color(0xFFFF6B35), fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      _ClassCard(
                        title: 'CrossFit WOD',
                        instructor: 'Muzaffer',
                        time: '07:00 AM - 08:00 AM',
                        enrolled: 18,
                        capacity: 20,
                        type: 'crossfit',
                      ),
                      _ClassCard(
                        title: 'Spinning Advanced',
                        instructor: 'Sarah',
                        time: '09:00 AM - 10:00 AM',
                        enrolled: 12,
                        capacity: 15,
                        type: 'spinning',
                      ),
                      _ClassCard(
                        title: 'HIIT Express',
                        instructor: 'Muzaffer',
                        time: '12:00 PM - 12:45 PM',
                        enrolled: 8,
                        capacity: 20,
                        type: 'hiit',
                      ),
                    ],
                  ),
                ),
              ),
              
              SliverToBoxAdapter(child: SizedBox(height: 100.h)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard.subtle(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24.sp),
              Text(value, style: AppTheme.headlineMedium.copyWith(fontWeight: FontWeight.w900, color: color, fontSize: 24.sp)),
            ],
          ),
          SizedBox(height: 8.h),
          Text(title, style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary, fontSize: 12.sp)),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard.subtle(
      onTap: onTap,
      padding: EdgeInsets.all(16.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            title,
            style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600, fontSize: 13.sp),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  final String title;
  final String instructor;
  final String time;
  final int enrolled;
  final int capacity;
  final String type;

  const _ClassCard({
    required this.title,
    required this.instructor,
    required this.time,
    required this.enrolled,
    required this.capacity,
    required this.type,
  });

  Color get _typeColor {
    switch (type) {
      case 'crossfit':
        return const Color(0xFFFF6B35);
      case 'spinning':
        return const Color(0xFF9C27B0);
      case 'hiit':
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFull = enrolled >= capacity;
    final occupancyPercent = (enrolled / capacity * 100).clamp(0, 100);
    
    return GlassCard.subtle(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: _typeColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Text(
                            type.toUpperCase(),
                            style: TextStyle(color: _typeColor, fontSize: 10.sp, fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (isFull) ...[
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Text(
                              'FULL',
                              style: TextStyle(color: Colors.red, fontSize: 10.sp, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Text(title, style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 15.sp)),
                    SizedBox(height: 4.h),
                    Text('Instructor: $instructor', style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary, fontSize: 12.sp)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(Icons.access_time_rounded, size: 16.sp, color: AppTheme.textSecondary),
                  SizedBox(height: 4.h),
                  Text(time, style: AppTheme.bodySmall.copyWith(fontSize: 11.sp, fontWeight: FontWeight.w500)),
                ],
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4.r),
                  child: LinearProgressIndicator(
                    value: occupancyPercent / 100,
                    backgroundColor: Colors.grey.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(isFull ? Colors.red : Colors.green),
                    minHeight: 6.h,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Text('$enrolled/$capacity', style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w600, fontSize: 12.sp)),
            ],
          ),
        ],
      ),
    );
  }
}
