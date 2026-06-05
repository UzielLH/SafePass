import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography tokens — Inter family.
/// Headings 600 weight, body 400, labels 500.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _base({
    required double size,
    required FontWeight weight,
    Color color = AppColors.textDark,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  // Headings (600)
  static TextStyle h1 = _base(size: 28, weight: FontWeight.w600, height: 1.2);
  static TextStyle h2 = _base(size: 22, weight: FontWeight.w600, height: 1.25);
  static TextStyle h3 = _base(size: 20, weight: FontWeight.w600, height: 1.3);
  static TextStyle h4 = _base(size: 18, weight: FontWeight.w600, height: 1.3);

  // Body (400)
  static TextStyle bodyLg = _base(size: 16, weight: FontWeight.w400, height: 1.5);
  static TextStyle bodyMd = _base(size: 14, weight: FontWeight.w400, height: 1.5);
  static TextStyle bodySm = _base(size: 12, weight: FontWeight.w400, height: 1.45);

  // Labels (500)
  static TextStyle labelLg = _base(size: 16, weight: FontWeight.w500, height: 1.4);
  static TextStyle labelMd = _base(size: 14, weight: FontWeight.w500, height: 1.4);
  static TextStyle labelSm = _base(size: 12, weight: FontWeight.w500, height: 1.4);

  // Special
  static TextStyle button = _base(size: 16, weight: FontWeight.w600, letterSpacing: 0.2);
  static TextStyle statNumber = _base(size: 24, weight: FontWeight.w600, color: AppColors.primaryDark);
  static TextStyle mono = GoogleFonts.jetBrainsMono(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.neutralGray2,
  );

  // Subtitle helper
  static TextStyle subtitle({double size = 14}) =>
      _base(size: size, weight: FontWeight.w400, color: AppColors.neutralGray2);
}
