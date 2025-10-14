import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_theme.dart';
import '../animations/app_animations.dart';

/// Enhanced TheXL Gym Logo with Animated Fallback
class AppLogoEnhanced extends StatelessWidget {
  final double size;
  final bool animate;
  final bool showBackground;
  final Color? backgroundColor;

  const AppLogoEnhanced({
    super.key,
    this.size = 80,
    this.animate = true,
    this.showBackground = true,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    Widget logo = Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        // Beautiful animated fallback logo
        return _AnimatedFallbackLogo(size: size);
      },
    );

    if (showBackground) {
      logo = Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.15),
        decoration: BoxDecoration(
          color: backgroundColor ?? AppTheme.pureWhite,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryBlue.withValues(alpha: 0.3),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: logo,
      );
    }

    if (animate) {
      return ScaleInAnimation(
        duration: const Duration(milliseconds: 1000),
        curve: Curves.elasticOut,
        child: RotateAnimation(
          duration: const Duration(milliseconds: 1500),
          angle: math.pi * 2,
          child: logo,
        ),
      );
    }

    return logo;
  }
}

/// Animated Fallback Logo (TheXL Gym branding)
class _AnimatedFallbackLogo extends StatefulWidget {
  final double size;

  const _AnimatedFallbackLogo({required this.size});

  @override
  State<_AnimatedFallbackLogo> createState() => __AnimatedFallbackLogoState();
}

class __AnimatedFallbackLogoState extends State<_AnimatedFallbackLogo>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _TheXLLogoPainter(
            animationValue: _controller.value,
          ),
        );
      },
    );
  }
}

/// Custom Painter for TheXL Gym Logo Fallback
class _TheXLLogoPainter extends CustomPainter {
  final double animationValue;

  _TheXLLogoPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Animated gradient circle
    final paint = Paint()
      ..shader = SweepGradient(
        startAngle: animationValue * 2 * math.pi,
        colors: [
          AppTheme.primaryBlue,
          AppTheme.accentBlue,
          AppTheme.darkBlue,
          AppTheme.primaryBlue,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(center, radius * 0.8, paint);

    // Dumbbell/fitness icon
    final iconPaint = Paint()
      ..color = AppTheme.primaryBlue
      ..style = PaintingStyle.fill;

    // Left weight
    canvas.drawCircle(
      Offset(center.dx - radius * 0.4, center.dy),
      radius * 0.15,
      iconPaint,
    );

    // Right weight
    canvas.drawCircle(
      Offset(center.dx + radius * 0.4, center.dy),
      radius * 0.15,
      iconPaint,
    );

    // Bar
    canvas.drawRect(
      Rect.fromCenter(
        center: center,
        width: radius * 0.8,
        height: radius * 0.1,
      ),
      iconPaint,
    );

    // "XL" Text
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'XL',
        style: TextStyle(
          color: AppTheme.primaryBlue,
          fontSize: size.width * 0.25,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy + radius * 0.35,
      ),
    );
  }

  @override
  bool shouldRepaint(_TheXLLogoPainter oldDelegate) => true;
}

/// Animated Logo for Splash Screen (Extra Special)
class SplashLogo extends StatefulWidget {
  final double size;

  const SplashLogo({super.key, this.size = 180});

  @override
  State<SplashLogo> createState() => _SplashLogoState();
}

class _SplashLogoState extends State<SplashLogo>
    with TickerProviderStateMixin {
  late AnimationController _rotateController;
  late AnimationController _scaleController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    _rotateController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..forward();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..forward();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _rotateController.dispose();
    _scaleController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _rotateController,
        _scaleController,
        _pulseController,
      ]),
      builder: (context, child) {
        final scale = Curves.elasticOut.transform(_scaleController.value);
        final rotate = _rotateController.value * 2 * math.pi;
        final pulse = 1.0 + (_pulseController.value * 0.1);

        return Transform.scale(
          scale: scale * pulse,
          child: Transform.rotate(
            angle: rotate,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.pureWhite,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.5),
                    blurRadius: 60 * pulse,
                    spreadRadius: 10 * pulse,
                  ),
                  BoxShadow(
                    color: AppTheme.accentBlue.withValues(alpha: 0.3),
                    blurRadius: 100 * pulse,
                    spreadRadius: 20 * pulse,
                  ),
                ],
              ),
              padding: EdgeInsets.all(widget.size * 0.15),
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return _AnimatedFallbackLogo(size: widget.size * 0.7);
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

