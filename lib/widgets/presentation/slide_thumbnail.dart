import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/models/slide_model.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import 'slide_image.dart';

class SlideThumbnail extends StatefulWidget {
  final SlideModel slide;
  final bool isCurrent;
  final bool isAiSuggested;
  final VoidCallback? onTap;

  const SlideThumbnail({
    super.key,
    required this.slide,
    this.isCurrent = false,
    this.isAiSuggested = false,
    this.onTap,
  });

  @override
  State<SlideThumbnail> createState() => _SlideThumbnailState();
}

class _SlideThumbnailState extends State<SlideThumbnail> {
  bool _hover = false;

  IconData get _layoutIcon => switch (widget.slide.layout) {
    'title' => LucideIcons.type,
    'chart' => LucideIcons.barChart3,
    'quote' => LucideIcons.quote,
    'image' => LucideIcons.image,
    _ => LucideIcons.list,
  };

  @override
  Widget build(BuildContext context) {
    final s = widget.slide;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            color: widget.isCurrent
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.10)
                : (_hover
                      ? context.borderColor.withValues(alpha: 0.25)
                      : Colors.transparent),
            border: Border.all(
              color: widget.isCurrent
                  ? Theme.of(context).colorScheme.primary
                  : (widget.isAiSuggested
                        ? s.accentColor.withValues(alpha: 0.5)
                        : context.borderColor),
              width: widget.isCurrent ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 22,
                child: Text(
                  '${s.number}',
                  style: AppTextStyles.caption(
                    color: context.textTertiaryColor,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 56,
                height: 36,
                decoration: BoxDecoration(
                  color: s.accentColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                clipBehavior: Clip.antiAlias,
                child: s.thumbnailUrl != null
                    ? SlideImage(
                        url: s.thumbnailUrl,
                        fit: BoxFit.cover,
                        cacheWidth: 168,
                        compact: true,
                      )
                    : Icon(
                        _layoutIcon,
                        size: 16,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium(
                        color: context.textPrimaryColor,
                      ).copyWith(fontSize: 12.5),
                    ),
                    if (widget.isAiSuggested)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          'AI suggests next',
                          style: AppTextStyles.caption(color: s.accentColor),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
