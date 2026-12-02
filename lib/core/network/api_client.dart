import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../constants/api_endpoints.dart';
import 'api_logger.dart';
import 'token_storage.dart';

/// Lightweight HTTP wrapper with auto-auth, multipart support, and token refresh.
class ApiClient {
  ApiClient._();

  static final http.Client _client = http.Client();

  static Map<String, String> _headers({
    bool withAuth = true,
    bool isJson = true,
  }) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    if (isJson) headers['Content-Type'] = 'application/json';
    if (withAuth) {
      final token = TokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  static Uri _uri(String path, [Map<String, dynamic>? query]) {
    final base = Uri.parse('${ApiEndpoints.baseUrl}$path');
    if (query == null || query.isEmpty) return base;
    final clean = <String, String>{};
    query.forEach((k, v) {
      if (v != null && v.toString().isNotEmpty) clean[k] = v.toString();
    });
    return base.replace(queryParameters: clean.isEmpty ? null : clean);
  }

  static Future<ApiResponse> get(
    String path, {
    Map<String, dynamic>? query,
    bool withAuth = true,
  }) async {
    final uri = _uri(path, query);
    return _send(
      'GET',
      uri,
      withAuth: withAuth,
      sendFn: () => _client.get(uri, headers: _headers(withAuth: withAuth)),
    );
  }

  static Future<ApiResponse> post(
    String path, {
    Map<String, dynamic>? body,
    bool withAuth = true,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final uri = _uri(path);
    return _send(
      'POST',
      uri,
      withAuth: withAuth,
      timeout: timeout,
      body: body,
      sendFn: () => _client.post(
        uri,
        headers: _headers(withAuth: withAuth),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  static Future<ApiResponse> patch(
    String path, {
    Map<String, dynamic>? body,
    bool withAuth = true,
  }) async {
    final uri = _uri(path);
    return _send(
      'PATCH',
      uri,
      body: body,
      withAuth: withAuth,
      sendFn: () => _client.patch(
        uri,
        headers: _headers(withAuth: withAuth),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  static Future<ApiResponse> delete(
    String path, {
    Map<String, dynamic>? body,
    bool withAuth = true,
  }) async {
    final uri = _uri(path);
    return _send(
      'DELETE',
      uri,
      body: body,
      withAuth: withAuth,
      sendFn: () => _client.delete(
        uri,
        headers: _headers(withAuth: withAuth),
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  static Future<ApiResponse> multipart(
    String method,
    String path, {
    Map<String, String>? fields,
    String? fileField,
    String? filePath,
    List<int>? fileBytes,
    String? fileName,
    bool withAuth = true,
  }) async {
    final uri = _uri(path);
    ApiLogger.request(method, uri, body: fields);
    try {
      Future<http.Response> execute() async {
        final req = http.MultipartRequest(method, uri);
        req.headers.addAll(_headers(withAuth: withAuth, isJson: false));
        if (fields != null) req.fields.addAll(fields);
        if (fileField != null && fileBytes != null && fileBytes.isNotEmpty) {
          final resolvedName = fileName ?? 'avatar.jpg';
          req.files.add(
            http.MultipartFile.fromBytes(
              fileField,
              fileBytes,
              filename: resolvedName,
              contentType: _mediaTypeForName(resolvedName),
            ),
          );
        } else if (fileField != null && filePath != null && filePath.isNotEmpty) {
          req.files.add(
            await http.MultipartFile.fromPath(
              fileField,
              filePath,
              contentType: _mediaTypeForName(filePath),
            ),
          );
        }
        final streamed = await _client.send(req);
        return http.Response.fromStream(streamed);
      }

      var res = await execute();
      if (res.statusCode == 401 && withAuth && await refreshToken()) {
        res = await execute();
      }
      return _parseResponse(res);
    } catch (e) {
      ApiLogger.error('$method $path failed', e);
      return ApiResponse.failure('Connection error: $e');
    }
  }

  static MediaType _mediaTypeForName(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.pdf')) return MediaType('application', 'pdf');
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    return MediaType('image', 'jpeg');
  }

  static Future<ApiResponse> _send(
    String method,
    Uri uri, {
    Object? body,
    required bool withAuth,
    Duration timeout = const Duration(seconds: 10),
    required Future<http.Response> Function() sendFn,
  }) async {
    ApiLogger.request(method, uri, body: body);
    try {
      var res = await sendFn().timeout(timeout);
      if (res.statusCode == 401 && withAuth && await refreshToken()) {
        res = await sendFn().timeout(timeout);
      }
      return _parseResponse(res);
    } catch (e) {
      ApiLogger.error('$method ${uri.path} failed', e);
      return ApiResponse.failure('Connection error: $e');
    }
  }

  static Future<bool> refreshToken() async {
    final refresh = TokenStorage.getRefreshToken();
    if (refresh == null || refresh.isEmpty) return false;
    final uri = _uri(ApiEndpoints.refreshToken);
    ApiLogger.request('POST', uri, body: {'refreshToken': '***'});
    try {
      final res = await _client.post(
        uri,
        headers: _headers(withAuth: false),
        body: jsonEncode({'refreshToken': refresh}),
      );
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 200 && json['success'] == true) {
        final data = json['data'] as Map<String, dynamic>;
        await TokenStorage.saveTokens(
          accessToken: data['accessToken'] as String,
          refreshToken: (data['refreshToken'] as String?) ?? refresh,
        );
        ApiLogger.response(res.statusCode, uri, 'Token refreshed');
        return true;
      }
      return false;
    } catch (e) {
      ApiLogger.error('Token refresh failed', e);
      return false;
    }
  }

  static ApiResponse _parseResponse(http.Response res) {
    ApiLogger.response(res.statusCode, res.request!.url, res.body);
    try {
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      return ApiResponse(
        statusCode: res.statusCode,
        success: json['success'] == true,
        message: (json['message'] as String?) ?? '',
        code: json['code'] as String?,
        data: json['data'],
        meta: json['meta'] as Map<String, dynamic>?,
      );
    } catch (_) {
      return ApiResponse(
        statusCode: res.statusCode,
        success: res.statusCode >= 200 && res.statusCode < 300,
        message: res.body,
      );
    }
  }
}

/// Simple wrapper for every API response.
class ApiResponse {
  final int statusCode;
  final bool success;
  final String message;
  final String? code;
  final dynamic data;
  final Map<String, dynamic>? meta;

  const ApiResponse({
    required this.statusCode,
    required this.success,
    required this.message,
    this.code,
    this.data,
    this.meta,
  });

  factory ApiResponse.failure(String message) =>
      ApiResponse(statusCode: 0, success: false, message: message);
}
