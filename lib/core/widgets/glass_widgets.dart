import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_theme.dart';
import 'dart:ui';

/// Enhanced Glassmorphic Widgets for TheXL Gym
/// Consistent design system across all Flutter pages

// ============================================
// GLASS CARD
// ============================================

enum GlassCardVariant { defaultCard, strong, subtle }

class GlassCard extends StatelessWidget {
  final Widget child;
  final GlassCardVariant variant;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;
  final VoidCallback? onTap;
  final bool enableHover;

  const GlassCard({
    super.key,
    required this.child,
    this.variant = GlassCardVariant.defaultCard,
    this.padding,
    this.margin,
    this.borderRadius,
    this.onTap,
    this.enableHover = false,
  });

  const GlassCard.strong({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.onTap,
    this.enableHover = false,
  }) : variant = GlassCardVariant.strong;

  const GlassCard.subtle({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.onTap,
    this.enableHover = false,
  }) : variant = GlassCardVariant.subtle;

  @override
  Widget build(BuildContext context) {
    final double opacity = variant == GlassCardVariant.strong
        ? 0.95
        : variant == GlassCardVariant.subtle
            ? 0.7
            : 0.85;

    final double blur = variant == GlassCardVariant.strong
        ? 30
        : variant == GlassCardVariant.subtle
            ? 15
            : 20;

    return Container(
      padding: padding ?? EdgeInsets.all(16.w),
      margin: margin,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.pureWhite.withValues(alpha: opacity),
            AppTheme.pureWhite.withValues(alpha: opacity * 0.85),
          ],
        ),
        borderRadius: BorderRadius.circular(borderRadius ?? AppTheme.radiusLG),
        border: Border.all(
          color: AppTheme.pureWhite.withValues(alpha: 0.6),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.pureBlack.withValues(alpha: 0.12),
            blurRadius: 20.r,
            offset: Offset(0, 4.h),
          ),
          BoxShadow(
            color: AppTheme.pureBlack.withValues(alpha: 0.06),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
          BoxShadow(
            color: AppTheme.pureWhite.withValues(alpha: 0.9),
            blurRadius: 0,
            offset: Offset(0, 1),
            spreadRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius ?? AppTheme.radiusLG),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: onTap != null
              ? InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(borderRadius ?? AppTheme.radiusLG),
                  child: child,
                )
              : child,
        ),
      ),
    );
  }
}

