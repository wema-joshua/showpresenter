import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/extensions/formatting_extensions.dart';
import '../../core/models/misc_models.dart';
import '../../core/models/presentation_model.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/loading_shimmer.dart';
import '../../widgets/presentation/presentation_card.dart';

enum LibraryTab { presentations, templates, history, cloud }

class LibraryScreen extends ConsumerStatefulWidget {
  final LibraryTab initialTab;
  const LibraryScreen({super.key, this.initialTab = LibraryTab.presentations});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  late LibraryTab _tab = widget.initialTab;
  bool _gridView = true;

  static const _tabLabels = {
    LibraryTab.presentations: 'Presentations',
    LibraryTab.templates: 'Templates',
    LibraryTab.history: 'History',
    LibraryTab.cloud: 'Cloud',
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Library',
                style: AppTextStyles.displayMd(color: context.textPrimaryColor),
              ),
              if (_tab != LibraryTab.templates)
                Row(
                  children: [
                    _viewToggle(
                      LucideIcons.layoutGrid,
                      _gridView,
                      () => setState(() => _gridView = true),
                    ),
                    const SizedBox(width: 6),
                    _viewToggle(
                      LucideIcons.list,
                      !_gridView,
                      () => setState(() => _gridView = false),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: LibraryTab.values
                .map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _TabChip(
                      label: _tabLabels[t]!,
                      selected: _tab == t,
                      onTap: () => setState(() => _tab = t),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          Expanded(child: _buildTabContent()),
        ],
      ),
    );
  }

