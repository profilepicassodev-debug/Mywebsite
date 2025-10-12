import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:fl_chart/fl_chart.dart';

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
import '../../../notifications/presentation/pages/notification_center_page.dart';

class MemberDashboardPage extends StatefulWidget {
  const MemberDashboardPage({super.key});

  @override
  State<MemberDashboardPage> createState() => _MemberDashboardPageState();
}

class _MemberDashboardPageState extends State<MemberDashboardPage>
    with TickerProviderStateMixin {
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
    // Initialize mock data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).initializeMockData();
      Provider.of<BookingProvider>(context, listen: false).initializeMockData();
      Provider.of<DietProvider>(context, listen: false).initializeMockData();
      Provider.of<AttendanceProvider>(context, listen: false).initializeMockData();
      Provider.of<NotificationProvider>(context, listen: false).loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: AppTheme.primaryColor,
          unselectedItemColor: AppTheme.textSecondary,
          selectedLabelStyle: GoogleFonts.poppins(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
          ),
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined, size: 24.sp),
              activeIcon: Icon(Icons.dashboard, size: 24.sp),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined, size: 24.sp),
              activeIcon: Icon(Icons.calendar_today, size: 24.sp),
              label: 'Booking',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_menu_outlined, size: 24.sp),
              activeIcon: Icon(Icons.restaurant_menu, size: 24.sp),
              label: 'Diet',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.trending_up_outlined, size: 24.sp),
              activeIcon: Icon(Icons.trending_up, size: 24.sp),
              label: 'Progress',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline, size: 24.sp),
              activeIcon: Icon(Icons.person, size: 24.sp),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardHomePage extends StatefulWidget {
  const DashboardHomePage({super.key});

  @override
  State<DashboardHomePage> createState() => _DashboardHomePageState();
}