// ============================================
// STAT CARD
// ============================================

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? trend;
  final bool? isPositive;
  final String? trendLabel;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.color = AppTheme.primaryBlue,
    this.trend,
    this.isPositive,
    this.trendLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard.strong(
      onTap: onTap,
      enableHover: onTap != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.darkGray,
                  fontSize: 13.sp,
                ),
              ),
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.15),
                      color.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.15),
                      blurRadius: 12.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: Icon(icon, color: color, size: 22.sp),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            value,
            style: AppTheme.headlineMedium.copyWith(
              fontWeight: FontWeight.w900,
              fontSize: 28.sp,
              color: AppTheme.pureBlack,
            ),
          ),
          if (trend != null) ...[
            SizedBox(height: 8.h),
            Row(
              children: [
                Text(
                  trend!,
                  style: AppTheme.labelMedium.copyWith(
                    color: isPositive == true ? AppTheme.success : AppTheme.error,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.sp,
                  ),
                ),
                if (trendLabel != null) ...[
                  SizedBox(width: 6.w),
                  Text(
                    trendLabel!,
                    style: AppTheme.labelSmall.copyWith(
                      color: AppTheme.darkGray,
                      fontSize: 11.sp,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ============================================
// ACTION CARD
// ============================================

class ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const ActionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.color = AppTheme.primaryBlue,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.all(12.w),
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withValues(alpha: 0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 8.r,
                  offset: Offset(0, 2.h),
                ),
              ],
            ),
            child: Icon(icon, color: AppTheme.pureWhite, size: 20.sp),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              title,
              style: AppTheme.titleSmall.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 13.sp,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================
// ACTIVITY CARD
// ============================================

class ActivityCard extends StatelessWidget {
  final String title;
  final String description;
  final String time;
  final IconData? icon;
  final Color? color;

  const ActivityCard({
    super.key,
    required this.title,
    required this.description,
    required this.time,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard.subtle(
      padding: EdgeInsets.all(14.w),
      child: Row(
        children: [
          if (icon != null)
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: (color ?? AppTheme.primaryBlue).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
              child: Icon(
                icon,
                color: color ?? AppTheme.primaryBlue,
                size: 20.sp,
              ),
            )
          else
            Container(
              width: 8.w,
              height: 8.w,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue,
                shape: BoxShape.circle,
              ),
            ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  description,
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.darkGray,
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: AppTheme.labelSmall.copyWith(
              color: AppTheme.mediumGray,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================
// GLASS BUTTON
// ============================================

enum GlassButtonVariant { primary, secondary, ghost, defaultButton }

class GlassButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final GlassButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = GlassButtonVariant.defaultButton,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  const GlassButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  }) : variant = GlassButtonVariant.primary;

  const GlassButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  }) : variant = GlassButtonVariant.secondary;

  @override
  Widget build(BuildContext context) {
    final isPrimary = variant == GlassButtonVariant.primary;
    final isSecondary = variant == GlassButtonVariant.secondary;

    return Container(
      width: fullWidth ? double.infinity : null,
      height: 48.h,
      decoration: BoxDecoration(
        gradient: isPrimary
            ? AppTheme.primaryGradient
            : null,
        color: isSecondary ? Colors.transparent : (isPrimary ? null : AppTheme.pureWhite.withValues(alpha: 0.7)),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: isSecondary
            ? Border.all(color: AppTheme.primaryBlue, width: 2)
            : null,
        boxShadow: isPrimary
            ? [
                BoxShadow(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.3),
                  blurRadius: 16.r,
                  offset: Offset(0, 4.h),
                ),
              ]
            : [
                BoxShadow(
                  color: AppTheme.pureBlack.withValues(alpha: 0.08),
                  blurRadius: 12.r,
                  offset: Offset(0, 2.h),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 20.w,
                    height: 20.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isPrimary ? AppTheme.pureWhite : AppTheme.primaryBlue,
                      ),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          color: isPrimary
                              ? AppTheme.pureWhite
                              : AppTheme.primaryBlue,
                          size: 20.sp,
                        ),
                        SizedBox(width: 8.w),
                      ],
                      Text(
                        label,
                        style: AppTheme.labelLarge.copyWith(
                          color: isPrimary
                              ? AppTheme.pureWhite
                              : AppTheme.primaryBlue,
                          fontWeight: FontWeight.w700,
                          fontSize: 15.sp,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ============================================
// GLASS TEXT FIELD
// ============================================

class GlassTextField extends StatelessWidget {
  final String? label;
  final String? hintText;
  final TextEditingController? controller;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixIconTap;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? errorText;
  final int? maxLines;
  final ValueChanged<String>? onChanged;

  const GlassTextField({
    super.key,
    this.label,
    this.hintText,
    this.controller,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconTap,
    this.obscureText = false,
    this.keyboardType,
    this.errorText,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTheme.labelLarge.copyWith(
              color: AppTheme.darkGray,
              fontSize: 13.sp,
            ),
          ),
          SizedBox(height: 8.h),
        ],
        Container(
          decoration: BoxDecoration(
            color: AppTheme.pureWhite.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            border: Border.all(
              color: errorText != null
                  ? AppTheme.error
                  : AppTheme.lightGray,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.pureBlack.withValues(alpha: 0.04),
                blurRadius: 8.r,
                offset: Offset(0, 2.h),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            maxLines: maxLines,
            onChanged: onChanged,
            style: AppTheme.bodyMedium.copyWith(fontSize: 14.sp),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: AppTheme.bodyMedium.copyWith(
                color: AppTheme.mediumGray,
                fontSize: 14.sp,
              ),
              prefixIcon: prefixIcon != null
                  ? Icon(prefixIcon, color: AppTheme.darkGray, size: 20.sp)
                  : null,
              suffixIcon: suffixIcon != null
                  ? IconButton(
                      icon: Icon(suffixIcon, color: AppTheme.darkGray, size: 20.sp),
                      onPressed: onSuffixIconTap,
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 14.h,
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          SizedBox(height: 6.h),
          Text(
            errorText!,
            style: AppTheme.labelSmall.copyWith(
              color: AppTheme.error,
              fontSize: 11.sp,
            ),
          ),
        ],
      ],
    );
  }
}

// ============================================
// GLASS BADGE
// ============================================

enum BadgeVariant { success, warning, error, info, defaultBadge }

class GlassBadge extends StatelessWidget {
  final String label;
  final BadgeVariant variant;
  final IconData? icon;

  const GlassBadge({
    super.key,
    required this.label,
    this.variant = BadgeVariant.defaultBadge,
    this.icon,
  });

  const GlassBadge.success({
    super.key,
    required this.label,
    this.icon,
  }) : variant = BadgeVariant.success;

  const GlassBadge.warning({
    super.key,
    required this.label,
    this.icon,
  }) : variant = BadgeVariant.warning;

  const GlassBadge.error({
    super.key,
    required this.label,
    this.icon,
  }) : variant = BadgeVariant.error;

  const GlassBadge.info({
    super.key,
    required this.label,
    this.icon,
  }) : variant = BadgeVariant.info;

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    Color borderColor;

    switch (variant) {
      case BadgeVariant.success:
        backgroundColor = AppTheme.success.withValues(alpha: 0.1);
        textColor = AppTheme.success;
        borderColor = AppTheme.success.withValues(alpha: 0.2);
        break;
      case BadgeVariant.warning:
        backgroundColor = AppTheme.warning.withValues(alpha: 0.1);
        textColor = AppTheme.warning;
        borderColor = AppTheme.warning.withValues(alpha: 0.2);
        break;
      case BadgeVariant.error:
        backgroundColor = AppTheme.error.withValues(alpha: 0.1);
        textColor = AppTheme.error;
        borderColor = AppTheme.error.withValues(alpha: 0.2);
        break;
      case BadgeVariant.info:
        backgroundColor = AppTheme.info.withValues(alpha: 0.1);
        textColor = AppTheme.info;
        borderColor = AppTheme.info.withValues(alpha: 0.2);
        break;
      default:
        backgroundColor = AppTheme.lightGray.withValues(alpha: 0.5);
        textColor = AppTheme.darkGray;
        borderColor = AppTheme.lightGray;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12.sp, color: textColor),
            SizedBox(width: 4.w),
          ],
          Text(
            label,
            style: AppTheme.labelSmall.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: 11.sp,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================
// PAGE SCAFFOLD WITH GRADIENT BACKGROUND
// ============================================

class GlassScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  const GlassScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      extendBodyBehindAppBar: false,
      appBar: appBar,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF000000),
              const Color(0xFF0A0A0A),
              const Color(0xFF000000),
            ],
          ),
        ),
        child: body,
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}

