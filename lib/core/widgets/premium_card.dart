import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/neon_theme.dart';

/// Premium Animated Card with proper text fitting and spacing
class PremiumCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final double? width;
  final double? height;
  final Color? accentColor;
  final bool enableGlow;
  final bool enableAnimation;
  final double borderRadius;
  final BoxShadow? customShadow;

  const PremiumCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.accentColor,
    this.enableGlow = false,
    this.enableAnimation = true,
    this.borderRadius = 24.0,
    this.customShadow,
  });

  @override
  State<PremiumCard> createState() => _PremiumCardState();
}

class _PremiumCardState extends State<PremiumCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: NeonTheme.animationMedium,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(
        parent: _controller,
        curve: NeonTheme.animationCurve,
      ),
    );
    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onTap != null && widget.enableAnimation) {
      setState(() => _isPressed = true);
      _controller.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onTap != null && widget.enableAnimation) {
      setState(() => _isPressed = false);
      _controller.reverse();
      widget.onTap?.call();
    }
  }

  void _handleTapCancel() {
    if (widget.onTap != null && widget.enableAnimation) {
      setState(() => _isPressed = false);
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return GestureDetector(
          onTapDown: widget.onTap != null ? _handleTapDown : null,
          onTapUp: widget.onTap != null ? _handleTapUp : null,
          onTapCancel: widget.onTap != null ? _handleTapCancel : null,
          child: Transform.scale(
            scale: widget.enableAnimation ? _scaleAnimation.value : 1.0,
            child: Container(
              width: widget.width,
              height: widget.height,
              margin: widget.margin ?? EdgeInsets.zero,
              padding: widget.padding ??
                  const EdgeInsets.all(NeonTheme.spacing2XL),
              decoration: NeonTheme.modernCard(
                accentColor: widget.accentColor,
                enableGlow: widget.enableGlow && _glowAnimation.value > 0.5,
                borderRadius: widget.borderRadius,
              ),
              child: widget.child,
            ),
          ),
        );
      },
    );
  }
}

/// Premium Stat Card with large number display
class PremiumStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;
  final String? subtitle;

  const PremiumStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.accentColor,
    this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      onTap: onTap,
      accentColor: accentColor,
      enableGlow: true,
      padding: const EdgeInsets.all(NeonTheme.spacing2XL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: NeonTheme.iconContainer(accentColor),
                child: Icon(
                  icon,
                  color: accentColor,
                  size: 24.sp,
                ),
              ),
              if (subtitle != null)
                Flexible(
                  child: Text(
                    subtitle!,
                    style: NeonTheme.labelSmall.copyWith(
                      fontSize: 11.sp,
                      color: NeonTheme.textTertiary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
          SizedBox(height: 16.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: NeonTheme.displayMedium.copyWith(
                color: accentColor,
                fontSize: 28.sp,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            title,
            style: NeonTheme.bodyMedium.copyWith(
              fontSize: 13.sp,
              color: NeonTheme.textSecondary,
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Premium List Card with proper text fitting
class PremiumListCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? trailing;
  final IconData? leadingIcon;
  final Color? accentColor;
  final VoidCallback? onTap;
  final Widget? customTrailing;
  final EdgeInsets? padding;

  const PremiumListCard({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.leadingIcon,
    this.accentColor,
    this.onTap,
    this.customTrailing,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      onTap: onTap,
      accentColor: accentColor,
      padding: padding ?? const EdgeInsets.all(NeonTheme.spacingLG),
      child: Row(
        children: [
          if (leadingIcon != null) ...[
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: NeonTheme.iconContainer(
                accentColor ?? NeonTheme.neonBlue,
              ),
              child: Icon(
                leadingIcon,
                color: accentColor ?? NeonTheme.neonBlue,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 12.w),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: NeonTheme.titleMedium.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    subtitle!,
                    style: NeonTheme.bodySmall.copyWith(
                      fontSize: 12.sp,
                      height: 1.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (customTrailing != null)
            customTrailing!
          else if (trailing != null) ...[
            SizedBox(width: 8.w),
            Flexible(
              child: Text(
                trailing!,
                style: NeonTheme.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  color: accentColor ?? NeonTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
              ),
            ),
          ],
          if (onTap != null) ...[
            SizedBox(width: 8.w),
            Icon(
              Icons.chevron_right_rounded,
              color: NeonTheme.textTertiary,
              size: 18.sp,
            ),
          ],
        ],
      ),
    );
  }
}

/// Premium Section Header
class PremiumSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  final EdgeInsets? padding;

  const PremiumSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ??
          EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 12.h,
          ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: NeonTheme.headlineMedium.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    subtitle!,
                    style: NeonTheme.bodySmall.copyWith(
                      fontSize: 12.sp,
                      height: 1.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

