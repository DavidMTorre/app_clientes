import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/core_api_config.dart';

class CoreHttpResponse {
  const CoreHttpResponse({
    required this.statusCode,
    required this.body,
  });

  final int statusCode;
  final String body;

  Map<String, dynamic>? get jsonBody {
    if (body.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    return null;
  }
}

class CoreHttpClient {
  CoreHttpClient({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? CoreApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  String get baseUrl => _baseUrl;

  Future<CoreHttpResponse> postJson(
    String path, {
    required Map<String, dynamic> body,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final response = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            ...?headers,
          },
          body: jsonEncode(body),
        )
        .timeout(timeout);

    return CoreHttpResponse(
      statusCode: response.statusCode,
      body: response.body,
    );
  }

  Future<CoreHttpResponse> getJson(
    String path, {
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final response = await _client
        .get(
          uri,
          headers: {
            'Accept': 'application/json',
            ...?headers,
          },
        )
        .timeout(timeout);

    return CoreHttpResponse(
      statusCode: response.statusCode,
      body: response.body,
    );
  }

  void close() {
    _client.close();
  }
}
