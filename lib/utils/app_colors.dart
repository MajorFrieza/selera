import 'package:flutter/material.dart';

class AppColors {
  // Primary brand — Maroon (headers, nav, primary actions)
  static const Color primary = Color(0xFF8B1538);
  static const Color primaryDark = Color(0xFF6B0F2A);
  static const Color primaryLight = Color(0xFFA82048);

  // Accent — Selera orange (the logo's flame): highlights, badges, quick-add
  static const Color accent = Color(0xFFF26A1B);
  static const Color accentDark = Color(0xFFD4560C);
  static const Color accentLight = Color(0xFFFF8A45);
  static const Color accentSoft = Color(0xFFFFF1E8);

  // Background
  static const Color background = Color(0xFFFAF7F4); // warm off-white
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnAccent = Color(0xFFFFFFFF);

  // Status colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Order status colors
  static const Color statusPending = Color(0xFFFF9800);
  static const Color statusPreparing = Color(0xFF2196F3);
  static const Color statusReady = Color(0xFF4CAF50);
  static const Color statusCompleted = Color(0xFF9E9E9E);
  static const Color statusCancelled = Color(0xFFF44336);

  // Divider / Border
  static const Color divider = Color(0xFFE0E0E0);
  static const Color border = Color(0xFFE0E0E0);

  // Overlay
  static const Color overlay = Color(0x80000000);

  // Popular badge
  static const Color popular = Color(0xFFE8A020);

  // Selera brand gradient: maroon into the flame orange. Used for hero
  // banners, the splash screen and the sign-in side panel.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFFB0233F), accent],
    stops: [0.0, 0.55, 1.0],
  );
}
