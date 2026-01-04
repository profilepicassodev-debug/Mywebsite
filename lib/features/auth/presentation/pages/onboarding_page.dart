import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/providers/auth_controller.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingItem> _pages = [
    OnboardingItem(
      title: 'Welcome to\nTheXL Gym',
      subtitle: 'Transform your body, elevate your fitness journey',
      videoPath: 'assets/videos/mixkit-man-jumping-the-rope-at-the-gym-23056-hd-ready.mp4',
      backgroundColor: const Color(0xFF000000),
      isLogoScreen: false,
    ),
    OnboardingItem(
      title: 'World-Class\nEquipment',
      subtitle: 'Train with state-of-the-art fitness equipment and facilities',
      videoPath: 'assets/videos/100538-video-720.mp4',
      backgroundColor: const Color(0xFF1A1A1A),
      isLogoScreen: false,
    ),
    OnboardingItem(
      title: 'Expert Trainers\nPersonalized Plans',
      subtitle: 'Get guidance from certified trainers and personalized workout plans',
      videoPath: 'assets/videos/mixboxing.mp4',
      backgroundColor: const Color(0xFF1A1A1A),
      isLogoScreen: false,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  Future<void> _skipOnboarding() async {
    await _navigateAfterOnboarding();
  }

  Future<void> _nextPage() async {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      await _navigateAfterOnboarding();
    }
  }

  Future<void> _navigateAfterOnboarding() async {
    try {
      // Try to load user from storage to check if logged in
      try {
        final authController = Get.find<AuthController>();
        await authController.loadUserFromStorage();
        
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString(AppConstants.userTokenKey);
        
        if (token != null && authController.currentUser != null && authController.currentUser!.role != null) {
          // User is logged in, go to their dashboard
          final route = AppRoutes.getInitialRoute(authController.currentUser!.role!);
          Get.offAllNamed(route);
          return;
        }
      } catch (e) {
        // Auth controller not found or user not logged in, continue to login
      }
      
      // User not logged in, go to login page
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      // On error, just go to login
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: Stack(
        children: [
          // PageView with video backgrounds
          PageView.builder(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              return OnboardingSlide(
                item: _pages[index],
                isActive: _currentPage == index,
              );
            },
          ),

          // Skip Button
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: TextButton(
                  onPressed: _skipOnboarding,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                    backgroundColor: Colors.black.withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),
                  child: Text(
                    'SKIP',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Logo on top left of all screens
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Image.asset(
                  'assets/videos/TheXlGymlogo.png',
                  width: 60.w,
                  height: 60.w,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.fitness_center,
                      color: NeonTheme.neonBlue,
                      size: 40.sp,
                    );
                  },
                ),
              ),
            ),
          ),

          // Content Overlay
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                    Colors.black,
                  ],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(32.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title and Subtitle
                      Text(
                        _pages[_currentPage].title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        _pages[_currentPage].subtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.white.withOpacity(0.8),
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 40.h),

                      // Page Indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _pages.length,
                          (index) => _buildIndicator(index == _currentPage),
                        ),
                      ),
                      SizedBox(height: 32.h),

                      // Next Button
                      Container(
                        height: 56.h,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [NeonTheme.neonBlue, NeonTheme.neonBlue.withOpacity(0.7)],
                          ),
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: [
                            BoxShadow(
                              color: NeonTheme.neonBlue.withOpacity(0.4),
                              blurRadius: 20,
                              offset: Offset(0, 10.h),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _nextPage,
                            borderRadius: BorderRadius.circular(16.r),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _currentPage == _pages.length - 1 ? 'Get Started' : 'Next',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                    size: 24.sp,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicator(bool isActive) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      width: isActive ? 24.w : 8.w,
      height: 8.h,
      decoration: BoxDecoration(
        color: isActive ? NeonTheme.neonBlue : Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(4.r),
      ),
    );
  }
}

class OnboardingItem {
  final String title;
  final String subtitle;
  final String? videoPath;
  final Color backgroundColor;
  final bool isLogoScreen;

  OnboardingItem({
    required this.title,
    required this.subtitle,
    this.videoPath,
    required this.backgroundColor,
    this.isLogoScreen = false,
  });
}

class OnboardingSlide extends StatefulWidget {
  final OnboardingItem item;
  final bool isActive;

  const OnboardingSlide({
    super.key,
    required this.item,
    required this.isActive,
  });

  @override
  State<OnboardingSlide> createState() => _OnboardingSlideState();
}

class _OnboardingSlideState extends State<OnboardingSlide> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  void _initializeVideo() async {
    if (widget.item.videoPath == null) {
      return;
    }
    try {
      _controller = VideoPlayerController.asset(widget.item.videoPath!);
      await _controller!.initialize();
      _controller!.setLooping(true);
      _controller!.setVolume(0);
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        if (widget.isActive) {
          _controller!.play();
        }
      }
    } catch (e) {
      // Video initialization failed, continue without video
      if (mounted) {
        setState(() {
          _isInitialized = false;
        });
      }
    }
  }

  @override
  void didUpdateWidget(OnboardingSlide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive && _controller != null && _isInitialized) {
        _controller!.play();
      } else if (!widget.isActive && _controller != null) {
        _controller!.pause();
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: widget.item.backgroundColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video Background
          if (_isInitialized && _controller != null)
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller!.value.size.width,
                  height: _controller!.value.size.height,
                  child: VideoPlayer(_controller!),
                ),
              ),
            )
          else
            // Fallback gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    widget.item.backgroundColor,
                    widget.item.backgroundColor.withOpacity(0.8),
                  ],
                ),
              ),
            ),

          // Dark Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.5),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

