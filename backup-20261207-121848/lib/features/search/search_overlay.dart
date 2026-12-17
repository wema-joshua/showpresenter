import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';

/// Global search, opened as a centered dialog (⌘K style). Filters across
/// presentations, slides, and templates using the mock data already loaded.
class SearchOverlay extends ConsumerStatefulWidget {
  const SearchOverlay({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (_) => const SearchOverlay(),
    );
  }

  @override
  ConsumerState<SearchOverlay> createState() => _SearchOverlayState();
}

class _SearchOverlayState extends ConsumerState<SearchOverlay> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final presentations = ref.watch(presentationsProvider).value ?? const [];
    final templates = ref.watch(templatesProvider).value ?? const [];

    final matchedPresentations = presentations
        .where(
          (p) =>
              _query.isEmpty ||
              p.title.toLowerCase().contains(_query.toLowerCase()),
        )
        .take(4)
        .toList();
    final matchedTemplates = templates
        .where(
          (t) =>
              _query.isEmpty ||
              t.name.toLowerCase().contains(_query.toLowerCase()),
        )
        .take(3)
        .toList();

    return Dialog(
      alignment: Alignment.topCenter,
      insetPadding: const EdgeInsets.only(top: 110),
      backgroundColor: Colors.transparent,
      child: Container(
        width: 560,
        constraints: const BoxConstraints(maxHeight: 460),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: context.borderColor),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.search,
                    size: 18,
                    color: context.textTertiaryColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText:
                            'Search presentations, slides, templates, history…',
                      ),
                    ),
                  ),
                  Text('esc', style: AppTextStyles.caption()),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  if (matchedPresentations.isNotEmpty) ...[
                    _sectionLabel(context, 'Presentations'),
                    for (final p in matchedPresentations)
                      _resultTile(
                        icon: LucideIcons.presentation,
                        title: p.title,
                        subtitle: '${p.slideCount} slides',
                        onTap: () {
                          Navigator.of(context).pop();
                          context.go('/workspace/${p.id}');
                        },
                      ),
                  ],
                  if (matchedTemplates.isNotEmpty) ...[
                    _sectionLabel(context, 'Templates'),
                    for (final t in matchedTemplates)
                      _resultTile(
                        icon: LucideIcons.layoutTemplate,
                        title: t.name,
                        subtitle: t.category,
                        onTap: () {
                          Navigator.of(context).pop();
                          context.go('/templates');
                        },
                      ),
                  ],
                  if (matchedPresentations.isEmpty && matchedTemplates.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No results for "$_query"',
                        style: AppTextStyles.body(),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
    child: Text(label, style: AppTextStyles.overline()),
  );

  Widget _resultTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Builder(
      builder: (context) {
        return ListTile(
          dense: true,
          leading: Icon(icon, size: 16, color: AppColors.primary),
          title: Text(
            title,
            style: AppTextStyles.bodyMedium(color: context.textPrimaryColor),
          ),
          subtitle: Text(subtitle, style: AppTextStyles.caption()),
          onTap: onTap,
        );
      },
    );
  }
}
