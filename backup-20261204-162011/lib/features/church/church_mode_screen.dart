import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/extensions/formatting_extensions.dart';
import '../../core/models/church_model.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/glass_card.dart';

class ChurchModeScreen extends ConsumerWidget {
  const ChurchModeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verseAsync = ref.watch(currentVerseProvider);
    final upcomingAsync = ref.watch(upcomingVersesProvider);
    final songAsync = ref.watch(currentSongProvider);
    final queueAsync = ref.watch(churchQueueProvider);
    final mediaAsync = ref.watch(churchMediaProvider);

    final errors = [
      verseAsync,
      upcomingAsync,
      songAsync,
      queueAsync,
      mediaAsync,
    ].where((a) => a.hasError).map((a) => a.error).toList();
    final allLoaded =
        !verseAsync.isLoading &&
        !upcomingAsync.isLoading &&
        !songAsync.isLoading &&
        !queueAsync.isLoading &&
        !mediaAsync.isLoading;

    if (!allLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errors.isNotEmpty) {
      return Center(
        child: AppEmptyState(
          icon: LucideIcons.alertTriangle,
          title: 'Could not load Church Mode',
          message: errors.first.toString(),
          actionLabel: 'Retry',
          onAction: () {
            ref.invalidate(currentVerseProvider);
            ref.invalidate(upcomingVersesProvider);
            ref.invalidate(currentSongProvider);
            ref.invalidate(churchQueueProvider);
            ref.invalidate(churchMediaProvider);
          },
        ),
      );
    }

    final verse = verseAsync.requireValue;
    final upcoming = upcomingAsync.requireValue;
    final song = songAsync.requireValue;
    final queue = queueAsync.requireValue;
    final media = mediaAsync.requireValue;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1280),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          LucideIcons.church,
                          size: 20,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Church Mode',
                          style: AppTextStyles.displayMd(
                            color: context.textPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Verse tracking, worship queue, and media, ready for service.',
                      style: AppTextStyles.body(),
                    ),
                  ],
                ),
                AppButton(
                  label: 'Start Service',
                  icon: LucideIcons.play,
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth > 900;
                final Widget versePane = verse == null
                    ? const GlassCard(
                        padding: EdgeInsets.all(20),
                        child: AppEmptyState(
                          icon: LucideIcons.bookOpen,
                          title: 'No Bible verse yet',
                          message: 'Verses you add will appear here.',
                        ),
                      )
                    : _VersePane(verse: verse, upcoming: upcoming);
                final Widget songPane = song == null
                    ? const GlassCard(
                        padding: EdgeInsets.all(20),
                        child: AppEmptyState(
                          icon: LucideIcons.music,
                          title: 'No song yet',
                          message: 'Songs you add will appear here.',
                        ),
                      )
                    : _SongPane(song: song);
                if (!wide) {
                  return Column(
                    children: [versePane, const SizedBox(height: 16), songPane],
                  );
                }
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: versePane),
                      const SizedBox(width: 16),
                      Expanded(child: songPane),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth > 900;
                final queuePane = _QueuePane(items: queue);
                final mediaPane = _MediaPane(items: media);
                if (!wide) {
                  return Column(
                    children: [
                      queuePane,
                      const SizedBox(height: 16),
                      mediaPane,
                    ],
                  );
                }
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 3, child: queuePane),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: mediaPane),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _VersePane extends StatelessWidget {
  final BibleVerse verse;
  final List<BibleVerse> upcoming;
  const _VersePane({required this.verse, required this.upcoming});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.bookOpen,
                size: 16,
                color: context.textTertiaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                'Current Bible Verse',
                style: AppTextStyles.subheading(
                  color: context.textPrimaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '"${verse.text}"',
                  style: AppTextStyles.bodyLg(color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  '${verse.reference} · ${verse.translation}',
                  style: AppTextStyles.caption(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Upcoming Scripture', style: AppTextStyles.caption()),
          const SizedBox(height: 10),
          for (final v in upcoming)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.chevronRight,
                    size: 14,
                    color: context.textTertiaryColor,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${v.reference} — ${v.text}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body(),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SongPane extends StatelessWidget {
  final SongItem song;
  const _SongPane({required this.song});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.music,
                size: 16,
                color: context.textTertiaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                'Current Song',
                style: AppTextStyles.subheading(
                  color: context.textPrimaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            song.title,
            style: AppTextStyles.heading(color: context.textPrimaryColor),
          ),
          const SizedBox(height: 4),
          Text(
            '${song.artist} · Key: ${song.key}',
            style: AppTextStyles.caption(),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.borderColor.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: song.lyricsPreview
                  .map(
                    (l) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        l,
                        style: AppTextStyles.bodyLg(
                          color: context.textPrimaryColor,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _QueuePane extends StatelessWidget {
  final List<QueueItem> items;
  const _QueuePane({required this.items});

  IconData _icon(QueueItemType t) => switch (t) {
    QueueItemType.song => LucideIcons.music,
    QueueItemType.verse => LucideIcons.bookOpen,
    QueueItemType.presentation => LucideIcons.presentation,
    QueueItemType.announcement => LucideIcons.megaphone,
  };

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Presentation Queue',
            style: AppTextStyles.subheading(color: context.textPrimaryColor),
          ),
          const SizedBox(height: 14),
          for (final item in items)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: item.isActive
                    ? AppColors.primary.withValues(alpha: 0.08)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: item.isActive
                      ? AppColors.primary
                      : context.borderColor,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _icon(item.type),
                    size: 16,
                    color: item.isActive
                        ? AppColors.primary
                        : context.textSecondaryColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: AppTextStyles.bodyMedium(
                            color: context.textPrimaryColor,
                          ),
                        ),
                        Text(item.subtitle, style: AppTextStyles.caption()),
                      ],
                    ),
                  ),
                  if (item.isActive)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        'LIVE',
                        style: AppTextStyles.caption(color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MediaPane extends StatelessWidget {
  final List<MediaItem> items;
  const _MediaPane({required this.items});

  IconData _icon(String kind) => switch (kind) {
    'Video' => LucideIcons.video,
    'Image' => LucideIcons.image,
    _ => LucideIcons.disc,
  };

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Media Library',
            style: AppTextStyles.subheading(color: context.textPrimaryColor),
          ),
          const SizedBox(height: 14),
          for (final m in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _icon(m.kind),
                      size: 15,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.title,
                          style: AppTextStyles.bodyMedium(
                            color: context.textPrimaryColor,
                          ).copyWith(fontSize: 12.5),
                        ),
                        Text(
                          '${m.kind} · ${m.fileSizeBytes.toFileSize()}',
                          style: AppTextStyles.caption(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
