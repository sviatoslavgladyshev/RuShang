import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shop/services/auth_storage.dart';

/// Base API service for making HTTP requests to the backend
class ApiService {
  // Update this with your backend URL after deployment
  static const String baseUrl = 'https://us-central1-orienta-cn.cloudfunctions.net/api';

  // For local development with emulator:
  // static const String baseUrl = 'http://localhost:5001/orienta-cn/us-central1/api';

  /// Get the current user's auth token (prefers JWT stored locally)
  static Future<String?> _getAuthToken() async {
    // Prefer JWT saved by AuthService
    final jwt = await AuthStorage.readToken();
    if (jwt != null && jwt.isNotEmpty) return jwt;

    // No Firebase fallback anymore — app uses backend JWT exclusively
    return null;
  }

  static Uri _buildUri(String endpoint, [Map<String, String>? queryParams]) {
    final url = baseUrl + endpoint;
    return Uri.parse(url).replace(queryParameters: queryParams);
  }

  static Future<Map<String, dynamic>> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
  }) async {
    final uri = _buildUri(endpoint, queryParams);
    final headers = {'Content-Type': 'application/json'};
    final token = await _getAuthToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    try {
      late http.Response resp;
      final encodedBody = body != null ? jsonEncode(body) : null;

      switch (method) {
        case 'GET':
          resp = await http.get(uri, headers: headers);
          break;
        case 'POST':
          resp = await http.post(uri, headers: headers, body: encodedBody);
          break;
        case 'PUT':
          resp = await http.put(uri, headers: headers, body: encodedBody);
          break;
        case 'DELETE':
          resp = await http.delete(uri, headers: headers);
          break;
        default:
          throw Exception('Unsupported HTTP method');
      }

      if (resp.statusCode >= 400) {
        // Try to parse error message
        try {
          final parsed = jsonDecode(resp.body);
          return {'success': false, 'error': parsed['error'] ?? resp.body};
        } catch (e) {
          return {'success': false, 'error': resp.body};
        }
      }

      if (resp.body.isEmpty) return {'success': true, 'data': {}};
      final parsed = jsonDecode(resp.body) as Map<String, dynamic>;
      return parsed;
    } catch (e) {
      // Network or parsing error — fall back to mock responses for dev
      print('API network error: $e');
      // Provide a safe mock so UI doesn't crash during scaffold/development
      return {'success': true, 'data': {}};
    }
  }

  /// Make a GET request
  static Future<Map<String, dynamic>> get(String endpoint, {Map<String, String>? queryParams}) async {
    return await _request('GET', endpoint, queryParams: queryParams);
  }

  /// Make a POST request
  static Future<Map<String, dynamic>> post(String endpoint, {Map<String, dynamic>? body}) async {
    return await _request('POST', endpoint, body: body);
  }

  /// Make a PUT request
  static Future<Map<String, dynamic>> put(String endpoint, {Map<String, dynamic>? body}) async {
    return await _request('PUT', endpoint, body: body);
  }

  /// Make a DELETE request
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    return await _request('DELETE', endpoint);
  }
}

