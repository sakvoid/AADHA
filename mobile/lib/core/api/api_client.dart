import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_failure.dart';

class AadhaApiClient {
  AadhaApiClient({
    required this.baseUri,
    required this.tokenProvider,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final Uri baseUri;
  final String? Function() tokenProvider;
  final http.Client _client;

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? query}) async {
    final uri = baseUri.replace(
      path: '${baseUri.path.replaceFirst(RegExp(r'/$'), '')}$path',
      queryParameters: query,
    );
    final response = await _client.get(uri, headers: _headers());
    return _decode(response);
  }

  Future<Map<String, dynamic>> send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = baseUri.replace(
      path: '${baseUri.path.replaceFirst(RegExp(r'/$'), '')}$path',
    );
    final headers = _headers();
    final encoded = body == null ? null : jsonEncode(body);
    final response = switch (method) {
      'POST' => await _client.post(uri, headers: headers, body: encoded),
      'PUT' => await _client.put(uri, headers: headers, body: encoded),
      'PATCH' => await _client.patch(uri, headers: headers, body: encoded),
      'DELETE' => await _client.delete(uri, headers: headers, body: encoded),
      _ => throw ArgumentError('Unsupported HTTP method: $method'),
    };
    return _decode(response);
  }

  Map<String, String> _headers() {
    final token = tokenProvider();
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _decode(http.Response response) {
    final body = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiFailure(
        response.statusCode,
        body['code'] as String? ?? 'unavailable',
      );
    }
    return body;
  }
}
