import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:video_player/video_player.dart';
import '../../../../core/theme/app_theme.dart';

class SimpleVideoSplash extends StatefulWidget {
  const SimpleVideoSplash({super.key});

  @override
  State<SimpleVideoSplash> createState() => _SimpleVideoSplashState();
}

class _SimpleVideoSplashState extends State<SimpleVideoSplash> {
  late VideoPlayerController _videoController;
  bool _isVideoInitialized = false;

  // Fixed video path - using a single reliable video
  final String _videoAsset = 'assets/videos/100538-video-720.mp4';

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    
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
    Timer(const Duration(seconds: 4), _navigateToLogin);
  }

  void _navigateToLogin() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    Get.offAllNamed('/role-selection');
  }

  @override
  void dispose() {
    _videoController.dispose();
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
                  Colors.blue.withOpacity(0.8),
                  Colors.black.withOpacity(0.8),
                ],
              ),
            ),
          ),

          // App name and logo
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo container with glow effect
                Container(
                  width: 180.w,
                  height: 180.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.5),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      Icons.fitness_center,
                      size: 80.sp,
                      color: Colors.blue,
                    ),
                  ),
                ),
                
                SizedBox(height: 40.h),
                
                // App name
                Text(
                  'TheXL Gym',
                  style: TextStyle(
                    fontSize: 48.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                
                SizedBox(height: 16.h),
                
                // Tagline
                Text(
                  'Fitness is Life',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w300,
                    color: Colors.white.withOpacity(0.8),
                    letterSpacing: 4,
                  ),
                ),
                
                SizedBox(height: 80.h),
                
                // Loading indicator
                SizedBox(
                  width: 50.w,
                  height: 50.h,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeWidth: 3.w,
                  ),
                ),
                
                SizedBox(height: 20.h),
                
                // Loading text
                Text(
                  'Loading your fitness journey...',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.white.withOpacity(0.8),
                    letterSpacing: 0.5,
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
