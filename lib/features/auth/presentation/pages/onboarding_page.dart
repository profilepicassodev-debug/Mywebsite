import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/widgets/premium_card.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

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
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    ));
    _slideController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
    // Restart animation for new page
    _slideController.reset();
    _slideController.forward();
  }

  Future<void> _skipOnboarding() async {
    await _navigateAfterOnboarding();
  }

  Future<void> _nextPage() async {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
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
          // PageView with video backgrounds and smooth transitions
          PageView.builder(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            itemCount: _pages.length,
            physics: const BouncingScrollPhysics(),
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
                child: GestureDetector(
                  onTap: _skipOnboarding,
                  child: Text(
                    'SKIP',
                    style: NeonTheme.labelMedium.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: NeonTheme.textSecondary,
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
                  width: 80.w,
                  height: 80.w,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.fitness_center,
                      color: NeonTheme.neonBlue,
                      size: 48.sp,
                    );
                  },
                ),
              ),
            ),
          ),

          // Content Overlay with Premium Card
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
                    NeonTheme.bgPrimary.withOpacity(0.8),
                    NeonTheme.bgPrimary,
                  ],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 120.h, 20.w, 40.h),
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Subtitle
                          Text(
                            _pages[_currentPage].subtitle,
                            textAlign: TextAlign.center,
                            style: NeonTheme.bodyLarge.copyWith(
                              fontSize: 16.sp,
                              color: NeonTheme.textSecondary,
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

                          // Next Button with Animation
                          PremiumCard(
                            padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 18.h),
                            borderRadius: 20,
                            accentColor: _currentPage == _pages.length - 1 
                                ? NeonTheme.neonGreen 
                                : NeonTheme.neonBlue,
                            enableGlow: true,
                            onTap: _nextPage,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _currentPage == _pages.length - 1 ? 'GET STARTED' : 'NEXT',
                                  style: NeonTheme.titleLarge.copyWith(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w900,
                                    color: NeonTheme.textPrimary,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Icon(
                                  _currentPage == _pages.length - 1 
                                      ? Icons.check_circle_rounded 
                                      : Icons.arrow_forward_rounded,
                                  color: NeonTheme.textPrimary,
                                  size: 24.sp,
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicator(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      width: isActive ? 32.w : 8.w,
      height: 8.h,
      decoration: BoxDecoration(
        gradient: isActive
            ? LinearGradient(
                colors: [
                  NeonTheme.neonBlue,
                  NeonTheme.neonBlue.withOpacity(0.7),
                ],
              )
            : null,
        color: isActive ? null : NeonTheme.textSecondary.withOpacity(0.3),
        borderRadius: BorderRadius.circular(4.r),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: NeonTheme.neonBlue.withOpacity(0.5),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
            : null,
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

          // Dark Overlay with Neon Theme Colors
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  NeonTheme.bgPrimary.withOpacity(0.4),
                  NeonTheme.bgPrimary.withOpacity(0.7),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

