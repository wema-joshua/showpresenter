import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Type scale for Show. Inter across the board, per brief, with a
/// deliberate weight/size ramp so hierarchy reads at a glance in a
/// dense desktop workspace.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _base({
    required double size,
    required FontWeight weight,
    Color color = AppColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle displayLg({Color color = AppColors.textPrimary}) =>
      _base(size: 34, weight: FontWeight.w700, color: color, height: 1.15, letterSpacing: -0.6);

  static TextStyle displayMd({Color color = AppColors.textPrimary}) =>
      _base(size: 26, weight: FontWeight.w700, color: color, height: 1.2, letterSpacing: -0.4);

  static TextStyle heading({Color color = AppColors.textPrimary}) =>
      _base(size: 20, weight: FontWeight.w600, color: color, height: 1.3, letterSpacing: -0.2);

  static TextStyle subheading({Color color = AppColors.textPrimary}) =>
      _base(size: 16, weight: FontWeight.w600, color: color, height: 1.4);

  static TextStyle bodyLg({Color color = AppColors.textPrimary}) =>
      _base(size: 15, weight: FontWeight.w400, color: color, height: 1.5);

  static TextStyle body({Color color = AppColors.textSecondary}) =>
      _base(size: 13.5, weight: FontWeight.w400, color: color, height: 1.5);

  static TextStyle bodyMedium({Color color = AppColors.textPrimary}) =>
      _base(size: 13.5, weight: FontWeight.w500, color: color, height: 1.4);

  static TextStyle caption({Color color = AppColors.textTertiary}) =>
      _base(size: 12, weight: FontWeight.w500, color: color, height: 1.3);

  static TextStyle overline({Color color = AppColors.textTertiary}) =>
      _base(size: 11, weight: FontWeight.w600, color: color, height: 1.2, letterSpacing: 0.8);

  static TextStyle button({Color color = Colors.white}) =>
      _base(size: 14, weight: FontWeight.w600, color: color, height: 1.0);

  /// Monospace-flavored numerals for confidence scores / timers — Inter's
  /// tabular figures keep digits from jittering as they update.
  static TextStyle mono({double size = 13, Color color = AppColors.textPrimary}) =>
      GoogleFonts.jetBrainsMono(fontSize: size, fontWeight: FontWeight.w600, color: color);
}
