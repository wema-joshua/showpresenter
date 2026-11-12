import 'package:go_router/go_router.dart';
import '../../features/shell/app_shell.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/upload/upload_screen.dart';
import '../../features/presentation/presentation_workspace_screen.dart';
import '../../features/ai_assistant/ai_assistant_screen.dart';
import '../../features/library/library_screen.dart';
import '../../features/church/church_mode_screen.dart';
import '../../features/settings/settings_screen.dart';

/// A single ShellRoute keeps the top nav + sidebar mounted across every
/// destination, so switching sections never re-triggers their entrance
/// animation — it just swaps the workspace content.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
        GoRoute(path: '/library', builder: (context, state) => const LibraryScreen()),
        GoRoute(
          path: '/templates',
          builder: (context, state) => const LibraryScreen(initialTab: LibraryTab.templates),
        ),
        GoRoute(
          path: '/history',
          builder: (context, state) => const LibraryScreen(initialTab: LibraryTab.history),
        ),
        GoRoute(
          path: '/cloud',
          builder: (context, state) => const LibraryScreen(initialTab: LibraryTab.cloud),
        ),
        GoRoute(path: '/upload', builder: (context, state) => const UploadScreen()),
        GoRoute(
          path: '/workspace/:presentationId',
          builder: (context, state) => PresentationWorkspaceScreen(
            presentationId: state.pathParameters['presentationId']!,
          ),
        ),
        GoRoute(
          path: '/ai',
          builder: (context, state) => AiAssistantScreen(
            presentationId: state.uri.queryParameters['presentationId'],
          ),
        ),
        GoRoute(path: '/church', builder: (context, state) => const ChurchModeScreen()),
        GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
        GoRoute(
          path: '/help',
          builder: (context, state) => const SettingsScreen(initialSection: 'Help'),
        ),
      ],
    ),
  ],
);
