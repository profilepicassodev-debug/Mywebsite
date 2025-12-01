import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:video_player/video_player.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/widgets/app_logo_enhanced.dart';

class VideoSplashPage extends StatefulWidget {
  const VideoSplashPage({super.key});

  @override
  State<VideoSplashPage> createState() => _VideoSplashPageState();
}

class _VideoSplashPageState extends State<VideoSplashPage> with TickerProviderStateMixin {
  late AnimationController _shimmerController;
  late Animation<double> _shimmerPosition;
  late AnimationController _fadeInController;
  late Animation<double> _fadeInAnimation;
  late VideoPlayerController _videoController;

  // List of available fitness videos
  final List<String> _videoAssets = [
    'assets/videos/mixkit-two-people-working-out-1318-hd-ready.mp4',
    'assets/videos/mixkit-woman-doing-mountain-climber-exercise-726-hd-ready.mp4',
    'assets/videos/100538-video-720.mp4',
    'assets/videos/100549-video-720.mp4',
    'assets/videos/100551-video-720.mp4',
    'assets/videos/mixkit-52086-video-52086-hd-ready.mp4',
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    
    // Select a random video
    final videoAsset = _videoAssets[DateTime.now().millisecond % _videoAssets.length];
    
    // Initialize video controller
    _videoController = VideoPlayerController.asset(videoAsset)
      ..setLooping(true)
      ..setVolume(0.0)
      ..initialize().then((_) {
        _videoController.play();
        if (mounted) {
          setState(() {});
        }
      });
    
    // Shimmer animation
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat();
    
    _shimmerPosition = Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.linear),
    );
    
    // Fade-in animation for overlay content
    _fadeInController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _fadeInAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeInController, curve: Curves.easeOut),
    );
    
    _fadeInController.forward();
    
    // Navigate after delay
    Timer(const Duration(milliseconds: 4000), _navigateToLogin);
  }

  void _navigateToLogin() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    Get.offAllNamed('/role-selection');
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _fadeInController.dispose();
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      body: Stack(
        children: [
          // Video background
          _videoController.value.isInitialized
              ? SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _videoController.value.size.width,
                      height: _videoController.value.size.height,
                      child: VideoPlayer(_videoController),
                    ),
                  ),
                )
              : Container(
                  color: AppTheme.pureBlack,
                ),

          // Gradient overlay
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primaryBlue.withValues(alpha: 0.85),
                  AppTheme.pureBlack.withValues(alpha: 0.85),
                ],
              ),
            ),
          ),

          // Main Content with fade-in animation
          FadeTransition(
            opacity: _fadeInAnimation,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated Logo with Glow
                  SplashLogo(size: 180.sp),
                  
                  SizedBox(height: 40.h),
                  
                  // App Name with Shimmer
                  ShaderMask(
                    shaderCallback: (bounds) {
                      return LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: const [
                          AppTheme.pureWhite,
                          AppTheme.accentBlue,
                          AppTheme.pureWhite,
                        ],
                        stops: [
                          0.0,
                          _shimmerPosition.value.clamp(0.0, 1.0),
                          1.0,
                        ],
                      ).createShader(bounds);
                    },
                    child: Text(
                      'TheXL Gym',
                      style: TextStyle(
                        fontSize: 48.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 12.h),
                  
                  // Tagline
                  Text(
                    'Fitness is Life',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w300,
                      color: AppTheme.pureWhite,
                      letterSpacing: 4,
                    ),
                  ),
                  
                  SizedBox(height: 80.h),
                  
                  // Animated Loading Indicator
                  SizedBox(
                    width: 50.w,
                    height: 50.h,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.pureWhite),
                      strokeWidth: 3.w,
                    ),
                  ),
                  
                  SizedBox(height: 20.h),
                  
                  // Loading Text
                  AnimatedBuilder(
                    animation: _shimmerController,
                    builder: (context, child) {
                      final dots = '.' * ((_shimmerController.value * 3).toInt() + 1);
                      return Text(
                        'Loading your fitness journey$dots',
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.pureWhite.withValues(alpha: 0.8),
                          letterSpacing: 0.5,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
