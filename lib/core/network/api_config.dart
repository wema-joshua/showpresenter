// core/network/api_config.dart
import 'dart:convert';
import 'dart:io';

/// The local SHOW backend writes its address and session token to
/// `ShowPresenter/config/runtime.json`. It is read on every access, so a
/// backend started after the app is picked up without a restart.
/// `--dart-define=API_BASE_URL=...` still overrides the address.
class ApiConfig {
  ApiConfig._();

  static const String _override = String.fromEnvironment('API_BASE_URL');
  static const String _fallback = 'http://127.0.0.1:47615';

  static Map<String, dynamic> _runtime() {
    try {
      final env = Platform.environment;
      final root = env['SHOW_DATA_DIR'] ??
          '${env['LOCALAPPDATA'] ?? '${env['HOME']}/.local/share'}/ShowPresenter';
      return jsonDecode(File('$root/config/runtime.json').readAsStringSync())
          as Map<String, dynamic>;
    } catch (_) {
      return const {};
    }
  }

  static String get baseUrl => _override.isNotEmpty
      ? _override
      : '${_runtime()['url'] ?? _fallback}/api';

  static String? get token => _runtime()['token'] as String?;

  /// Same address as [baseUrl] with a `ws`/`wss` scheme.
  static String get wsBaseUrl {
    final uri = Uri.parse(baseUrl);
    final wsScheme = uri.scheme == 'https' ? 'wss' : 'ws';
    return uri.replace(scheme: wsScheme).toString();
  }

  static const Duration requestTimeout = Duration(seconds: 15);
}
