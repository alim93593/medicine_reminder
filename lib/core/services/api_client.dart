import 'dart:convert';

import 'package:http/http.dart' as http;

import 'logger_service.dart';

class ApiClient {
  final http.Client _client;
  final LoggerService _logger;

  ApiClient({required http.Client client, LoggerService? logger})
    : _client = client,
      _logger = logger ?? LoggerService();

  Future<Map<String, dynamic>> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    _logger.info('GET $url');
    final response = await _client.get(Uri.parse(url), headers: headers);
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> post(
    String url, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    _logger.info('POST $url');
    final response = await _client.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json', ...?headers},
      body: body != null ? jsonEncode(body) : null,
    );
    return _handleResponse(response);
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    _logger.error('API Error: ${response.statusCode} ${response.body}');
    throw ApiException(response.statusCode, response.body);
  }

  void dispose() => _client.close();
}

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}
