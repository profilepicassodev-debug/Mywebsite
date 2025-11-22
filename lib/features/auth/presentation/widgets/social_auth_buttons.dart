import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:thexl_gym_app/core/theme/app_theme.dart';

class SocialAuthButton extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final double height;
  final double iconSize;
  final double borderRadius;
  final bool hasBorder;
  final double borderWidth;
  final double spacing;
  final bool isLoading;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final double elevation;

  const SocialAuthButton({
    Key? key,
    required this.iconPath,
    required this.label,
    required this.onPressed,
    this.backgroundColor = Colors.white,
    this.textColor = const Color(0xFF1A1A1A),
    this.borderColor = const Color(0xFFE8EAED),
    this.height = 48.0,
    this.iconSize = 24.0,
    this.borderRadius = 12.0,
    this.hasBorder = true,
    this.borderWidth = 1.0,
    this.spacing = 12.0,
    this.isLoading = false,
    this.width,
    this.padding,
    this.elevation = 0.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          elevation: elevation,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            side: hasBorder
                ? BorderSide(
                    color: borderColor ?? Colors.transparent,
                    width: borderWidth,
                  )
                : BorderSide.none,
          ),
          padding: padding,
        ),
        child: isLoading
            ? SizedBox(
                width: height * 0.5,
                height: height * 0.5,
                child: CircularProgressIndicator(
                  strokeWidth: 2.0,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    textColor ?? Colors.white,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    iconPath,
                    width: iconSize,
                    height: iconSize,
                  ),
                  if (label.isNotEmpty) SizedBox(width: spacing),
                  if (label.isNotEmpty)
                    Text(
                      label,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14.0,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class SocialAuthButtons extends StatelessWidget {
  final VoidCallback? onGooglePressed;
  final VoidCallback? onApplePressed;
  final VoidCallback? onFacebookPressed;
  final String? googleButtonText;
  final String? appleButtonText;
  final String? facebookButtonText;
  final bool isLoadingGoogle;
  final bool isLoadingApple;
  final bool isLoadingFacebook;
  final double spacing;
  final double buttonHeight;
  final double iconSize;
  final double borderRadius;
  final bool showLabels;
  final bool showIcons;

  const SocialAuthButtons({
    Key? key,
    this.onGooglePressed,
    this.onApplePressed,
    this.onFacebookPressed,
    this.googleButtonText = 'Continue with Google',
    this.appleButtonText = 'Continue with Apple',
    this.facebookButtonText = 'Continue with Facebook',
    this.isLoadingGoogle = false,
    this.isLoadingApple = false,
    this.isLoadingFacebook = false,
    this.spacing = 12.0,
    this.buttonHeight = 48.0,
    this.iconSize = 24.0,
    this.borderRadius = 12.0,
    this.showLabels = true,
    this.showIcons = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final buttons = <Widget>[];

    if (onGooglePressed != null) {
      buttons.add(
        SocialAuthButton(
          iconPath: 'assets/icons/google.svg', // Make sure to add this asset
          label: showLabels ? googleButtonText! : '',
          onPressed: onGooglePressed!,
          height: buttonHeight,
          iconSize: iconSize,
          borderRadius: borderRadius,
          isLoading: isLoadingGoogle,
          backgroundColor: Colors.white,
          textColor: const Color(0xFF1A1A1A),
          borderColor: const Color(0xFFE8EAED),
        ),
      );
    }

    if (onApplePressed != null) {
      if (buttons.isNotEmpty) {
        buttons.add(SizedBox(height: spacing));
      }
      buttons.add(
        SocialAuthButton(
          iconPath: 'assets/icons/apple.svg', // Make sure to add this asset
          label: showLabels ? appleButtonText! : '',
          onPressed: onApplePressed!,
          height: buttonHeight,
          iconSize: iconSize,
          borderRadius: borderRadius,
          isLoading: isLoadingApple,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          borderColor: Colors.black,
        ),
      );
    }

    if (onFacebookPressed != null) {
      if (buttons.isNotEmpty) {
        buttons.add(SizedBox(height: spacing));
      }
      buttons.add(
        SocialAuthButton(
          iconPath: 'assets/icons/facebook.svg', // Make sure to add this asset
          label: showLabels ? facebookButtonText! : '',
          onPressed: onFacebookPressed!,
          height: buttonHeight,
          iconSize: iconSize,
          borderRadius: borderRadius,
          isLoading: isLoadingFacebook,
          backgroundColor: const Color(0xFF1877F2),
          textColor: Colors.white,
          borderColor: const Color(0xFF1877F2),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: buttons,
    );
  }
}

class OrDivider extends StatelessWidget {
  final String text;
  final Color lineColor;
  final Color textColor;
  final double thickness;
  final double spacing;
  final double fontSize;

  const OrDivider({
    Key? key,
    this.text = 'OR',
    this.lineColor = const Color(0xFFE8EAED),
    this.textColor = const Color(0xFF9AA0A6),
    this.thickness = 1.0,
    this.spacing = 12.0,
    this.fontSize = 12.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Divider(
            color: lineColor,
            thickness: thickness,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing),
          child: Text(
            text,
            style: TextStyle(
              color: textColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: lineColor,
            thickness: thickness,
          ),
        ),
      ],
    );
  }
}
