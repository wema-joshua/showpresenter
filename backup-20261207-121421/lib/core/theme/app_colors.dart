import 'package:flutter/material.dart';

/// Centralized color tokens for the Show design system.
///
/// Light mode follows the brief exactly (blue/orange on white).
/// Dark mode mirrors the same hierarchy on a deep slate base so the two
/// themes feel like the same product, not two different apps.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF2563EB); // Blue
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color primaryLight = Color(0xFF60A5FA);
  static const Color accent = Color(0xFFF97316); // Orange
  static const Color accentDark = Color(0xFFEA580C);
  static const Color accentLight = Color(0xFFFDBA74);

  // Semantic
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFDC2626);
  static const Color info = Color(0xFF0EA5E9);

  // Light surfaces
  static const Color background = Color(0xFFFFFFFF);
  static const Color backgroundSecondary = Color(0xFFF8FAFC);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5E7EB);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);

  // Dark surfaces
  static const Color backgroundDark = Color(0xFF0B1120);
  static const Color backgroundSecondaryDark = Color(0xFF111827);
  static const Color cardDark = Color(0xFF161F2E);
  static const Color borderDark = Color(0xFF263145);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textTertiaryDark = Color(0xFF64748B);

  // Gradients — used sparingly as the app's "signature" glow
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF7C3AED)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, Color(0xFFFB923C)],
  );

  static LinearGradient glassGradient({bool dark = false}) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: dark
        ? [
            Colors.white.withValues(alpha: 0.06),
            Colors.white.withValues(alpha: 0.02),
          ]
        : [
            Colors.white.withValues(alpha: 0.85),
            Colors.white.withValues(alpha: 0.55),
          ],
  );

  /// Confidence-score color ramp used across the AI panel.
  static Color confidenceColor(double confidence) {
    if (confidence >= 0.85) return success;
    if (confidence >= 0.6) return accent;
    return danger;
  }
}
