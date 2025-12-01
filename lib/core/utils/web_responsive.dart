import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// Utility class for web-specific responsive design
class WebResponsive {
  /// Check if running on web
  static bool get isWeb => kIsWeb;

  /// Check if current screen is desktop size
  static bool isDesktop(BuildContext context) {
    if (!kIsWeb) return false;
    return MediaQuery.of(context).size.width >= 1024;
  }

  /// Check if current screen is tablet size
  static bool isTablet(BuildContext context) {
    if (!kIsWeb) return false;
    final width = MediaQuery.of(context).size.width;
    return width >= 768 && width < 1024;
  }

  /// Check if current screen is mobile size
  static bool isMobile(BuildContext context) {
    if (!kIsWeb) return true;
    return MediaQuery.of(context).size.width < 768;
  }

  /// Get responsive column count based on screen size
  static int getColumnCount(BuildContext context) {
    if (isDesktop(context)) return 4;
    if (isTablet(context)) return 2;
    return 1;
  }

  /// Get responsive grid cross axis count
  static int getGridCrossAxisCount(BuildContext context) {
    if (isDesktop(context)) return 4;
    if (isTablet(context)) return 3;
    return 2;
  }

  /// Get responsive padding
  static EdgeInsets getPadding(BuildContext context) {
    if (isDesktop(context)) {
      return const EdgeInsets.symmetric(horizontal: 48, vertical: 24);
    }
    if (isTablet(context)) {
      return const EdgeInsets.symmetric(horizontal: 32, vertical: 20);
    }
    return const EdgeInsets.symmetric(horizontal: 16, vertical: 16);
  }

  /// Get responsive max width for content
  static double getMaxContentWidth(BuildContext context) {
    if (isDesktop(context)) return 1400;
    if (isTablet(context)) return 1024;
    return double.infinity;
  }

  /// Get responsive font scale
  static double getFontScale(BuildContext context) {
    if (isDesktop(context)) return 1.1;
    if (isTablet(context)) return 1.0;
    return 1.0;
  }

  /// Get responsive spacing
  static double getSpacing(BuildContext context) {
    if (isDesktop(context)) return 24;
    if (isTablet(context)) return 20;
    return 16;
  }

  /// Check if should show sidebar navigation
  static bool shouldShowSidebar(BuildContext context) {
    return isDesktop(context);
  }

  /// Check if should show bottom navigation
  static bool shouldShowBottomNav(BuildContext context) {
    return !isDesktop(context);
  }

  /// Get responsive card width
  static double? getCardWidth(BuildContext context) {
    if (isDesktop(context)) return 300;
    if (isTablet(context)) return 250;
    return null; // Full width on mobile
  }

  /// Get responsive dialog width
  static double getDialogWidth(BuildContext context) {
    if (isDesktop(context)) return 600;
    if (isTablet(context)) return 500;
    return MediaQuery.of(context).size.width * 0.9;
  }

  /// Get responsive list item height
  static double getListItemHeight(BuildContext context) {
    if (isDesktop(context)) return 80;
    if (isTablet(context)) return 70;
    return 60;
  }

  /// Get breakpoint width
  static double getBreakpoint(BuildContext context, {
    double mobile = 0,
    double tablet = 768,
    double desktop = 1024,
  }) {
    final width = MediaQuery.of(context).size.width;
    if (width >= desktop) return desktop;
    if (width >= tablet) return tablet;
    return mobile;
  }
}

/// Extension for responsive BuildContext
extension ResponsiveExtension on BuildContext {
  bool get isDesktop => WebResponsive.isDesktop(this);
  bool get isTablet => WebResponsive.isTablet(this);
  bool get isMobile => WebResponsive.isMobile(this);
  bool get isWeb => WebResponsive.isWeb;
  
  int get columnCount => WebResponsive.getColumnCount(this);
  int get gridCrossAxisCount => WebResponsive.getGridCrossAxisCount(this);
  EdgeInsets get responsivePadding => WebResponsive.getPadding(this);
  double get maxContentWidth => WebResponsive.getMaxContentWidth(this);
  double get fontScale => WebResponsive.getFontScale(this);
  double get spacing => WebResponsive.getSpacing(this);
  bool get showSidebar => WebResponsive.shouldShowSidebar(this);
  bool get showBottomNav => WebResponsive.shouldShowBottomNav(this);
}

