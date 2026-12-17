/// Thrown by [ApiClient] for any non-2xx response or network failure.
/// Screens catch this (via `AsyncValue.error`) and show a real error
/// state instead of silently falling back to fake data.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => statusCode != null
      ? 'ApiException($statusCode): $message'
      : 'ApiException: $message';
}
