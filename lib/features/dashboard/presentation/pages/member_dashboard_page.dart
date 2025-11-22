import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/providers/booking_provider.dart';
import '../../../../core/providers/diet_provider.dart';
import '../../../../core/providers/attendance_provider.dart';
import '../../../../core/providers/notification_provider.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/providers/media_controller.dart';
import '../../../../core/models/media_models.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../booking/presentation/pages/booking_page.dart';
import '../../../diet/presentation/pages/diet_page.dart';
import '../../../progress/presentation/pages/progress_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';

class MemberDashboardPage extends StatefulWidget {
  const MemberDashboardPage({super.key});

  @override
  State<MemberDashboardPage> createState() => _MemberDashboardPageState();
}

class _MemberDashboardPageState extends State<MemberDashboardPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const DashboardHomePage(),
    const BookingPage(),
    const DietPage(),
    const ProgressPage(),
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // TODO: Replace with API calls
      // Provider.of<UserProvider>(context, listen: false).fetchUserData();
      // Provider.of<BookingProvider>(context, listen: false).fetchBookings();
      // Provider.of<DietProvider>(context, listen: false).fetchDietPlans();
      // Provider.of<AttendanceProvider>(context, listen: false).fetchAttendance();
      Provider.of<NotificationProvider>(context, listen: false).loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.pureWhite,
          boxShadow: [
            BoxShadow(
              color: AppTheme.pureBlack.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.dashboard_rounded, Icons.dashboard_outlined, 'Home'),
                _buildNavItem(1, Icons.calendar_month_rounded, Icons.calendar_month_outlined, 'Booking'),
                _buildNavItem(2, Icons.restaurant_rounded, Icons.restaurant_outlined, 'Diet'),
                _buildNavItem(3, Icons.trending_up_rounded, Icons.trending_up_outlined, 'Progress'),
                _buildNavItem(4, Icons.person_rounded, Icons.person_outline_rounded, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final isActive = _currentIndex == index;
    
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            gradient: isActive ? AppTheme.primaryGradient : null,
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isActive ? activeIcon : inactiveIcon,
                size: 24.sp,
                color: isActive ? AppTheme.pureWhite : AppTheme.darkGray,
              ),
              SizedBox(height: 4.h),
              Text(
                label,
                style: AppTheme.labelSmall.copyWith(
                  color: isActive ? AppTheme.pureWhite : AppTheme.darkGray,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============ DASHBOARD HOME PAGE ============
class DashboardHomePage extends StatefulWidget {
  const DashboardHomePage({super.key});

  @override
  State<DashboardHomePage> createState() => _DashboardHomePageState();
}

class _DashboardHomePageState extends State<DashboardHomePage> with TickerProviderStateMixin {
  late AnimationController _headerAnimController;
  late AnimationController _cardsAnimController;
  late Animation<double> _headerFadeAnimation;
  late Animation<Offset> _headerSlideAnimation;
  
  @override
  void initState() {
    super.initState();
    
    _headerAnimController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _cardsAnimController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _headerFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _headerAnimController, curve: Curves.easeOut),
    );
    
    _headerSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _headerAnimController, curve: Curves.easeOutCubic));
    
    _headerAnimController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _cardsAnimController.forward();
    });
  }

  @override
  void dispose() {
    _headerAnimController.dispose();
    _cardsAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser;
    
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Animated Header
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _headerFadeAnimation,
                child: SlideTransition(
                  position: _headerSlideAnimation,
                  child: Container(
                    margin: EdgeInsets.all(20.w),
                    padding: EdgeInsets.all(24.w),
                        decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                      boxShadow: AppTheme.glowShadow,
                        ),
                        child: Row(
                          children: [
                        // Avatar/Logo
                            Container(
                          width: 64.w,
                          height: 64.h,
                              decoration: BoxDecoration(
                            color: AppTheme.pureWhite,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.pureWhite, width: 3),
                          ),
                          padding: EdgeInsets.all(12.w),
                          child: Image.asset(
                            'assets/images/logo.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(Icons.person_rounded, size: 32.sp, color: AppTheme.primaryBlue);
                            },
                          ),
                        ),
                        
                        SizedBox(width: 16.w),
                        
                        // User info
                            Expanded(
          child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                                'Welcome Back!',
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.pureWhite.withValues(alpha: 0.9),
                        ),
                      ),
                      SizedBox(height: 4.h),
                                  Text(
                                user?.name ?? 'Member',
                                style: AppTheme.headlineSmall.copyWith(
                                  color: AppTheme.pureWhite,
                                  fontWeight: FontWeight.w900,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 2.h),
                  Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                                  color: AppTheme.pureWhite.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                              ),
                              child: Text(
                                  user?.membershipType ?? 'Premium',
                                  style: AppTheme.labelSmall.copyWith(
                                    color: AppTheme.pureWhite,
                                  fontWeight: FontWeight.w600,
                                ),
                    ),
                  ),
                ],
              ),
                        ),
                        
                        // Notification icon
                        IconButton(
                          onPressed: () => Get.toNamed('/notification-deeplink-debug'),
                          icon: Container(
                            padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                              color: AppTheme.pureWhite.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.notifications_rounded, color: AppTheme.pureWhite, size: 22.sp),
                    ),
                  ),
                ],
              ),
                  ),
                ),
              ),
            ),
            
            // Quick Stats
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: _buildQuickStats(),
              ),
            ),
            
            SliverToBoxAdapter(child: SizedBox(height: 24.h)),
              
              // Quick Actions
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: _buildQuickActions(),
              ),
            ),
            
            SliverToBoxAdapter(child: SizedBox(height: 24.h)),
              
              // Today's Schedule
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: _buildTodaysSchedule(),
              ),
            ),
            
            SliverToBoxAdapter(child: SizedBox(height: 24.h)),
            
            // Media Gallery
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: _buildMediaGallery(),
              ),
            ),
            
            SliverToBoxAdapter(child: SizedBox(height: 80.h)), // Added bottom padding
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    return FadeTransition(
      opacity: _headerFadeAnimation,
      child: Row(
        children: [
          Expanded(child: _buildStatCard('Workouts', '24', Icons.fitness_center_rounded, AppTheme.success)),
          SizedBox(width: 12.w),
          Expanded(child: _buildStatCard('Calories', '2,458', Icons.local_fire_department_rounded, AppTheme.error)),
          SizedBox(width: 12.w),
          Expanded(child: _buildStatCard('Days', '12', Icons.calendar_today_rounded, AppTheme.primaryBlue)),
                        ],
                      ),
                    );
                  }
                  
  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
                      return Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
                          children: [
                            Container(
            padding: EdgeInsets.all(10.w),
                              decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(height: 12.h),
                                  Text(
            value,
            style: AppTheme.headlineSmall.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
            label,
            style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray),
                            ),
                          ],
                        ),
                      );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
        SizedBox(height: 16.h),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 10.w,
          mainAxisSpacing: 10.h,
          childAspectRatio: 3.0, // Increased to prevent overflow
          children: [
            _buildActionCard('Check In', Icons.qr_code_scanner_rounded, AppTheme.primaryBlue, () => Get.toNamed('/member-qr-checkin')),
            _buildActionCard('Book Session', Icons.event_available_rounded, AppTheme.success, () => Get.toNamed('/booking')),
            _buildActionCard('Diet Plan', Icons.restaurant_menu_rounded, AppTheme.warning, () => Get.toNamed('/diet')),
            _buildActionCard('My Progress', Icons.trending_up_rounded, AppTheme.info, () => Get.toNamed('/progress')),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppTheme.pureWhite,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
              Container(
              padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: 0.7)],
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  boxShadow: [
                    BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 6.r,
                    offset: Offset(0, 2.h),
                    ),
                  ],
                ),
              child: Icon(icon, color: AppTheme.pureWhite, size: 18.sp),
            ),
            SizedBox(width: 6.w),
            Expanded(
              child: Text(
                title,
                style: AppTheme.titleSmall.copyWith(fontWeight: FontWeight.w700, fontSize: 12.sp),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildTodaysSchedule() {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
            Text("Today's Schedule", style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
            TextButton(
              onPressed: () => Get.toNamed('/my-bookings'),
              child: Text('View All', style: AppTheme.labelLarge.copyWith(color: AppTheme.primaryBlue)),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
        _buildScheduleCard('Personal Training', '10:00 AM - 11:00 AM', 'Trainer: John Doe', Icons.fitness_center_rounded, AppTheme.primaryBlue),
        SizedBox(height: 12.h),
        _buildScheduleCard('Yoga Session', '04:00 PM - 05:00 PM', 'Trainer: Jane Smith', Icons.self_improvement_rounded, AppTheme.success),
      ],
    );
  }

  Widget _buildScheduleCard(String title, String time, String trainer, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
                children: [
          Container(
            width: 56.w,
            height: 56.h,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Icon(icon, color: color, size: 28.sp),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                SizedBox(height: 4.h),
                Text(time, style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray)),
                Text(trainer, style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray)),
            ],
          ),
        ),
          Icon(Icons.arrow_forward_ios_rounded, size: 16.sp, color: AppTheme.mediumGray),
        ],
      ),
    );
  }

  Widget _buildMediaGallery() {
    final mediaController = Get.find<MediaController>();
    
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
            Text('Workout Videos', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
            TextButton(
              onPressed: () {},
              child: Text('See All', style: AppTheme.labelLarge.copyWith(color: AppTheme.primaryBlue)),
              ),
            ],
          ),
        SizedBox(height: 16.h),
        Obx(() {
          final videos = mediaController.videos.take(3).toList();
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3, // Increased to prevent overflow
            ),
            itemCount: videos.length,
            itemBuilder: (context, index) => _buildVideoCard(videos[index]),
          );
        }),
      ],
    );
  }

  Widget _buildVideoCard(VideoModel video) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        child: Stack(
          fit: StackFit.expand,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                    child: Image.asset(
                      video.id.hashCode % 3 == 0
                          ? 'assets/images/woman-training-gym.jpg'
                          : (video.id.hashCode % 3 == 1
                              ? 'assets/images/man-training-with-machine-medium-shot.jpg'
                              : 'assets/images/woman-jumping-with-rope-gym.jpg'),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                  Container(
          decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.2),
                          Colors.black.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                  ),
                  Center(
                    child: Icon(Icons.play_circle_outline_rounded, size: 48.sp, color: AppTheme.pureWhite),
              ),
            ],
          ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, AppTheme.pureBlack.withValues(alpha: 0.7)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
              Text(
                      video.title,
                      style: AppTheme.labelMedium.copyWith(color: AppTheme.pureWhite),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${video.duration.inMinutes}:${(video.duration.inSeconds % 60).toString().padLeft(2, '0')}',
                      style: AppTheme.labelSmall.copyWith(color: AppTheme.pureWhite.withValues(alpha: 0.8)),
              ),
            ],
          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