  Widget _viewToggle(IconData icon, bool selected, VoidCallback onTap) {
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: 0.10)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            icon,
            size: 17,
            color: selected ? AppColors.primary : context.textTertiaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_tab) {
      case LibraryTab.presentations:
        return ref
            .watch(presentationsProvider)
            .when(
              loading: () => _presentationsSkeleton(),
              error: (e, _) => _SectionError(
                message: '$e',
                onRetry: () =>
                    ref.read(presentationsProvider.notifier).refresh(),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return AppEmptyState(
                    icon: LucideIcons.presentation,
                    title: 'No presentations yet',
                    message: 'Upload your first deck to see it appear here.',
                    actionLabel: 'Upload Presentation',
                    onAction: () => context.go('/upload'),
                  );
                }
                return _gridView ? _grid(items) : _list(items);
              },
            );
      case LibraryTab.templates:
        return ref
            .watch(templatesProvider)
            .when(
              loading: () => _templatesSkeleton(),
              error: (e, _) => _SectionError(
                message: '$e',
                onRetry: () => ref.invalidate(templatesProvider),
              ),
              data: (items) => items.isEmpty
                  ? Center(
                      child: Text(
                        'No templates yet.',
                        style: AppTextStyles.body(),
                      ),
                    )
                  : _templatesGrid(items),
            );
      case LibraryTab.history:
        return ref
            .watch(presentationsProvider)
            .when(
              loading: () => _presentationsSkeleton(),
              error: (e, _) => _SectionError(
                message: '$e',
                onRetry: () =>
                    ref.read(presentationsProvider.notifier).refresh(),
              ),
              data: (items) => items.isEmpty
                  ? Center(
                      child: Text(
                        'No history yet.',
                        style: AppTextStyles.body(),
                      ),
                    )
                  : _historyList(items),
            );
      case LibraryTab.cloud:
        return ref
            .watch(presentationsProvider)
            .when(
              loading: () => _presentationsSkeleton(),
              error: (e, _) => _SectionError(
                message: '$e',
                onRetry: () =>
                    ref.read(presentationsProvider.notifier).refresh(),
              ),
              data: (items) => items.isEmpty
                  ? Center(
                      child: Text(
                        'Nothing to sync yet.',
                        style: AppTextStyles.body(),
                      ),
                    )
                  : _cloudList(items),
            );
    }
  }

  Widget _presentationsSkeleton() => GridView.builder(
    itemCount: 6,
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 260,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 0.82,
    ),
    itemBuilder: (context, i) => const PresentationCardSkeleton(),
  );

  Widget _templatesSkeleton() => GridView.builder(
    itemCount: 6,
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 240,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 0.95,
    ),
    itemBuilder: (context, i) => const PresentationCardSkeleton(),
  );

  Widget _grid(List<PresentationModel> items) {
    return GridView.builder(
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (context, i) => PresentationCard(
        presentation: items[i],
        onTap: () => context.go('/workspace/${items[i].id}'),
        onFavoriteToggle: (v) => _toggleFavorite(items[i], v),
        onDelete: () => _deletePresentation(items[i]),
      ),
    );
  }

  void _deletePresentation(PresentationModel p) {
    ref.read(presentationsProvider.notifier).deletePresentation(p.id);
  }

  Widget _list(List<PresentationModel> items) {
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) => PresentationCard(
        presentation: items[i],
        listView: true,
        onTap: () => context.go('/workspace/${items[i].id}'),
        onFavoriteToggle: (v) => _toggleFavorite(items[i], v),
        onDelete: () => _deletePresentation(items[i]),
      ),
    );
  }

  void _toggleFavorite(PresentationModel p, bool v) {
    ref.read(presentationsProvider.notifier).toggleFavorite(p.id, v);
  }

  Widget _templatesGrid(List<TemplateModel> templates) {
    return GridView.builder(
      itemCount: templates.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (context, i) {
        final t = templates[i];
        return GlassCard(
          onTap: () {},
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      t.accentColor,
                      t.accentColor.withValues(alpha: 0.6),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  LucideIcons.layoutTemplate,
                  color: Colors.white.withValues(alpha: 0.85),
                  size: 30,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      t.name,
                      style: AppTextStyles.bodyMedium(
                        color: context.textPrimaryColor,
                      ),
                    ),
                  ),
                  if (t.isPremium)
                    Icon(LucideIcons.gem, size: 14, color: AppColors.accent),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${t.category} · ${t.slideCount} slides',
                style: AppTextStyles.caption(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _historyList(List<PresentationModel> items) {
    final sorted = [...items]
      ..sort((a, b) => b.lastOpened.compareTo(a.lastOpened));
    return ListView.separated(
      itemCount: sorted.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final p = sorted[i];
        return GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(
                LucideIcons.clock,
                size: 16,
                color: context.textTertiaryColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  p.title,
                  style: AppTextStyles.bodyMedium(
                    color: context.textPrimaryColor,
                  ),
                ),
              ),
              Text(
                'Opened ${p.lastOpened.toRelativeLabel()}',
                style: AppTextStyles.caption(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _cloudList(List<PresentationModel> items) {
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final p = items[i];
        final (icon, color, label) = switch (p.cloudStatus) {
          CloudStatus.synced => (
            LucideIcons.checkCircle2,
            AppColors.success,
            'Synced',
          ),
          CloudStatus.syncing => (
            LucideIcons.refreshCw,
            AppColors.primary,
            'Syncing…',
          ),
          CloudStatus.offline => (LucideIcons.cloudOff, Colors.grey, 'Offline'),
          CloudStatus.error => (
            LucideIcons.alertTriangle,
            AppColors.danger,
            'Sync failed',
          ),
        };
        return GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  p.title,
                  style: AppTextStyles.bodyMedium(
                    color: context.textPrimaryColor,
                  ),
                ),
              ),
              Text(label, style: AppTextStyles.caption(color: color)),
            ],
          ),
        );
      },
    );
  }
}

class _SectionError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _SectionError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AppEmptyState(
        icon: LucideIcons.alertTriangle,
        title: 'Something went wrong',
        message: message,
        actionLabel: 'Retry',
        onAction: onRetry,
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : context.surfaceColor,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: selected ? AppColors.primary : context.borderColor,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.bodyMedium(
              color: selected ? Colors.white : context.textSecondaryColor,
            ),
          ),
        ),
      ),
    );
  }
}
