import 'package:flutter/material.dart';

/// SafePass brand palette - single source of truth.
/// Do NOT hardcode colors elsewhere.
class AppColors {
  AppColors._();

  // Primary
  static const Color primaryDark = Color(0xFF225378);
  static const Color primaryMid = Color(0xFF1695A3);
  static const Color primaryLight = Color(0xFFACF0F2);

  // Surfaces
  static const Color surfaceGreen = Color(0xFFF3FFE2);
  static const Color white = Color(0xFFFFFFFF);

  // Neutrals
  static const Color neutralGray1 = Color(0xFFF5F6F7); // page bg
  static const Color neutralGray2 = Color(0xFF8E9AAB); // subtitles
  static const Color border = Color(0xFFE5E7EB);

  // Accent / status
  static const Color accentOrange = Color(0xFFEB7F00);
  static const Color dangerRed = Color(0xFFD94141);
  static const Color dangerSurface = Color(0xFFFFF0F0); // light red tint
  static const Color successDot = Color(0xFF4ADE80);

  // Text
  static const Color textDark = Color(0xFF1A2533);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // WhatsApp brand (only exception, justified by platform recognition)
  static const Color whatsapp = Color(0xFF25D366);
}
