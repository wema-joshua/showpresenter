import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_theme.dart';

class AppSearchBar extends StatefulWidget {
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final double width;

  const AppSearchBar({
    super.key,
    this.hint = 'Search presentations, slides, templates…',
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.width = 380,
  });

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      child: Focus(
        onFocusChange: (v) => setState(() => _focused = v),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: context.backgroundColor,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: _focused
                  ? Theme.of(context).colorScheme.primary
                  : context.borderColor,
              width: _focused ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                LucideIcons.search,
                size: 16,
                color: context.textTertiaryColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  readOnly: widget.readOnly,
                  onTap: widget.onTap,
                  onChanged: widget.onChanged,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: context.textPrimaryColor,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: widget.hint,
                    hintStyle: TextStyle(
                      fontSize: 13.5,
                      color: context.textTertiaryColor,
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: context.borderColor.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '⌘K',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: context.textTertiaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
