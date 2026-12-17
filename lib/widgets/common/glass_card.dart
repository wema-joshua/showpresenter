import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_theme.dart';

/// The workhorse container of the whole app: a soft, rounded, faintly
/// translucent surface. Every card, panel, and modal builds on this.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool blur;
  final VoidCallback? onTap;
  final Color? color;
  final Border? border;
  final List<BoxShadow>? shadow;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = AppRadius.lg,
    this.blur = false,
    this.onTap,
    this.color,
    this.border,
    this.shadow,
  });

  @override
  Widget build(BuildContext context) {
    final surface = color ?? context.surfaceColor;
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: surface.withValues(alpha: blur ? 0.72 : 1),
        borderRadius: BorderRadius.circular(radius),
        border: border ?? Border.all(color: context.borderColor, width: 1),
        boxShadow:
            shadow ?? (context.isDark ? AppShadows.softDark : AppShadows.soft),
      ),
      child: child,
    );

    final wrapped = blur
        ? ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: content,
            ),
          )
        : content;

    if (onTap == null) return wrapped;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        hoverColor: surface.withValues(alpha: 0.04),
        child: wrapped,
      ),
    );
  }
}
