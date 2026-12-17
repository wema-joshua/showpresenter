import 'package:flutter/material.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';

class AppMenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  const AppMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });
}

/// A small, consistent context/dropdown menu — anchors under whatever
/// widget wraps it. Used for card overflow actions, avatar menu, etc.
class AppMenu extends StatelessWidget {
  final Widget anchor;
  final List<AppMenuItem> items;

  const AppMenu({super.key, required this.anchor, required this.items});

  @override
  Widget build(BuildContext context) {
    return Builder(builder: (context) {
      return GestureDetector(
        onTapDown: (details) => _open(context, details.globalPosition),
        child: anchor,
      );
    });
  }

  void _open(BuildContext context, Offset position) {
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    showMenu<void>(
      context: context,
      position: RelativeRect.fromRect(
        position & const Size(1, 1),
        Offset.zero & overlay.size,
      ),
      color: context.surfaceColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      items: items
          .map((item) => PopupMenuItem<void>(
                onTap: item.onTap,
                child: Row(
                  children: [
                    Icon(item.icon,
                        size: 16, color: item.danger ? Colors.redAccent : context.textSecondaryColor),
                    const SizedBox(width: 10),
                    Text(
                      item.label,
                      style: AppTextStyles.bodyMedium(
                        color: item.danger ? Colors.redAccent : context.textPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }
}
