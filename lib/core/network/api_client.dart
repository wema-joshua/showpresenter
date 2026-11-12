import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'api_exception.dart';

/// Every REST call in the app goes through here — repositories never
/// touch `package:http` directly. Centralizing it means auth headers,
/// timeouts, and error handling only need to be right in one place.
///
/// Expected server contract: JSON request/response bodies, conventional
/// HTTP status codes (2xx success, 4xx/5xx error), and error bodies
/// shaped like `{"message": "..."}` when possible (falls back to a
/// generic message if the body isn't JSON or doesn't have that field).
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  final http.Client _client = http.Client();

  /// Set this after the user logs in, if/when the backend needs auth.
  /// Left null for now since no auth flow exists yet.
  String? authToken;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (authToken != null) 'Authorization': 'Bearer $authToken',
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final full = '${ApiConfig.baseUrl}$path';
    final uri = Uri.parse(full);
    if (query == null || query.isEmpty) return uri;
    return uri.replace(queryParameters: {
      ...uri.queryParameters,
      ...query.map((k, v) => MapEntry(k, '$v')),
    });
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final res = await _send(() => _client.get(_uri(path, query), headers: _headers));
    return _decode(res);
  }

  Future<dynamic> post(String path, {Object? body}) async {
    final res = await _send(
      () => _client.post(_uri(path), headers: _headers, body: body == null ? null : jsonEncode(body)),
    );
    return _decode(res);
  }

  Future<dynamic> patch(String path, {Object? body}) async {
    final res = await _send(
      () => _client.patch(_uri(path), headers: _headers, body: body == null ? null : jsonEncode(body)),
    );
    return _decode(res);
  }

  Future<dynamic> delete(String path) async {
    final res = await _send(() => _client.delete(_uri(path), headers: _headers));
    return _decode(res);
  }

  /// Multipart upload — used for the presentation-upload flow. Returns
  /// the decoded JSON body (expected: `{"uploadId": "..."}`, see README).
  Future<dynamic> uploadFile(
    String path, {
    required String fieldName,
    required String filePath,
    Map<String, String>? fields,
  }) async {
    final request = http.MultipartRequest('POST', _uri(path));
    request.headers.addAll({
      'Accept': 'application/json',
      if (authToken != null) 'Authorization': 'Bearer $authToken',
    });
    if (fields != null) request.fields.addAll(fields);
    request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));

    try {
      final streamed = await _client.send(request).timeout(ApiConfig.requestTimeout);
      final res = await http.Response.fromStream(streamed);
      return _decode(res);
    } on SocketException {
      throw const ApiException('Could not reach the server. Is it running?');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Upload failed: $e');
    }
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      return await call().timeout(ApiConfig.requestTimeout);
    } on SocketException {
      throw const ApiException('Could not reach the server. Is it running?');
    } on HttpException catch (e) {
      throw ApiException(e.message);
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }

  dynamic _decode(http.Response res) {
    final ok = res.statusCode >= 200 && res.statusCode < 300;
    dynamic body;
    try {
      body = res.body.isEmpty ? null : jsonDecode(res.body);
    } catch (_) {
      body = null;
    }

    if (!ok) {
      final message = (body is Map && body['message'] is String)
          ? body['message'] as String
          : 'Request failed with status ${res.statusCode}';
      throw ApiException(message, statusCode: res.statusCode);
    }
    return body;
  }
}
