import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_endpoints.dart';
import '../errors/api_exception.dart';

class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  // ============================================================
  // GET
  // ============================================================

  Future<dynamic> get(
    String endpoint, {
    String? token,
    String? deviceSecret,
  }) async {
    return _send(
      () => _client.get(
        Uri.parse('${ApiEndpoints.baseUrl}$endpoint'),
        headers: _headers(token, deviceSecret: deviceSecret),
      ),
    );
  }

  // ============================================================
  // POST
  // ============================================================

  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
    String? deviceSecret,
  }) async {
    return _send(
      () => _client.post(
        Uri.parse('${ApiEndpoints.baseUrl}$endpoint'),
        headers: _headers(token, deviceSecret: deviceSecret),
        body: jsonEncode(body ?? {}),
      ),
    );
  }

  // ============================================================
  // DELETE
  // ============================================================

  Future<dynamic> delete(
    String endpoint, {
    String? token,
    String? deviceSecret,
  }) async {
    return _send(
      () => _client.delete(
        Uri.parse('${ApiEndpoints.baseUrl}$endpoint'),
        headers: _headers(token, deviceSecret: deviceSecret),
      ),
    );
  }

  // ============================================================
  // SEND REQUEST
  // ============================================================

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request();

      dynamic data;

      if (response.body.isNotEmpty) {
        try {
          data = jsonDecode(response.body);
        } catch (_) {
          data = response.body;
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }

      String message = 'An unexpected error occurred.';

      if (data is Map<String, dynamic>) {
        if (data['message'] is String) {
          message = data['message'] as String;
        }

        if (data['errors'] is Map<String, dynamic>) {
          final errors = data['errors'] as Map<String, dynamic>;

          for (final value in errors.values) {
            if (value is List && value.isNotEmpty) {
              final first = value.first;

              if (first is String) {
                message = first;
                break;
              }
            }
          }
        }
      }

      throw ApiException(message, statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }

      throw const ApiException('Unable to connect to the Webs server.');
    }
  }

  // ============================================================
  // HEADERS
  // ============================================================

  Map<String, String> _headers(String? token, {String? deviceSecret}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',

      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',

      if (deviceSecret != null && deviceSecret.isNotEmpty)
        'X-Webs-Device-Secret': deviceSecret,
    };
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  void dispose() {
    _client.close();
  }
}
