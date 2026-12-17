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
import '../../features/search/search_overlay.dart';
import 'notifications_panel.dart';
import '../common/app_avatar.dart';
import '../common/app_search_bar.dart';

class TopNavBar extends ConsumerWidget {
  const TopNavBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadNotificationCountProvider);
    final aiMode = ref.watch(aiModeEnabledProvider);

    // The nav bar doesn't own "which presentation is open" anymore — the
    // workspace route (`/workspace/:id`) does. Pull the id straight out
    // of the current location so the title only ever shows real, fetched
    // data instead of stale state left over from a previous screen.
    final location = GoRouterState.of(context).uri;
    final workspaceMatch = RegExp(r'^/workspace/([^/]+)')
        .firstMatch(location.path);
    final openPresentationId = workspaceMatch?.group(1);

    return Container(
      height: AppConstants.topNavHeight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        border: Border(bottom: BorderSide(color: context.borderColor)),
      ),
      child: Row(
        children: [
          _Logo(),
          const SizedBox(width: 24),
          if (openPresentationId != null)
            Flexible(
              child: _OpenPresentationLabel(presentationId: openPresentationId),
            ),
          const Spacer(),
          AppSearchBar(
            width: 320,
            readOnly: true,
            onTap: () => SearchOverlay.show(context),
          ),
          const SizedBox(width: 16),
          _AiStatusPill(enabled: aiMode),
          const SizedBox(width: 14),
          _IconBadgeButton(
            icon: LucideIcons.bell,
            badgeCount: unread,
            onTap: () => NotificationsPanel.show(context),
            tooltip: 'Notifications',
          ),
          const SizedBox(width: 8),
          _IconBadgeButton(
            icon: LucideIcons.settings,
            onTap: () => context.go('/settings'),
            tooltip: 'Settings',
          ),
          const SizedBox(width: 14),
          const AppAvatar(name: 'Afribyt Studio', showStatus: true),
        ],
      ),
    );
  }
}

class _OpenPresentationLabel extends ConsumerWidget {
  final String presentationId;
  const _OpenPresentationLabel({required this.presentationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presentation = ref.watch(presentationDetailProvider(presentationId));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          LucideIcons.presentation,
          size: 15,
          color: context.textTertiaryColor,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: presentation.when(
            loading: () => Text(
              'Loading…',
              style: AppTextStyles.bodyMedium(color: context.textTertiaryColor),
            ),
            error: (e, _) => Text(
              'Unknown presentation',
              style: AppTextStyles.bodyMedium(color: context.textTertiaryColor),
            ),
            data: (p) => Text(
              p.title,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium(color: context.textPrimaryColor),
            ),
          ),
        ),
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            gradient: AppColors.brandGradient,
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(
            LucideIcons.sparkles,
            color: Colors.white,
            size: 17,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          AppConstants.appName,
          style: AppTextStyles.heading(color: context.textPrimaryColor),
        ),
      ],
    );
  }
}

class _AiStatusPill extends StatelessWidget {
  final bool enabled;
  const _AiStatusPill({required this.enabled});

  @override
  Widget build(BuildContext context) {
    final color = enabled ? AppColors.success : context.textTertiaryColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(
            enabled ? 'AI Listening' : 'AI Idle',
            style: AppTextStyles.caption(color: color)
                .copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _IconBadgeButton extends StatelessWidget {
  final IconData icon;
  final int badgeCount;
  final VoidCallback onTap;
  final String tooltip;

  const _IconBadgeButton({
    required this.icon,
    this.badgeCount = 0,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, size: 19, color: context.textSecondaryColor),
                if (badgeCount > 0)
                  Positioned(
                    right: -3,
                    top: -3,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppColors.danger,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 15,
                        minHeight: 15,
                      ),
                      child: Text(
                        '$badgeCount',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.caption(color: Colors.white)
                            .copyWith(fontSize: 9),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
