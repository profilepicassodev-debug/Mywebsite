import 'package:flutter/material.dart';

/// Reusable TheXL Gym Logo Widget
class AppLogo extends StatelessWidget {
  final double? width;
  final double? height;
  final BoxFit fit;
  final Color? backgroundColor;
  final bool showBackground;
  
  const AppLogo({
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.backgroundColor,
    this.showBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    final logoWidget = Image.asset(
      'assets/images/logo.png',
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        // Fallback to icon if image not found
        return Icon(
          Icons.fitness_center_rounded,
          size: height ?? width ?? 40,
          color: Colors.blue,
        );
      },
    );

    if (showBackground) {
      return Container(
        width: width,
        height: height,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.white,
          shape: BoxShape.circle,
        ),
        child: logoWidget,
      );
    }

    return logoWidget;
  }
}

/// Circular Logo with Background
class CircularAppLogo extends StatelessWidget {
  final double size;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  
  const CircularAppLogo({
    super.key,
    this.size = 80,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        shape: BoxShape.circle,
        border: borderWidth > 0 && borderColor != null
            ? Border.all(color: borderColor!, width: borderWidth)
            : null,
      ),
      padding: EdgeInsets.all(size * 0.15),
      child: AppLogo(
        width: size * 0.7,
        height: size * 0.7,
      ),
    );
  }
}

