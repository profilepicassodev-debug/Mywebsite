import 'package:flutter/material.dart';

/// Modern Black Theme for TheXL Gym
/// Trendy, flat design with vibrant accents
class ModernTheme {
  // Background Colors
  static const Color bgPrimary = Color(0xFF000000);
  static const Color bgSecondary = Color(0xFF0A0A0A);
  static const Color bgCard = Color(0xFF1A1A1A);
  static const Color bgCardHover = Color(0xFF222222);
  
  // Accent Colors - Vibrant and Modern
  static const Color accentBlue = Color(0xFF0EA5E9); // Sky blue
  static const Color accentPurple = Color(0xFFA855F7); // Purple
  static const Color accentGreen = Color(0xFF10B981); // Emerald
  static const Color accentYellow = Color(0xFFFBBF24); // Amber
  static const Color accentRed = Color(0xFFEF4444); // Red
  static const Color accentPink = Color(0xFFEC4899); // Pink
  static const Color accentOrange = Color(0xFFF97316); // Orange
  
  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA1A1AA); // Gray-400
  static const Color textTertiary = Color(0xFF71717A); // Gray-500
  
  // Border Colors
  static const Color borderPrimary = Color(0xFF27272A); // Gray-800
  static const Color borderAccent = Color(0xFF3F3F46); // Gray-700
  
  // Status Colors
  static const Color statusSuccess = Color(0xFF10B981);
  static const Color statusWarning = Color(0xFFFBBF24);
  static const Color statusError = Color(0xFFEF4444);
  static const Color statusInfo = Color(0xFF0EA5E9);
  
  // Card Decoration
  static BoxDecoration cardDecoration({Color? borderColor}) {
    return BoxDecoration(
      color: bgCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: borderColor ?? borderPrimary,
        width: 1,
      ),
    );
  }
  
  // Stat Card Decoration with Accent
  static BoxDecoration statCardDecoration(Color accentColor) {
    return BoxDecoration(
      color: bgCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: accentColor.withOpacity(0.3),
        width: 1,
      ),
    );
  }
  
  // Button Decoration
  static BoxDecoration buttonDecoration(Color color) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
    );
  }
  
  // Icon Container Decoration
  static BoxDecoration iconContainerDecoration(Color color) {
    return BoxDecoration(
      color: color.withOpacity(0.15),
      borderRadius: BorderRadius.circular(12),
    );
  }
}

