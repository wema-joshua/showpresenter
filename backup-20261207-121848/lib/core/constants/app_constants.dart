/// Non-visual constants: nav destinations, supported formats, durations.
class AppConstants {
  AppConstants._();

  static const String appName = 'Show';
  static const String appTagline = 'Presents itself.';

  static const double sidebarExpandedWidth = 248;
  static const double sidebarCollapsedWidth = 76;
  static const double topNavHeight = 64;
  static const double rightPanelWidth = 340;

  static const Duration animFast = Duration(milliseconds: 160);
  static const Duration animMedium = Duration(milliseconds: 260);
  static const Duration animSlow = Duration(milliseconds: 420);

  static const List<String> supportedFormats = [
    'PPTX',
    'PDF',
    'Google Slides',
    'Canva',
    'Keynote',
    'ODP',
  ];
}

enum NavDestination {
  dashboard('Dashboard', '/'),
  presentations('Presentations', '/library'),
  templates('Templates', '/templates'),
  history('History', '/history'),
  cloud('Cloud', '/cloud'),
  aiAssistant('AI Assistant', '/ai'),
  churchMode('Church Mode', '/church'),
  settings('Settings', '/settings'),
  help('Help', '/help');

  final String label;
  final String path;
  const NavDestination(this.label, this.path);
}
