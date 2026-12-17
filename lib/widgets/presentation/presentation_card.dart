import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/extensions/formatting_extensions.dart';
import '../../core/models/presentation_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../common/app_dialog.dart';
import '../common/app_menu.dart';
import '../common/glass_card.dart';

class PresentationCard extends StatefulWidget {
  final PresentationModel presentation;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onFavoriteToggle;
  final VoidCallback? onDelete;
  final bool listView;

  const PresentationCard({
    super.key,
    required this.presentation,
    this.onTap,
    this.onFavoriteToggle,
    this.onDelete,
    this.listView = false,
  });

  @override
  State<PresentationCard> createState() => _PresentationCardState();
}

class _PresentationCardState extends State<PresentationCard> {
  bool _hover = false;

  Widget _thumb(double h) {
    final p = widget.presentation;
    return Container(
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.coverColor, p.coverColor.withValues(alpha: 0.6)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            bottom: -14,
            child: Icon(
              LucideIcons.presentation,
              size: 72,
              color: Colors.white.withValues(alpha: 0.18),
            ),
          ),
          Positioned(
            left: 10,
            top: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                p.format.label,
                style: AppTextStyles.caption(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cloudIcon() {
    final p = widget.presentation;
    final (icon, color) = switch (p.cloudStatus) {
      CloudStatus.synced => (LucideIcons.cloud, AppColors.success),
      CloudStatus.syncing => (LucideIcons.refreshCw, AppColors.primary),
      CloudStatus.offline => (LucideIcons.cloudOff, Colors.grey),
      CloudStatus.error => (LucideIcons.alertTriangle, AppColors.danger),
    };
    return Icon(icon, size: 14, color: color);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.presentation;

    if (widget.listView) {
      return MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GlassCard(
          onTap: widget.onTap,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              SizedBox(width: 64, child: _thumb(44)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.title,
                      style: AppTextStyles.bodyMedium(
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${p.slideCount} slides · ${p.fileSizeBytes.toFileSize()}',
                      style: AppTextStyles.caption(),
                    ),
                  ],
                ),
              ),
              Text(
                p.lastOpened.toRelativeLabel(),
                style: AppTextStyles.caption(),
              ),
              const SizedBox(width: 16),
              _cloudIcon(),
              const SizedBox(width: 16),
              IconButton(
                icon: Icon(
                  p.isFavorite ? LucideIcons.star : LucideIcons.star,
                  size: 16,
                  color: p.isFavorite
                      ? AppColors.accent
                      : context.textTertiaryColor,
                ),
                onPressed: () => widget.onFavoriteToggle?.call(!p.isFavorite),
              ),
            ],
          ),
        ),
      );
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        transform: Matrix4.translationValues(0, _hover ? -3 : 0, 0),
        child: GlassCard(
          onTap: widget.onTap,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _thumb(120),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      p.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium(
                        color: context.textPrimaryColor,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => widget.onFavoriteToggle?.call(!p.isFavorite),
                    child: Icon(
                      LucideIcons.star,
                      size: 16,
                      color: p.isFavorite
                          ? AppColors.accent
                          : context.textTertiaryColor,
                    ),
                  ),
                  if (widget.onDelete != null) ...[
                    const SizedBox(width: 6),
                    AppMenu(
                      anchor: Icon(
                        LucideIcons.moreVertical,
                        size: 16,
                        color: context.textTertiaryColor,
                      ),
                      items: [
                        AppMenuItem(
                          icon: LucideIcons.folderOpen,
                          label: 'Open',
                          onTap: () => widget.onTap?.call(),
                        ),
                        AppMenuItem(
                          icon: LucideIcons.trash2,
                          label: 'Delete',
                          danger: true,
                          onTap: () async {
                            final ctx = context;
                            final confirmed = await AppDialog.confirm(
                              ctx,
                              title: 'Delete presentation?',
                              message:
                                  '"${p.title}" will be removed from your library. This cannot be undone.',
                              confirmLabel: 'Delete',
                              danger: true,
                            );
                            if (confirmed == true) widget.onDelete?.call();
                          },
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${p.slideCount} slides · ${p.fileSizeBytes.toFileSize()} · ${p.lastOpened.toRelativeLabel()}',
                style: AppTextStyles.caption(),
              ),
              if (p.tags.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: p.tags
                      .take(2)
                      .map(
                        (t) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: context.borderColor.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            t,
                            style: AppTextStyles.caption(
                              color: context.textSecondaryColor,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
