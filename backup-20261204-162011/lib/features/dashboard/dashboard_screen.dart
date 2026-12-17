import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/loading_shimmer.dart';
import '../../widgets/common/stat_card.dart';
import '../../widgets/presentation/presentation_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);
    final presentations = ref.watch(presentationsProvider);
    final templates = ref.watch(templatesProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1280),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(),
            const SizedBox(height: 24),
            _QuickActions(),
            const SizedBox(height: 28),
            Text(
              'Overview',
              style: AppTextStyles.heading(color: context.textPrimaryColor),
            ),
            const SizedBox(height: 14),
            stats.when(
              loading: () => _statsSkeleton(),
              error: (e, _) => _SectionError(
                message: '$e',
                onRetry: () => ref.invalidate(dashboardStatsProvider),
              ),
              data: (data) => LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth > 980
                      ? 3
                      : (constraints.maxWidth > 620 ? 2 : 1);
                  return GridView.count(
                    crossAxisCount: cols,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 2.1,
                    children: data.map((s) => StatCard(data: s)).toList(),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Presentations',
                  style: AppTextStyles.heading(color: context.textPrimaryColor),
                ),
                TextButton(
                  onPressed: () => context.go('/library'),
                  child: Text(
                    'View all',
                    style: AppTextStyles.bodyMedium(color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            presentations.when(
              loading: () => _presentationsSkeleton(),
              error: (e, _) => _SectionError(
                message: '$e',
                onRetry: () =>
                    ref.read(presentationsProvider.notifier).refresh(),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return AppEmptyState(
                    icon: LucideIcons.presentation,
                    title: 'No presentations yet',
                    message: 'Upload your first deck to see it here.',
                    actionLabel: 'Upload Presentation',
                    onAction: () => context.go('/upload'),
                  );
                }
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth > 980
                        ? 4
                        : (constraints.maxWidth > 700
                              ? 3
                              : (constraints.maxWidth > 420 ? 2 : 1));
                    return GridView.count(
                      crossAxisCount: cols,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.82,
                      children: list
                          .take(4)
                          .map(
                            (p) => PresentationCard(
                              presentation: p,
                              onTap: () => context.go('/workspace/${p.id}'),
                              onFavoriteToggle: (v) => ref
                                  .read(presentationsProvider.notifier)
                                  .toggleFavorite(p.id, v),
                            ),
                          )
                          .toList(),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Presentation Templates',
                  style: AppTextStyles.heading(color: context.textPrimaryColor),
                ),
                TextButton(
                  onPressed: () => context.go('/templates'),
                  child: Text(
                    'Browse all',
                    style: AppTextStyles.bodyMedium(color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 150,
              child: templates.when(
                loading: () => ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 4,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, i) => const SizedBox(
                    width: 190,
                    child: PresentationCardSkeleton(),
                  ),
                ),
                error: (e, _) => _SectionError(
                  message: '$e',
                  onRetry: () => ref.invalidate(templatesProvider),
                ),
                data: (list) {
                  if (list.isEmpty) {
                    return Center(
                      child: Text(
                        'No templates yet.',
                        style: AppTextStyles.body(),
                      ),
                    );
                  }
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 14),
                    itemBuilder: (context, i) {
                      final t = list[i];
                      return SizedBox(
                        width: 190,
                        child: GlassCard(
                          onTap: () => context.go('/templates'),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: t.accentColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  LucideIcons.layoutTemplate,
                                  size: 18,
                                  color: t.accentColor,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                t.name,
                                style: AppTextStyles.bodyMedium(
                                  color: context.textPrimaryColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${t.category} · ${t.slideCount} slides',
                                style: AppTextStyles.caption(),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _statsSkeleton() {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 2.1,
      children: List.generate(
        6,
        (_) => const LoadingShimmer(height: 96, radius: 16),
      ),
    );
  }

  Widget _presentationsSkeleton() {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 0.82,
      children: List.generate(4, (_) => const PresentationCardSkeleton()),
    );
  }
}

class _SectionError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _SectionError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(
            LucideIcons.alertTriangle,
            size: 16,
            color: AppColors.danger,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.caption(color: AppColors.danger),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back 👋',
              style: AppTextStyles.displayMd(color: context.textPrimaryColor),
            ),
            const SizedBox(height: 4),
            Text(
              'Here is what is happening across your presentations.',
              style: AppTextStyles.body(),
            ),
          ],
        ),
        Row(
          children: [
            AppButton(
              label: 'Upload Presentation',
              icon: LucideIcons.uploadCloud,
              onPressed: () => context.go('/upload'),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  static const _actions = [
    (LucideIcons.uploadCloud, 'Upload', '/upload', AppColors.primary),
    (LucideIcons.sparkles, 'Start AI Session', '/ai', AppColors.accent),
    (
      LucideIcons.layoutTemplate,
      'New from Template',
      '/templates',
      Color(0xFF7C3AED),
    ),
    (LucideIcons.church, 'Church Mode', '/church', Color(0xFF0EA5E9)),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth > 900
            ? 4
            : (constraints.maxWidth > 500 ? 2 : 1);
        return GridView.count(
          crossAxisCount: cols,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 3.6,
          children: _actions
              .map(
                (a) => GlassCard(
                  onTap: () => context.go(a.$3),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: a.$4.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(a.$1, size: 17, color: a.$4),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          a.$2,
                          style: AppTextStyles.bodyMedium(
                            color: context.textPrimaryColor,
                          ),
                        ),
                      ),
                      Icon(
                        LucideIcons.arrowUpRight,
                        size: 14,
                        color: context.textTertiaryColor,
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}
