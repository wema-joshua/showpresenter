import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/extensions/context_extensions.dart';
import '../../widgets/navigation/sidebar.dart';
import '../../widgets/navigation/top_nav_bar.dart';

/// Persistent chrome around every routed screen. Only `child` swaps as
/// GoRouter navigates — sidebar, top nav, and their animation state stay
/// mounted the whole time.
class AppShell extends ConsumerWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Below ~980px, force the sidebar collapsed regardless of the user's
    // manual preference — there simply isn't room for both the expanded
    // rail and a usable workspace. Their toggle choice is respected again
    // once the window is wide enough.
    final forceCollapsed = context.screenSize.width < 980;

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSidebar(collapsedOverride: forceCollapsed ? true : null),
          Expanded(
            child: Column(
              children: [
                const TopNavBar(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.01),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: KeyedSubtree(
                      key: ValueKey(child.key ?? child.runtimeType),
                      child: child,
                    ),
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
