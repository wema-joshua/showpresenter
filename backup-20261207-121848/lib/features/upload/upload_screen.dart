import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/extensions/formatting_extensions.dart';
import '../../core/providers/app_providers.dart';
import '../../core/providers/upload_provider.dart';
import '../../core/repositories/upload_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/loading_shimmer.dart';
import '../../widgets/upload/upload_card.dart';

class UploadScreen extends ConsumerWidget {
  const UploadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upload = ref.watch(uploadControllerProvider);
    final recent = ref.watch(presentationsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Upload a Presentation',
              style: AppTextStyles.displayMd(color: context.textPrimaryColor),
            ),
            const SizedBox(height: 4),
            Text(
              'Show will read your slides and prepare them for AI-driven presenting.',
              style: AppTextStyles.body(),
            ),
            const SizedBox(height: 24),
            if (upload.stage == null)
              UploadCard(
                onBrowse: () =>
                    ref.read(uploadControllerProvider.notifier).pickAndUpload(),
              )
            else
              _ProgressCard(
                state: upload,
                onOpen: () {
                  final id = upload.result?.id;
                  ref.read(uploadControllerProvider.notifier).reset();
                  if (id != null) context.go('/workspace/$id');
                },
                onRetry: () =>
                    ref.read(uploadControllerProvider.notifier).pickAndUpload(),
                onDismiss: () =>
                    ref.read(uploadControllerProvider.notifier).reset(),
              ),
            const SizedBox(height: 32),
            Text(
              'Recent Files',
              style: AppTextStyles.subheading(color: context.textPrimaryColor),
            ),
            const SizedBox(height: 12),
            recent.when(
              loading: () => Column(
                children: List.generate(
                  3,
                  (_) => const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: LoadingShimmer(height: 64, radius: 16),
                  ),
                ),
              ),
              error: (e, _) => AppEmptyState(
                icon: LucideIcons.alertTriangle,
                title: 'Could not load recent files',
                message: '$e',
              ),
              data: (list) {
                if (list.isEmpty) {
                  return Text(
                    'Nothing uploaded yet.',
                    style: AppTextStyles.body(),
                  );
                }
                return Column(
                  children: list
                      .take(3)
                      .map(
                        (p) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: p.coverColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    LucideIcons.fileText,
                                    size: 18,
                                    color: p.coverColor,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.title,
                                        style: AppTextStyles.bodyMedium(
                                          color: context.textPrimaryColor,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${p.slideCount} slides · ${p.fileSizeBytes.toFileSize()} · ${p.lastModified.toRelativeLabel()}',
                                        style: AppTextStyles.caption(),
                                      ),
                                    ],
                                  ),
                                ),
                                AppButton(
                                  label: 'Open',
                                  variant: AppButtonVariant.secondary,
                                  compact: true,
                                  onPressed: () =>
                                      context.go('/workspace/${p.id}'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final UploadUiState state;
  final VoidCallback onOpen;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  const _ProgressCard({
    required this.state,
    required this.onOpen,
    required this.onRetry,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final isAnalyzing = state.stage == UploadStage.analyzing;
    final isDone = state.stage == UploadStage.done;
    final isFailed = state.stage == UploadStage.failed || state.error != null;

    final label = isFailed
        ? (state.error ?? 'Upload failed')
        : isDone
        ? 'Ready to present'
        : (isAnalyzing
              ? 'Analyzing slides & building AI index…'
              : 'Uploading…');

    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color:
                      (isFailed
                              ? AppColors.danger
                              : (isDone
                                    ? AppColors.success
                                    : AppColors.primary))
                          .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isFailed
                      ? LucideIcons.alertTriangle
                      : (isDone
                            ? LucideIcons.checkCircle2
                            : LucideIcons.fileText),
                  color: isFailed
                      ? AppColors.danger
                      : (isDone ? AppColors.success : AppColors.primary),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.fileName ?? 'Presentation',
                      style: AppTextStyles.bodyMedium(
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(label, style: AppTextStyles.body()),
                  ],
                ),
              ),
              if (isDone)
                AppButton(
                  label: 'Open Presentation',
                  icon: LucideIcons.arrowRight,
                  onPressed: onOpen,
                ),
              if (isFailed) ...[
                AppButton(
                  label: 'Retry',
                  variant: AppButtonVariant.secondary,
                  compact: true,
                  onPressed: onRetry,
                ),
                const SizedBox(width: 8),
                AppButton(
                  label: 'Dismiss',
                  variant: AppButtonVariant.ghost,
                  compact: true,
                  onPressed: onDismiss,
                ),
              ],
            ],
          ),
          if (!isFailed) ...[
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: isDone ? 1 : state.progress,
                minHeight: 8,
                backgroundColor: context.borderColor,
                valueColor: AlwaysStoppedAnimation(
                  isAnalyzing ? AppColors.accent : AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${(state.progress * 100).round()}%',
                style: AppTextStyles.caption(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
