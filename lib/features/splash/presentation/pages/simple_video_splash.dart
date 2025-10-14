import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:video_player/video_player.dart';

class SimpleVideoSplash extends StatefulWidget {
  const SimpleVideoSplash({super.key});

  @override
  State<SimpleVideoSplash> createState() => _SimpleVideoSplashState();
}

class _SimpleVideoSplashState extends State<SimpleVideoSplash> with TickerProviderStateMixin {
  late VideoPlayerController _videoController;
  late AnimationController _textAnimationController;
  late AnimationController _glowController;
  late Animation<double> _textScaleAnimation;
  late Animation<double> _glowAnimation;
  bool _isVideoInitialized = false;

  // Fixed video path - using a single reliable video
  final String _videoAsset = 'assets/videos/100538-video-720.mp4';

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    
    // Initialize animation controllers
    _textAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);
    
    // Initialize animations
    _textScaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _textAnimationController,
      curve: Curves.elasticOut,
    ));
    
    _glowAnimation = Tween<double>(
      begin: 0.3,
      end: 0.8,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));
    
    // Start text animation
    _textAnimationController.forward();
    
    // Initialize video controller
    _videoController = VideoPlayerController.asset(_videoAsset);
    _videoController.initialize().then((_) {
      setState(() {
        _isVideoInitialized = true;
      });
      _videoController.setLooping(true);
      _videoController.setVolume(0.0);
      _videoController.play();
    }).catchError((error) {
      debugPrint('Error initializing video: $error');
    });
    
    // Navigate after delay
    Timer(const Duration(seconds: 6), _navigateToLogin);
  }

  void _navigateToLogin() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    Get.offAllNamed('/role-selection');
  }

  @override
  void dispose() {
    _videoController.dispose();
    _textAnimationController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Fallback background color
          Container(
            color: Colors.black,
          ),
          
          // Video background
          if (_isVideoInitialized)
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoController.value.size.width,
                  height: _videoController.value.size.height,
                  child: VideoPlayer(_videoController),
                ),
              ),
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
                  Colors.blue.withValues(alpha: 0.8),
                  Colors.black.withValues(alpha: 0.8),
                ],
              ),
            ),
          ),

          // App name and logo
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated App name with glow effect
                AnimatedBuilder(
                  animation: Listenable.merge([_textScaleAnimation, _glowAnimation]),
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _textScaleAnimation.value,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 20.h),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withValues(alpha: (0.8 * _glowAnimation.value).clamp(0.0, 1.0)),
                              blurRadius: 30 * _glowAnimation.value,
                              spreadRadius: 10 * _glowAnimation.value,
                            ),
                            BoxShadow(
                              color: Colors.white.withValues(alpha: (0.6 * _glowAnimation.value).clamp(0.0, 1.0)),
                              blurRadius: 50 * _glowAnimation.value,
                              spreadRadius: 20 * _glowAnimation.value,
                            ),
                          ],
                        ),
                        child: Text(
                          'TheXL Gym',
                          style: TextStyle(
                            fontSize: 56.sp,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 3,
                            shadows: [
                              Shadow(
                                color: Colors.blue.withValues(alpha: 0.8),
                                blurRadius: 20,
                                offset: const Offset(0, 0),
                              ),
                              Shadow(
                                color: Colors.white.withValues(alpha: 0.5),
                                blurRadius: 30,
                                offset: const Offset(0, 0),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                
                SizedBox(height: 30.h),
                
                // Animated Tagline with glow
                AnimatedBuilder(
                  animation: _glowAnimation,
                  builder: (context, child) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 15.h),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withValues(alpha: (0.4 * _glowAnimation.value).clamp(0.0, 1.0)),
                            blurRadius: 20 * _glowAnimation.value,
                            spreadRadius: 5 * _glowAnimation.value,
                          ),
                        ],
                      ),
                      child: Text(
                        'Fitness is Life',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w300,
                          color: Colors.white.withValues(alpha: 0.9),
                          letterSpacing: 5,
                          shadows: [
                            Shadow(
                              color: Colors.blue.withValues(alpha: 0.6),
                              blurRadius: 15,
                              offset: const Offset(0, 0),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                
                SizedBox(height: 100.h),
                
                // Enhanced Loading indicator with glow
                AnimatedBuilder(
                  animation: _glowAnimation,
                  builder: (context, child) {
                    return Container(
                      width: 60.w,
                      height: 60.h,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: (0.6 * _glowAnimation.value).clamp(0.0, 1.0)),
                            blurRadius: 20 * _glowAnimation.value,
                            spreadRadius: 5 * _glowAnimation.value,
                          ),
                        ],
                      ),
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        strokeWidth: 4.w,
                      ),
                    );
                  },
                ),
                
                SizedBox(height: 30.h),
                
                // Enhanced Loading text with glow
                AnimatedBuilder(
                  animation: _glowAnimation,
                  builder: (context, child) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: (0.3 * _glowAnimation.value).clamp(0.0, 1.0)),
                            blurRadius: 15 * _glowAnimation.value,
                            spreadRadius: 3 * _glowAnimation.value,
                          ),
                        ],
                      ),
                      child: Text(
                        'Loading your fitness journey...',
                        style: TextStyle(
                          fontSize: 18.sp,
                          color: Colors.white.withValues(alpha: 0.8),
                          letterSpacing: 1,
                          shadows: [
                            Shadow(
                              color: Colors.blue.withValues(alpha: 0.5),
                              blurRadius: 10,
                              offset: const Offset(0, 0),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
