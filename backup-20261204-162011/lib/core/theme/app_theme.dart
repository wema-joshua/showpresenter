import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

/// Shared radius scale — 16px is the workhorse per brief, with a couple
/// of siblings for chips/pills and full-round controls.
class AppRadius {
  AppRadius._();
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;
}

class AppShadows {
  AppShadows._();

  static List<BoxShadow> soft = [
    BoxShadow(
      color: const Color(0xFF0F172A).withValues(alpha: 0.06),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> softDark = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.35),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> glow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.28),
      blurRadius: 20,
      offset: const Offset(0, 6),
    ),
  ];
}

class AppTheme {
  AppTheme._();

  static ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.backgroundSecondary,
    fontFamily: AppTextStyles.body().fontFamily,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.card,
      error: AppColors.danger,
    ),
    dividerColor: AppColors.border,
    cardColor: AppColors.card,
    splashFactory: InkRipple.splashFactory,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    textTheme: TextTheme(
      displayLarge: AppTextStyles.displayLg(),
      displayMedium: AppTextStyles.displayMd(),
      headlineSmall: AppTextStyles.heading(),
      titleMedium: AppTextStyles.subheading(),
      bodyLarge: AppTextStyles.bodyLg(),
      bodyMedium: AppTextStyles.body(),
      labelLarge: AppTextStyles.button(color: AppColors.textPrimary),
      bodySmall: AppTextStyles.caption(),
    ),
    iconTheme: const IconThemeData(color: AppColors.textSecondary, size: 20),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.textPrimary,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      textStyle: AppTextStyles.caption(color: Colors.white),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(AppColors.border),
      radius: const Radius.circular(AppRadius.pill),
      thickness: WidgetStateProperty.all(6),
    ),
  );

  static ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.backgroundDark,
    fontFamily: AppTextStyles.body().fontFamily,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primaryLight,
      secondary: AppColors.accent,
      surface: AppColors.cardDark,
      error: AppColors.danger,
    ),
    dividerColor: AppColors.borderDark,
    cardColor: AppColors.cardDark,
    splashFactory: InkRipple.splashFactory,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    textTheme: TextTheme(
      displayLarge: AppTextStyles.displayLg(color: AppColors.textPrimaryDark),
      displayMedium: AppTextStyles.displayMd(color: AppColors.textPrimaryDark),
      headlineSmall: AppTextStyles.heading(color: AppColors.textPrimaryDark),
      titleMedium: AppTextStyles.subheading(color: AppColors.textPrimaryDark),
      bodyLarge: AppTextStyles.bodyLg(color: AppColors.textPrimaryDark),
      bodyMedium: AppTextStyles.body(color: AppColors.textSecondaryDark),
      labelLarge: AppTextStyles.button(color: AppColors.textPrimaryDark),
      bodySmall: AppTextStyles.caption(color: AppColors.textTertiaryDark),
    ),
    iconTheme: const IconThemeData(
      color: AppColors.textSecondaryDark,
      size: 20,
    ),
  );
}
