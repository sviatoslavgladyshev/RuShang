import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:shop/services/auth_storage.dart';

class ApiService {
  static String get baseUrl =>
      dotenv.env['ALIBABA_BACKEND_URL'] ??
      'https://api-npfxjdjidh.cn-hangzhou.fcapp.run';

  static Future<String?> _getAuthToken() async {
    final jwt = await AuthStorage.readToken();
    if (jwt != null && jwt.isNotEmpty) return jwt;
    return null;
  }

  static Uri _buildUri(String endpoint, [Map<String, String>? queryParams]) {
    return Uri.parse(baseUrl + endpoint).replace(queryParameters: queryParams);
  }

  static Future<Map<String, dynamic>> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
  }) async {
    final uri = _buildUri(endpoint, queryParams);
    final headers = <String, String>{'Content-Type': 'application/json'};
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
      print('API error ($method $endpoint): $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> get(String endpoint,
      {Map<String, String>? queryParams}) async {
    return await _request('GET', endpoint, queryParams: queryParams);
  }

  static Future<Map<String, dynamic>> post(String endpoint,
      {Map<String, dynamic>? body}) async {
    return await _request('POST', endpoint, body: body);
  }

  static Future<Map<String, dynamic>> put(String endpoint,
      {Map<String, dynamic>? body}) async {
    return await _request('PUT', endpoint, body: body);
  }

  static Future<Map<String, dynamic>> delete(String endpoint) async {
    return await _request('DELETE', endpoint);
  }
}
