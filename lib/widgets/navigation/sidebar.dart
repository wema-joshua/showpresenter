import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_constants.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';

class AppSidebar extends ConsumerWidget {
  final bool? collapsedOverride;
  const AppSidebar({super.key, this.collapsedOverride});

  static const _iconFor = {
    NavDestination.dashboard: LucideIcons.layoutDashboard,
    NavDestination.presentations: LucideIcons.presentation,
    NavDestination.templates: LucideIcons.layoutTemplate,
    NavDestination.history: LucideIcons.history,
    NavDestination.cloud: LucideIcons.cloud,
    NavDestination.aiAssistant: LucideIcons.sparkles,
    NavDestination.churchMode: LucideIcons.church,
    NavDestination.settings: LucideIcons.settings,
    NavDestination.help: LucideIcons.helpCircle,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final manualCollapsed = ref.watch(sidebarCollapsedProvider);
    final collapsed = collapsedOverride ?? manualCollapsed;
    final location = GoRouterState.of(context).uri.toString();

    return AnimatedContainer(
      duration: AppConstants.animMedium,
      curve: Curves.easeOutCubic,
      width: collapsed
          ? AppConstants.sidebarCollapsedWidth
          : AppConstants.sidebarExpandedWidth,
      decoration: BoxDecoration(
        color: context.surfaceColor,
        border: Border(right: BorderSide(color: context.borderColor)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                _NavItem(
                  destination: NavDestination.dashboard,
                  icon: _iconFor[NavDestination.dashboard]!,
                  collapsed: collapsed,
                  selected: location == '/',
                ),
                _NavItem(
                  destination: NavDestination.presentations,
                  icon: _iconFor[NavDestination.presentations]!,
                  collapsed: collapsed,
                  selected: location.startsWith('/library'),
                ),
                _NavItem(
                  destination: NavDestination.templates,
                  icon: _iconFor[NavDestination.templates]!,
                  collapsed: collapsed,
                  selected: location.startsWith('/templates'),
                ),
                _NavItem(
                  destination: NavDestination.history,
                  icon: _iconFor[NavDestination.history]!,
                  collapsed: collapsed,
                  selected: location.startsWith('/history'),
                ),
                _NavItem(
                  destination: NavDestination.cloud,
                  icon: _iconFor[NavDestination.cloud]!,
                  collapsed: collapsed,
                  selected: location.startsWith('/cloud'),
                ),
                _SectionDivider(collapsed: collapsed),
                _NavItem(
                  destination: NavDestination.aiAssistant,
                  icon: _iconFor[NavDestination.aiAssistant]!,
                  collapsed: collapsed,
                  selected: location.startsWith('/ai'),
                  accent: true,
                ),
                _NavItem(
                  destination: NavDestination.churchMode,
                  icon: _iconFor[NavDestination.churchMode]!,
                  collapsed: collapsed,
                  selected: location.startsWith('/church'),
                ),
              ],
            ),
          ),
          _SectionDivider(collapsed: collapsed),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Column(
              children: [
                _NavItem(
                  destination: NavDestination.settings,
                  icon: _iconFor[NavDestination.settings]!,
                  collapsed: collapsed,
                  selected: location.startsWith('/settings'),
                ),
                _NavItem(
                  destination: NavDestination.help,
                  icon: _iconFor[NavDestination.help]!,
                  collapsed: collapsed,
                  selected: location.startsWith('/help'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          if (collapsedOverride == null) _CollapseButton(collapsed: collapsed),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

class _NavItem extends ConsumerStatefulWidget {
  final NavDestination destination;
  final IconData icon;
  final bool collapsed;
  final bool selected;
  final bool accent;

  const _NavItem({
    required this.destination,
    required this.icon,
    required this.collapsed,
    required this.selected,
    this.accent = false,
  });

  @override
  ConsumerState<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends ConsumerState<_NavItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.selected
        ? (widget.accent ? AppColors.accent : AppColors.primary)
        : context.textSecondaryColor;

    final item = MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () => context.go(widget.destination.path),
        child: AnimatedContainer(
          duration: AppConstants.animFast,
          margin: const EdgeInsets.only(bottom: 3),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: widget.selected
                ? color.withValues(alpha: 0.10)
                : (_hover
                      ? context.borderColor.withValues(alpha: 0.35)
                      : Colors.transparent),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            children: [
              Icon(widget.icon, size: 19, color: color),
              if (!widget.collapsed) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.destination.label,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium(
                      color: widget.selected
                          ? color
                          : context.textSecondaryColor,
                    ),
                  ),
                ),
                if (widget.accent &&
                    widget.destination == NavDestination.aiAssistant)
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );

    if (!widget.collapsed) return item;
    return Tooltip(message: widget.destination.label, child: item);
  }
}

class _SectionDivider extends StatelessWidget {
  final bool collapsed;
  const _SectionDivider({required this.collapsed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: 10,
        horizontal: collapsed ? 16 : 12,
      ),
      child: Divider(height: 1, color: context.borderColor),
    );
  }
}

class _CollapseButton extends ConsumerWidget {
  final bool collapsed;
  const _CollapseButton({required this.collapsed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () =>
              ref.read(sidebarCollapsedProvider.notifier).state = !collapsed,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(color: context.borderColor),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              collapsed
                  ? LucideIcons.panelLeftOpen
                  : LucideIcons.panelLeftClose,
              size: 18,
              color: context.textSecondaryColor,
            ),
          ),
        ),
      ),
    );
  }
}
