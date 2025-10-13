import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'dart:math' as math;
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_logo_enhanced.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late AnimationController _particleController;
  late AnimationController _shimmerController;
  late Animation<double> _shimmerPosition;
  
  final List<Particle> _particles = [];

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    
    // Particle animation
    _particleController = AnimationController(
      duration: const Duration(milliseconds: 10000),
      vsync: this,
    )..repeat();
    
    // Shimmer animation
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat();
    
    _shimmerPosition = Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.linear),
    );
    
    // Initialize particles
    _initParticles();
    
    // Navigate after delay
    Timer(const Duration(milliseconds: 3500), _navigateToLogin);
  }

  void _initParticles() {
    final random = math.Random();
    for (int i = 0; i < 50; i++) {
      _particles.add(
        Particle(
          x: random.nextDouble(),
          y: random.nextDouble(),
          size: random.nextDouble() * 4 + 1,
          speedX: (random.nextDouble() - 0.5) * 0.5,
          speedY: (random.nextDouble() - 0.5) * 0.5,
        ),
      );
    }
  }

  void _navigateToLogin() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    Get.offAllNamed('/role-selection');
  }

  @override
  void dispose() {
    _particleController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.pureBlack,
              AppTheme.softBlack,
              AppTheme.charcoal,
              AppTheme.pureBlack,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Animated Particles Background
            AnimatedBuilder(
              animation: _particleController,
              builder: (context, child) {
                return CustomPaint(
                  size: Size(MediaQuery.of(context).size.width,
                      MediaQuery.of(context).size.height),
                  painter: ParticlePainter(
                    particles: _particles,
                    animation: _particleController.value,
                  ),
                );
              },
            ),

            // Main Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated Logo with Glow
                  const SplashLogo(size: 180.sp),
                  
                  const SizedBox(height: 40.h),
                  
                  // App Name with Shimmer
                  ShaderMask(
                    shaderCallback: (bounds) {
                      return LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: const [
                          AppTheme.primaryBlue,
                          AppTheme.accentBlue,
                          AppTheme.primaryBlue,
                        ],
                        stops: [
                          0.0,
                          _shimmerPosition.value.clamp(0.0, 1.0),
                          1.0,
                        ],
                      ).createShader(bounds);
                    },
                    child: const Text(
                      'TheXL Gym',
                      style: TextStyle(
                        fontSize: 48.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 12.h),
                  
                  // Tagline
                  const Text(
                    'Fitness is Life',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w300,
                      color: AppTheme.accentBlue,
                      letterSpacing: 4,
                    ),
                  ),
                  
                  const SizedBox(height: 80.h),
                  
                  // Animated Loading Indicator
                  SizedBox(
                    width: 50.w,
                    height: 50.h,
                    child: Stack(
                      children: [
                        // Spinning circle
                        AnimatedBuilder(
                          animation: _particleController,
                          builder: (context, child) {
                            return Transform.rotate(
                              angle: _particleController.value * 2 * math.pi,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppTheme.primaryBlue.withOpacity(0.3),
                                    width: 3.w,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        // Pulsing dot
                        Center(
                          child: AnimatedBuilder(
                            animation: _shimmerController,
                            builder: (context, child) {
                              final scale = 1.0 + (math.sin(_shimmerController.value * 2 * math.pi) * 0.3);
                              return Transform.scale(
                                scale: scale,
                                child: Container(
                                  width: 8.w,
                                  height: 8.h,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryBlue,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.primaryBlue.withOpacity(0.6),
                                        blurRadius: 10 * scale,
                                        spreadRadius: 2 * scale,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20.h),
                  
                  // Loading Text
                  AnimatedBuilder(
                    animation: _shimmerController,
                    builder: (context, child) {
                      final dots = '.' * ((_shimmerController.value * 3).toInt() + 1);
                      return Text(
                        'Loading your fitness journey$dots',
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.pureWhite.withOpacity(0.6),
                          letterSpacing: 0.5,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Particle class for background animation
class Particle {
  double x;
  double y;
  final double size;
  final double speedX;
  final double speedY;

  Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speedX,
    required this.speedY,
  });

  void update() {
    x += speedX * 0.001;
    y += speedY * 0.001;
    
    if (x < 0 || x > 1) x = x % 1;
    if (y < 0 || y > 1) y = y % 1;
  }
}

/// Custom painter for particle animation
class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double animation;

  ParticlePainter({required this.particles, required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primaryBlue.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    for (var particle in particles) {
      particle.update();
      canvas.drawCircle(
        Offset(particle.x * size.width, particle.y * size.height),
        particle.size,
        paint..color = AppTheme.primaryBlue.withOpacity(0.1 + (math.sin(animation * 2 * math.pi + particle.x) * 0.2)),
      );
    }

    // Draw connections between nearby particles
    final connectionPaint = Paint()
      ..color = AppTheme.accentBlue.withOpacity(0.1)
      ..strokeWidth = 1;

    for (int i = 0; i < particles.length; i++) {
      for (int j = i + 1; j < particles.length; j++) {
        final p1 = particles[i];
        final p2 = particles[j];
        final distance = math.sqrt(
          math.pow((p1.x - p2.x) * size.width, 2) +
          math.pow((p1.y - p2.y) * size.height, 2),
        );

        if (distance < 100) {
          canvas.drawLine(
            Offset(p1.x * size.width, p1.y * size.height),
            Offset(p2.x * size.width, p2.y * size.height),
            connectionPaint..color = AppTheme.accentBlue.withOpacity((1 - distance / 100) * 0.2),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(ParticlePainter oldDelegate) => true;
}
