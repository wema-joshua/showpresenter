// core/network/api_config.dart
/// Points the whole app at your backend. Change [baseUrl] (or override it
/// at launch with `--dart-define=API_BASE_URL=https://your-host/api`) once
/// you have a real server running — nothing else in the app needs to
/// change.
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080/api/presentations',
  );

  /// Same host as [baseUrl] but with an `ws`/`wss` scheme, used for the
  /// live AI session connection. Derived automatically so you only ever
  /// have to set one value.
  static String get wsBaseUrl {
    final uri = Uri.parse(baseUrl);
    final wsScheme = uri.scheme == 'https' ? 'wss' : 'ws';
    return uri.replace(scheme: wsScheme).toString();
  }

  static const Duration requestTimeout = Duration(seconds: 15);
}
