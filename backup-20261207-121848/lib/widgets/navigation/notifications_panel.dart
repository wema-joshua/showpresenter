import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/extensions/formatting_extensions.dart';
import '../../core/models/misc_models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';

/// Notification bell dropdown — anchored under the top nav bell icon.
/// Shows unread state, lets the person mark all read, and dismiss one.
class NotificationsPanel extends ConsumerWidget {
  const NotificationsPanel({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (_) => const _NotificationsOverlay(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => const SizedBox.shrink();
}

class _NotificationsOverlay extends ConsumerWidget {
  const _NotificationsOverlay();

  IconData _iconFor(NotificationKind k) => switch (k) {
    NotificationKind.success => LucideIcons.checkCircle2,
    NotificationKind.warning => LucideIcons.alertTriangle,
    NotificationKind.ai => LucideIcons.sparkles,
    NotificationKind.info => LucideIcons.info,
  };

  Color _colorFor(NotificationKind k) => switch (k) {
    NotificationKind.success => AppColors.success,
    NotificationKind.warning => AppColors.warning,
    NotificationKind.ai => AppColors.accent,
    NotificationKind.info => AppColors.primary,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            behavior: HitTestBehavior.opaque,
            child: const SizedBox.expand(),
          ),
        ),
        Positioned(
          top: 66,
          right: 200,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 340,
              constraints: const BoxConstraints(maxHeight: 420),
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
                    padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
                    child: Row(
                      children: [
                        Text(
                          'Notifications',
                          style: AppTextStyles.subheading(
                            color: context.textPrimaryColor,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => ref
                              .read(notificationsProvider.notifier)
                              .markAllRead(),
                          child: Text(
                            'Mark all read',
                            style: AppTextStyles.caption(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Flexible(
                    child: notificationsAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (e, _) => Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Could not load notifications: $e',
                          style: AppTextStyles.caption(color: AppColors.danger),
                        ),
                      ),
                      data: (notifications) {
                        if (notifications.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'You are all caught up.',
                              style: AppTextStyles.body(),
                            ),
                          );
                        }
                        return ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          itemCount: notifications.length,
                          separatorBuilder: (_, _) =>
                              Divider(height: 1, color: context.borderColor),
                          itemBuilder: (context, i) {
                            final n = notifications[i];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(7),
                                    decoration: BoxDecoration(
                                      color: _colorFor(n.kind)
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      _iconFor(n.kind),
                                      size: 14,
                                      color: _colorFor(n.kind),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          n.title,
                                          style: AppTextStyles.bodyMedium(
                                            color: context.textPrimaryColor,
                                          ).copyWith(fontSize: 12.5),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          n.message,
                                          style: AppTextStyles.caption(),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          n.timestamp.toRelativeLabel(),
                                          style: AppTextStyles.caption(),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!n.isRead)
                                    Container(
                                      width: 7,
                                      height: 7,
                                      margin: const EdgeInsets.only(top: 3),
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
