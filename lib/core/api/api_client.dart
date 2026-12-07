import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/token_store.dart';
import 'api_exception.dart';

/// Single HTTP boundary. Repositories never handle session tokens.
class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    required this._tokens,
    this.basePath = '',
    this.onUnauthorized,
  });

  factory ApiClient.withDefaultClient({
    required String host,
    required TokenStore tokens,
    String basePath = '',
    Future<void> Function()? onUnauthorized,
  }) => ApiClient(
    http.Client(),
    host: host,
    tokens: tokens,
    basePath: basePath,
    onUnauthorized: onUnauthorized,
  );

  final http.Client _client;
  final String host;
  final String basePath;
  final TokenStore _tokens;
  final Future<void> Function()? onUnauthorized;

  Future<dynamic> getJson(
    String path, {
    Map<String, String>? query,
    bool authenticated = false,
  }) => _request('GET', path, query: query, authenticated: authenticated);

  Future<dynamic> postJson(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = true,
  }) => _request('POST', path, body: body, authenticated: authenticated);

  Future<dynamic> putJson(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = true,
  }) => _request('PUT', path, body: body, authenticated: authenticated);

  Future<dynamic> deleteJson(String path, {bool authenticated = true}) =>
      _request('DELETE', path, authenticated: authenticated);

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    bool authenticated = false,
  }) async {
    final fullPath =
        '${basePath.replaceAll(RegExp(r'/$'), '')}/${path.replaceFirst(RegExp(r'^/'), '')}';
    final uri = Uri.https(host, fullPath, query);
    final token = authenticated ? await _tokens.readToken() : null;
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
    final timer = Stopwatch()..start();
    int? status;
    try {
      final future = switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'POST' => _client.post(uri, headers: headers, body: jsonEncode(body)),
        'PUT' => _client.put(uri, headers: headers, body: jsonEncode(body)),
        'DELETE' => _client.delete(uri, headers: headers),
        _ => throw const RequestException('Unsupported HTTP method'),
      };
      final response = await future.timeout(const Duration(seconds: 10));
      status = response.statusCode;
      final unauthorized = onUnauthorized;
      if (status == 401 && unauthorized != null) await unauthorized();
      _check(response);
      if (method == 'POST' && status != 201) {
        throw RequestException('Expected 201 Created, got $status');
      }
      if (method == 'DELETE' && status != 200 && status != 204) {
        throw RequestException('Expected 200 or 204 on DELETE, got $status');
      }
      if (response.body.trim().isEmpty) return null;
      try {
        return jsonDecode(response.body);
      } on FormatException catch (error) {
        throw BadResponseException('$path: invalid JSON ($error)');
      }
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } finally {
      timer.stop();
      if (kDebugMode) {
        developer.log(
          '$method ${uri.path} ${status ?? 'network-error'} ${timer.elapsedMilliseconds}ms',
          name: 'api',
        );
      }
    }
  }

  void _check(http.Response response) {
    final code = response.statusCode;
    if (code == 401) throw const UnauthorizedException();
    if (code == 404) throw const NotFoundException();
    if (code >= 500) throw ServerException(code);
    if (code >= 400) throw RequestException('Request failed ($code)');
    if (code < 200 || code >= 300) {
      throw RequestException('Unexpected status ($code)');
    }
  }
}
