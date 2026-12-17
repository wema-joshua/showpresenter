import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/extensions/formatting_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';

class ViewerToolbar extends StatelessWidget {
  final int currentSlide;
  final int totalSlides;
  final double zoom;
  final bool presenterMode;
  final bool aiMode;
  final bool notesVisible;
  final bool annotationsEnabled;
  final Duration elapsed;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onFitWidth;
  final VoidCallback onFullscreen;
  final ValueChanged<bool> onPresenterMode;
  final ValueChanged<bool> onAiMode;
  final ValueChanged<bool> onNotes;
  final ValueChanged<bool> onAnnotations;

  const ViewerToolbar({
    super.key,
    required this.currentSlide,
    required this.totalSlides,
    required this.zoom,
    required this.presenterMode,
    required this.aiMode,
    required this.notesVisible,
    required this.annotationsEnabled,
    required this.elapsed,
    required this.onPrevious,
    required this.onNext,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onFitWidth,
    required this.onFullscreen,
    required this.onPresenterMode,
    required this.onAiMode,
    required this.onNotes,
    required this.onAnnotations,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        children: [
          _iconBtn(
            context,
            LucideIcons.chevronLeft,
            onPrevious,
            tooltip: 'Previous',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '$currentSlide / $totalSlides',
              style: AppTextStyles.mono(color: context.textPrimaryColor),
            ),
          ),
          _iconBtn(context, LucideIcons.chevronRight, onNext, tooltip: 'Next'),
          _divider(context),
          _iconBtn(
            context,
            LucideIcons.zoomOut,
            onZoomOut,
            tooltip: 'Zoom Out',
          ),
          SizedBox(
            width: 44,
            child: Text(
              '${(zoom * 100).round()}%',
              textAlign: TextAlign.center,
              style: AppTextStyles.caption(color: context.textSecondaryColor),
            ),
          ),
          _iconBtn(context, LucideIcons.zoomIn, onZoomIn, tooltip: 'Zoom In'),
          _iconBtn(
            context,
            LucideIcons.scanLine,
            onFitWidth,
            tooltip: 'Fit Width',
          ),
          _divider(context),
          _toggleBtn(
            context,
            LucideIcons.monitor,
            presenterMode,
            () => onPresenterMode(!presenterMode),
            tooltip: 'Presenter Mode',
          ),
          _toggleBtn(
            context,
            LucideIcons.sparkles,
            aiMode,
            () => onAiMode(!aiMode),
            tooltip: 'AI Mode',
            activeColor: AppColors.accent,
          ),
          _toggleBtn(
            context,
            LucideIcons.stickyNote,
            notesVisible,
            () => onNotes(!notesVisible),
            tooltip: 'Notes',
          ),
          _toggleBtn(
            context,
            LucideIcons.pencil,
            annotationsEnabled,
            () => onAnnotations(!annotationsEnabled),
            tooltip: 'Annotations',
          ),
          _divider(context),
          Icon(LucideIcons.timer, size: 15, color: context.textTertiaryColor),
          const SizedBox(width: 6),
          Text(
            elapsed.toTimerLabel(),
            style: AppTextStyles.mono(color: context.textSecondaryColor),
          ),
          const Spacer(),
          _iconBtn(
            context,
            LucideIcons.maximize,
            onFullscreen,
            tooltip: 'Fullscreen',
          ),
        ],
      ),
    );
  }

  Widget _divider(BuildContext context) => Container(
    width: 1,
    height: 24,
    margin: const EdgeInsets.symmetric(horizontal: 8),
    color: context.borderColor,
  );

  Widget _iconBtn(
    BuildContext context,
    IconData icon,
    VoidCallback onTap, {
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Icon(icon, size: 17, color: context.textSecondaryColor),
          ),
        ),
      ),
    );
  }

  Widget _toggleBtn(
    BuildContext context,
    IconData icon,
    bool active,
    VoidCallback onTap, {
    required String tooltip,
    Color? activeColor,
  }) {
    final color = active
        ? (activeColor ?? AppColors.primary)
        : context.textSecondaryColor;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? color.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Icon(icon, size: 17, color: color),
          ),
        ),
      ),
    );
  }
}
