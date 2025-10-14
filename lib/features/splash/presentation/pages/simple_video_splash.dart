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
                // App name - clean and simple
                AnimatedBuilder(
                  animation: _textScaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _textScaleAnimation.value,
                      child: Text(
                        'TheXL Gym',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 48.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                    );
                  },
                ),
                
                SizedBox(height: 30.h),
                
                // Tagline - clean and simple
                Text(
                  'Fitness is Life',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w300,
                    color: Colors.white.withValues(alpha: 0.9),
                    letterSpacing: 4,
                  ),
                ),
                
                SizedBox(height: 100.h),
                
                // Loading indicator - clean and simple
                Container(
                  width: 60.w,
                  height: 60.h,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeWidth: 4.w,
                  ),
                ),
                
                SizedBox(height: 30.h),
                
                // Loading text - clean and simple
                Text(
                  'Loading your fitness journey...',
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: Colors.white.withValues(alpha: 0.8),
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