class _DashboardHomePageState extends State<DashboardHomePage>
    with TickerProviderStateMixin {
  late AnimationController _flipController;
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late PageController _carouselController;
  int _currentCarouselIndex = 0;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _carouselController = PageController();

    // Start animations
    _fadeController.forward();
    _slideController.forward();
    
    // Auto-play carousel
    _startCarouselAutoPlay();
  }

  void _startCarouselAutoPlay() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _carouselController.nextPage(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
        _startCarouselAutoPlay();
      }
    });
  }

  @override
  void dispose() {
    _flipController.dispose();
    _slideController.dispose();
    _fadeController.dispose();
    _carouselController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final mediaController = Get.find<MediaController>();
    
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'My Dashboard',
          style: GoogleFonts.poppins(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => authController.logout(),
            icon: Icon(Icons.logout, size: 24.sp),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Card with Flip Animation
              _buildWelcomeCard(authController),
              
              SizedBox(height: 30.h),
              
              // Videos/Live Sessions Carousel
              _buildVideosCarousel(mediaController),
              
              SizedBox(height: 30.h),
              
              // Recent Sessions
              _buildRecentSessions(mediaController),
              
              SizedBox(height: 30.h),
              
              // Media Gallery
              _buildMediaGallery(mediaController),
              
              SizedBox(height: 30.h),
              
              // Statistics with Animations
              _buildStatisticsSection(),
              
              SizedBox(height: 30.h),
              
              // Quick Actions
              _buildQuickActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(AuthController authController) {
    return AnimatedBuilder(
      animation: _flipController,
      builder: (context, child) {
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(_flipController.value * 3.14159),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              gradient: AppTheme.accentGradient,
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accentColor.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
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
                            'Welcome back,',
                        style: GoogleFonts.poppins(
                              fontSize: 18.sp,
                              color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      SizedBox(height: 4.h),
                          Text(
                            authController.currentUserName,
                            style: GoogleFonts.poppins(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                      ),
                    ],
                  ),
                    ),
                    GestureDetector(
                      onTap: () {
                        _flipController.forward().then((_) {
                          _flipController.reverse();
                        });
                      },
                      child: Container(
                        width: 60.w,
                        height: 60.w,
                    decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(30.r),
                    ),
                    child: Icon(
                          Icons.fitness_center,
                      color: Colors.white,
                          size: 30.sp,
                        ),
                    ),
                  ),
                ],
              ),
                SizedBox(height: 12.h),
                Text(
                  'Ready to crush your fitness goals today?',
                  style: GoogleFonts.poppins(
                    fontSize: 16.sp,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0);
  }

  Widget _buildVideosCarousel(MediaController mediaController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
            Text(
              'Live Sessions & Videos',
              style: GoogleFonts.poppins(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppTheme.textColor,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                'View All',
                style: GoogleFonts.poppins(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
        SizedBox(
          height: 200.h,
          child: PageView.builder(
            controller: _carouselController,
            onPageChanged: (index) {
              setState(() {
                _currentCarouselIndex = index;
              });
            },
            itemCount: mediaController.videos.length,
            itemBuilder: (context, index) {
              final video = mediaController.videos[index];
              return _buildVideoCard(video, index);
            },
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            mediaController.videos.length,
            (index) => Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              width: _currentCarouselIndex == index ? 20.w : 8.w,
              height: 8.h,
              decoration: BoxDecoration(
                color: _currentCarouselIndex == index
                    ? AppTheme.primaryColor
                    : AppTheme.primaryColor.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
                    ),
                  ),
                ],
    ).animate().slideX(begin: 0.3, end: 0, delay: 200.ms);
  }

  Widget _buildVideoCard(VideoModel video, int index) {
                    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          children: [
            // Background Image
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(video.thumbnailUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            // Gradient Overlay
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
            // Content
            Positioned(
              bottom: 16.w,
              left: 16.w,
              right: 16.w,
                      child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                  Row(
                    children: [
                      if (video.isLive)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6.w,
                                height: 6.h,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 4.w),
                          Text(
                                'LIVE',
                            style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Spacer(),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          _formatDuration(video.duration),
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ],
                          ),
                          SizedBox(height: 8.h),
                          Text(
                    video.title,
                            style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 12.r,
                        backgroundImage: NetworkImage(video.instructorImageUrl),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          video.instructorName,
                          style: GoogleFonts.poppins(
                            fontSize: 12.sp,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.play_circle_filled,
                        color: Colors.white,
                        size: 24.sp,
                          ),
                        ],
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().scale(delay: (index * 100).ms);
  }

  Widget _buildRecentSessions(MediaController mediaController) {
                  return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Sessions',
              style: GoogleFonts.poppins(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppTheme.textColor,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                'View All',
                style: GoogleFonts.poppins(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        ...mediaController.recentSessions.map((session) => 
          _buildSessionCard(session, mediaController.recentSessions.indexOf(session))
        ),
      ],
    ).animate().slideY(begin: 0.3, end: 0, delay: 400.ms);
  }

  Widget _buildSessionCard(SessionModel session, int index) {
                      return Container(
                        margin: EdgeInsets.only(bottom: 12.h),
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 50.w,
                              height: 50.w,
                              decoration: BoxDecoration(
              color: _getSessionColor(session.status).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(25.r),
                              ),
                              child: Icon(
              _getSessionIcon(session.type),
              color: _getSessionColor(session.status),
                                size: 24.sp,
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                  session.title,
                                    style: GoogleFonts.poppins(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                    color: AppTheme.textColor,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                  session.description,
                                    style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                                      color: AppTheme.textSecondary,
                                    ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14.sp,
                      color: AppTheme.textSecondary,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      _formatDateTime(session.scheduledTime),
                      style: GoogleFonts.poppins(
                        fontSize: 12.sp,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                              decoration: BoxDecoration(
                        color: _getSessionColor(session.status).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                        session.status.toUpperCase(),
                                style: GoogleFonts.poppins(
                          fontSize: 10.sp,
                          color: _getSessionColor(session.status),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
              ],
            ),
          ),
        ],
      ),
    ).animate().slideX(begin: 0.3, end: 0, delay: (index * 100).ms);
  }

  Widget _buildMediaGallery(MediaController mediaController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
              Text(
              'Media Gallery',
                style: GoogleFonts.poppins(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                color: AppTheme.textColor,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                'View All',
                style: GoogleFonts.poppins(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
              SizedBox(height: 16.h),
        SizedBox(
          height: 120.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: mediaController.recentGalleryItems.length,
            itemBuilder: (context, index) {
              final item = mediaController.recentGalleryItems[index];
              return _buildGalleryItem(item, index);
            },
          ),
        ),
      ],
    ).animate().slideY(begin: 0.3, end: 0, delay: 600.ms);
  }

  Widget _buildGalleryItem(MediaGalleryItem item, int index) {
    return GestureDetector(
      onTap: () => _showMediaDetails(item),
      child: Container(
        width: 150.w,
        margin: EdgeInsets.only(right: 12.w),
                decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
                    ),
                  ],
                ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(item.imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
              
              // Video Play Button Overlay
              if (item.videoUrl != null)
                Positioned(
                  top: 8.w,
                  right: 8.w,
                  child: Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Icon(
                      Icons.play_arrow,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                  ),
                ),
              
              // Video Duration Badge
              if (item.videoUrl != null)
                Positioned(
                  top: 8.w,
                  left: 8.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      'VIDEO',
                      style: GoogleFonts.poppins(
                        fontSize: 8.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              
              Positioned(
                bottom: 8.w,
                left: 8.w,
                right: 8.w,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              Text(
                      item.title,
                style: GoogleFonts.poppins(
                        fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      item.type.toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontSize: 10.sp,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().scale(delay: (index * 100).ms);
  }

  Widget _buildStatisticsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Statistics',
          style: GoogleFonts.poppins(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: AppTheme.textColor,
          ),
        ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
              child: _buildAnimatedStatCard(
                'Workouts This Week',
                '5',
                FontAwesomeIcons.dumbbell,
                      AppTheme.primaryColor,
                0,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
              child: _buildAnimatedStatCard(
                'Diet Plans',
                '2',
                      FontAwesomeIcons.appleWhole,
                      AppTheme.secondaryColor,
                1,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
              child: _buildAnimatedStatCard(
                'Bookings',
                '3',
                FontAwesomeIcons.calendarCheck,
                Colors.green,
                2,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
              child: _buildAnimatedStatCard(
                      'Progress',
                '85%',
                      FontAwesomeIcons.chartLine,
                Colors.purple,
                3,
                    ),
                  ),
                ],
              ),
            ],
    ).animate().slideY(begin: 0.3, end: 0, delay: 800.ms);
  }

  Widget _buildAnimatedStatCard(String title, String value, IconData icon, Color color, int delay) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(25.r),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24.sp,
            ),
          ),
          SizedBox(height: 12.h),
              Text(
                value,
                style: GoogleFonts.poppins(
              fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
                ),
              ),
          SizedBox(height: 4.h),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().scale(delay: (delay * 100).ms).then().shimmer(duration: 1000.ms);
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
          Text(
          'Quick Actions',
            style: GoogleFonts.poppins(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppTheme.textColor,
          ),
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: _buildAnimatedActionCard(
                'Book Session',
                FontAwesomeIcons.calendarPlus,
                AppTheme.primaryColor,
                () => Get.toNamed('/booking'),
                0,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: _buildAnimatedActionCard(
                'View Diet Plans',
                FontAwesomeIcons.appleWhole,
                AppTheme.secondaryColor,
                () => Get.toNamed('/diet'),
                1,
            ),
          ),
        ],
      ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: _buildAnimatedActionCard(
                'Track Progress',
                FontAwesomeIcons.chartLine,
                Colors.purple,
                () => Get.toNamed('/progress'),
                2,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: _buildAnimatedActionCard(
                'My Profile',
                FontAwesomeIcons.user,
                Colors.orange,
                () => Get.toNamed('/profile'),
                3,
              ),
            ),
          ],
        ),
      ],
    ).animate().slideY(begin: 0.3, end: 0, delay: 1000.ms);
  }

  Widget _buildAnimatedActionCard(String title, IconData icon, Color color, VoidCallback onTap, int delay) {
    return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 50.w,
                height: 50.w,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(25.r),
                ),
              child: Icon(
                icon,
                color: color,
                size: 24.sp,
              ),
              ),
              SizedBox(height: 12.h),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppTheme.textColor,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
    ).animate().scale(delay: (delay * 100).ms).then().shimmer(duration: 800.ms);
  }

  Color _getSessionColor(String status) {
    switch (status) {
      case 'upcoming':
        return Colors.blue;
      case 'live':
        return Colors.red;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getSessionIcon(String type) {
    switch (type) {
      case 'workout':
        return FontAwesomeIcons.dumbbell;
      case 'nutrition':
        return FontAwesomeIcons.appleWhole;
      case 'consultation':
        return FontAwesomeIcons.userDoctor;
      default:
        return FontAwesomeIcons.calendar;
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = dateTime.difference(now);
    
    if (difference.isNegative) {
      return 'Completed';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inMinutes}m ago';
    }
  }

  void _showMediaDetails(MediaGalleryItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.symmetric(vertical: 12.h),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            
            // Media Content
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Media Preview
                    Container(
                      width: double.infinity,
                      height: 200.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        image: DecorationImage(
                          image: NetworkImage(item.imageUrl),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Stack(
                        children: [
                          // Video Play Button
                          if (item.videoUrl != null)
                            Center(
                              child: GestureDetector(
                                onTap: () => _playVideo(item),
                                child: Container(
                                  width: 80.w,
                                  height: 80.w,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(40.r),
                                  ),
                                  child: Icon(
                                    Icons.play_arrow,
                                    color: Colors.white,
                                    size: 40.sp,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 20.h),
                    
                    // Media Info
                    Text(
                      item.title,
                      style: GoogleFonts.poppins(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      item.description,
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    
                    SizedBox(height: 16.h),
                    
                    // Media Details
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Text(
                            item.type.toUpperCase(),
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (item.videoUrl != null) ...[
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              color: AppTheme.secondaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.play_circle_outline,
                                  size: 16.sp,
                                  color: AppTheme.secondaryColor,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  'VIDEO',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.sp,
                                    color: AppTheme.secondaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    
                    if (item.instructorName != null) ...[
                      SizedBox(height: 16.h),
                      Row(
                        children: [
                          Icon(
                            Icons.person,
                            size: 16.sp,
                            color: AppTheme.textSecondary,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'Instructor: ${item.instructorName}',
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                    
                    if (item.tags.isNotEmpty) ...[
                      SizedBox(height: 16.h),
                      Text(
                        'Tags:',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: item.tags.map((tag) => Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            '#$tag',
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        )).toList(),
                      ),
                    ],
                    
                    const Spacer(),
                    
                    // Action Buttons
                    if (item.videoUrl != null)
                      SizedBox(
                        width: double.infinity,
                        height: 50.h,
                        child: ElevatedButton(
                          onPressed: () => _playVideo(item),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.play_arrow,
                                color: Colors.white,
                                size: 20.sp,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'Play Video',
                                style: GoogleFonts.poppins(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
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

  void _playVideo(MediaGalleryItem item) {
    Get.back(); // Close the modal
    Get.snackbar(
      'Video Player',
      'Playing: ${item.title}',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppTheme.primaryColor,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
    
    // In a real app, you would:
    // 1. Launch a video player screen
    // 2. Use video_player package to play the video
    // 3. Track video analytics
    // 4. Handle video controls and fullscreen
    
    // Example implementation:
    // Get.to(() => VideoPlayerScreen(videoUrl: item.videoUrl!, title: item.title));
  }
}
