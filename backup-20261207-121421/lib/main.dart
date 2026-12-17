// main.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:desktop_multi_window/desktop_multi_window.dart';

import 'core/providers/app_providers.dart';
import 'core/providers/presentation_display_manager.dart';
import 'core/providers/settings_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/projector/projector_window_app.dart';

/// Every window `desktop_multi_window` creates — including the primary
/// one — asks for its own [WindowController] via `fromCurrentEngine()`
/// and inspects `.arguments` to decide what to render. The main app's
/// first launch has empty arguments, so it falls through to [ShowApp];
/// a projector window (created with `arguments` set to a JSON payload)
/// boots [ProjectorWindowApp] instead.
Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  final windowController = await WindowController.fromCurrentEngine();
  final raw = windowController.arguments;

  if (raw.isNotEmpty) {
    final payload = jsonDecode(raw) as Map<String, dynamic>;
    runApp(
      ProjectorWindowApp(controller: windowController, initialPayload: payload),
    );
    return;
  }

  runApp(const ProviderScope(child: ShowApp()));
}

class ShowApp extends StatelessWidget {
  const ShowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        // Kept alive here so it works whichever screen is visible.
        ref.listen(presentationDisplayProvider, (_, _) {});
        // Apply saved appearance settings when they load or change.
        ref.listen(settingsProvider, (previous, next) {
          final saved = next.value;
          if (saved == null) return;
          if (previous?.value?['darkMode'] != saved['darkMode']) {
            ref.read(themeModeProvider.notifier).state =
                saved['darkMode'] == true;
          }
          if (previous?.value?['sidebarCollapsed'] !=
              saved['sidebarCollapsed']) {
            ref.read(sidebarCollapsedProvider.notifier).state =
                saved['sidebarCollapsed'] == true;
          }
        });
        final dark = ref.watch(themeModeProvider);

        return MaterialApp.router(
          title: 'Show',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          routerConfig: appRouter,
        );
      },
    );
  }
}
