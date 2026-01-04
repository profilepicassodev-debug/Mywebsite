import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Premium Neon/Vibrant Theme with Enhanced Typography & Spacing
class NeonTheme {
  // Background Colors - Dark gradients
  static const Color bgDark = Color(0xFF0A0A0A);
  static const Color bgPrimary = Color(0xFF000000);
  static const Color bgCard = Color(0xFF1A1A1A);
  static const Color bgCardLight = Color(0xFF252525);
  static const Color bgCardHover = Color(0xFF2A2A2A);
  
  // Neon Accent Colors
  static const Color neonGreen = Color(0xFFBFFF00); // Lime green
  static const Color neonPink = Color(0xFFFF006E); // Hot pink
  static const Color neonBlue = Color(0xFF00D9FF); // Cyan
  static const Color neonPurple = Color(0xFFB537F2); // Purple
  static const Color neonOrange = Color(0xFFFF6B35); // Orange
  static const Color neonYellow = Color(0xFFFFC700); // Yellow
  static const Color neonRed = Color(0xFFFF0040); // Red
  
  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF0EA5E9);
  
  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textTertiary = Color(0xFF6B7280);
  static const Color textDisabled = Color(0xFF4B5563);
  
  // ============ SPACING SYSTEM ============
  static const double spacingXS = 4.0;
  static const double spacingSM = 8.0;
  static const double spacingMD = 12.0;
  static const double spacingLG = 16.0;
  static const double spacingXL = 20.0;
  static const double spacing2XL = 24.0;
  static const double spacing3XL = 32.0;
  static const double spacing4XL = 40.0;
  static const double spacing5XL = 48.0;
  
  // ============ TYPOGRAPHY SYSTEM ============
  static TextStyle get displayLarge => GoogleFonts.inter(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    height: 1.2,
    color: textPrimary,
  );
  
  static TextStyle get displayMedium => GoogleFonts.inter(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    height: 1.3,
    color: textPrimary,
  );
  
  static TextStyle get displaySmall => GoogleFonts.inter(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    height: 1.3,
    color: textPrimary,
  );
  
  static TextStyle get headlineLarge => GoogleFonts.inter(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.1,
    height: 1.4,
    color: textPrimary,
  );
  
  static TextStyle get headlineMedium => GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.4,
    color: textPrimary,
  );
  
  static TextStyle get headlineSmall => GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.4,
    color: textPrimary,
  );
  
  static TextStyle get titleLarge => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.5,
    color: textPrimary,
  );
  
  static TextStyle get titleMedium => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.5,
    color: textPrimary,
  );
  
  static TextStyle get titleSmall => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    height: 1.5,
    color: textPrimary,
  );
  
  static TextStyle get bodyLarge => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.15,
    height: 1.6,
    color: textPrimary,
  );
  
  static TextStyle get bodyMedium => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.15,
    height: 1.6,
    color: textPrimary,
  );
  
  static TextStyle get bodySmall => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.2,
    height: 1.6,
    color: textSecondary,
  );
  
  static TextStyle get labelLarge => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.5,
    color: textPrimary,
  );
  
  static TextStyle get labelMedium => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    height: 1.5,
    color: textPrimary,
  );
  
  static TextStyle get labelSmall => GoogleFonts.inter(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
    height: 1.5,
    color: textSecondary,
  );
  
  // ============ ANIMATION DURATIONS ============
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationMedium = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
  static const Curve animationCurve = Curves.easeOutCubic;
  
  // ============ DECORATIONS ============
  
  // Premium Card with gradient background and glow
  static BoxDecoration modernCard({
    Color? accentColor,
    bool enableGlow = false,
    double borderRadius = 24.0,
  }) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          bgCard,
          bgCardLight,
        ],
      ),
      borderRadius: BorderRadius.circular(borderRadius),
      border: accentColor != null
          ? Border.all(color: accentColor.withOpacity(0.3), width: 1.5)
          : Border.all(color: Colors.white.withOpacity(0.05), width: 1),
      boxShadow: enableGlow && accentColor != null
          ? [
              BoxShadow(
                color: accentColor.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
            ]
          : [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 0,
                offset: const Offset(0, 2),
              ),
            ],
    );
  }
  
  // Premium Stat Card with animated glow
  static BoxDecoration statCard(
    Color accentColor, {
    bool enableGlow = true,
  }) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          bgCard,
          bgCardLight,
        ],
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: accentColor.withOpacity(0.4),
        width: 1.5,
      ),
      boxShadow: enableGlow
          ? [
              BoxShadow(
                color: accentColor.withOpacity(0.2),
                blurRadius: 15,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
            ]
          : null,
    );
  }
  
  // Pill button (like "At home", "General", etc.)
  static BoxDecoration pillButton({
    required Color color,
    bool isActive = false,
  }) {
    return BoxDecoration(
      color: isActive ? color.withOpacity(0.2) : bgCardLight,
      borderRadius: BorderRadius.circular(100),
      border: Border.all(
        color: isActive ? color.withOpacity(0.5) : Colors.white.withOpacity(0.1),
        width: 1,
      ),
    );
  }
  
  // Icon container with neon background
  static BoxDecoration iconContainer(Color neonColor) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          neonColor.withOpacity(0.2),
          neonColor.withOpacity(0.1),
        ],
      ),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: neonColor.withOpacity(0.3),
        width: 1,
      ),
    );
  }
  
  // Premium Input Decoration
  static InputDecoration inputDecoration({
    required String label,
    String? hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
    Color? borderColor,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      labelStyle: bodyMedium.copyWith(color: textSecondary),
      hintStyle: bodyMedium.copyWith(color: textTertiary),
      filled: true,
      fillColor: bgCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: borderColor ?? Colors.white.withOpacity(0.1),
          width: 1.5,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: borderColor ?? Colors.white.withOpacity(0.1),
          width: 1.5,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: borderColor ?? neonBlue.withOpacity(0.6),
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: error,
          width: 1.5,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacingLG,
        vertical: spacingLG,
      ),
    );
  }
}

