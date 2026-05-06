import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;
import 'package:hugeicons/hugeicons.dart';
import 'package:expandly/core/http_json.dart';
import 'package:expandly/l10n/app_localizations_current.dart';
import 'package:expandly/services/firebase_backend_service.dart';

class BackendApiException implements Exception {
  BackendApiException(this.message,
      {this.statusCode, this.code, this.details, this.icon});

  final String message;
  final int? statusCode;
  final String? code;
  final dynamic details;
  final List<List<dynamic>>? icon;

  @override
  String toString() => message;
}

class BackendApiService {
  static const String _region = 'asia-east2';
  static const String _clientFunction = 'clientApi';
  static const String _businessFunction = 'businessApi';

  static Future<Map<String, dynamic>> getClient(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return _request(
      functionName: _clientFunction,
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
    );
  }

  static Future<Map<String, dynamic>> postClient(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) {
    return _request(
      functionName: _clientFunction,
      method: 'POST',
      path: path,
      body: body,
      queryParameters: queryParameters,
    );
  }

  static Future<Map<String, dynamic>> putBusiness(
    String path, {
    Map<String, dynamic>? body,
  }) {
    return _request(
      functionName: _businessFunction,
      method: 'PUT',
      path: path,
      body: body,
    );
  }

  static Future<Map<String, dynamic>> getBusiness(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return _request(
      functionName: _businessFunction,
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
    );
  }

  static Future<Map<String, dynamic>> postBusiness(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) {
    return _request(
      functionName: _businessFunction,
      method: 'POST',
      path: path,
      body: body,
      queryParameters: queryParameters,
    );
  }

  static Future<Map<String, dynamic>> patchBusiness(
    String path, {
    Map<String, dynamic>? body,
  }) {
    return _request(
      functionName: _businessFunction,
      method: 'PATCH',
      path: path,
      body: body,
    );
  }

  static Future<Map<String, dynamic>> deleteBusiness(String path) {
    return _request(
      functionName: _businessFunction,
      method: 'DELETE',
      path: path,
    );
  }

  static Future<Map<String, dynamic>> deleteClient(String path) {
    return _request(
      functionName: _clientFunction,
      method: 'DELETE',
      path: path,
    );
  }

  static Future<Map<String, dynamic>> _request({
    required String functionName,
    required String method,
    required String path,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    final user = FirebaseBackendService.auth.currentUser;
    if (user == null) {
      throw BackendApiException(
          AppLocalizationsCurrent.instance.authenticationRequired,
          icon: HugeIcons.strokeRoundedAlert02);
    }

    final uri = _buildUri(
      functionName: functionName,
      path: path,
      queryParameters: queryParameters,
    );
    final encodedBody = body == null ? null : jsonEncode(body);

    http.Response response = await _sendRequest(
      method: method,
      uri: uri,
      body: encodedBody,
      forceRefreshToken: false,
    );
    if (response.statusCode == 401) {
      response = await _sendRequest(
        method: method,
        uri: uri,
        body: encodedBody,
        forceRefreshToken: true,
      );
    }

    return _decodeResponse(response);
  }

  static Future<http.Response> _sendRequest({
    required String method,
    required Uri uri,
    String? body,
    required bool forceRefreshToken,
  }) async {
    final user = FirebaseBackendService.auth.currentUser;
    if (user == null) {
      throw BackendApiException(
          AppLocalizationsCurrent.instance.authenticationRequired,
          icon: HugeIcons.strokeRoundedAlert02);
    }

    final token = await user.getIdToken(forceRefreshToken);
    if (token == null || token.isEmpty) {
      throw BackendApiException(
          AppLocalizationsCurrent.instance.authenticationTokenUnavailable,
          icon: HugeIcons.strokeRoundedAlert02);
    }

    final headers = <String, String>{
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    switch (method.toUpperCase()) {
      case 'GET':
        return http.get(uri, headers: headers);
      case 'POST':
        return http.post(uri, headers: headers, body: body);
      case 'PUT':
        return http.put(uri, headers: headers, body: body);
      case 'PATCH':
        return http.patch(uri, headers: headers, body: body);
      case 'DELETE':
        return http.delete(uri, headers: headers);
      default:
        throw BackendApiException('Unsupported HTTP method: $method');
    }
  }

  static Uri _buildUri({
    required String functionName,
    required String path,
    Map<String, dynamic>? queryParameters,
  }) {
    final projectId = Firebase.app().options.projectId;
    if (projectId.isEmpty) {
      throw BackendApiException('Firebase project configuration is missing');
    }

    final trimmedPath = path.trim();
    if (trimmedPath.isEmpty) {
      throw BackendApiException('Backend endpoint path is empty');
    }

    // Defensively normalize accidental spaces around slashes from callers.
    final cleanedPath = trimmedPath
        .replaceAll(RegExp(r'\s*/\s*'), '/')
        .replaceAll(RegExp(r'/{2,}'), '/');
    final normalizedPath =
        cleanedPath.startsWith('/') ? cleanedPath : '/$cleanedPath';
    final filteredQuery = <String, String>{};
    queryParameters?.forEach((key, value) {
      if (value != null && value.toString().trim().isNotEmpty) {
        filteredQuery[key] = value.toString();
      }
    });

    return Uri.https(
      '$_region-$projectId.cloudfunctions.net',
      '/$functionName$normalizedPath',
      filteredQuery.isEmpty ? null : filteredQuery,
    );
  }

  static Map<String, dynamic> _decodeResponse(http.Response response) {
    final bodyText = response.body.trim();
    Map<String, dynamic> decoded = const <String, dynamic>{};

    if (bodyText.isNotEmpty) {
      try {
        final dynamic body = HttpJson.decode(
          bodyText,
          context: 'Backend API ${response.request?.url.path ?? 'response'}',
        );
        if (body is Map<String, dynamic>) {
          decoded = body;
        } else {
          decoded = <String, dynamic>{'data': body};
        }
      } on FormatException catch (error) {
        if (response.statusCode == 404) {
          throw BackendApiException(
            'Backend endpoint not found. '
            'Deploy Firebase Functions codebases and verify region/function names.',
            statusCode: response.statusCode,
          );
        }
        if (response.statusCode >= 200 && response.statusCode < 300) {
          throw BackendApiException(error.message);
        }
        decoded = <String, dynamic>{'message': error.message};
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final authMessage = response.statusCode == 401
        ? 'Your session expired. Please sign in again.'
        : null;

    throw BackendApiException(
      authMessage ??
          decoded['message'] as String? ??
          decoded['error'] as String? ??
          'Request failed with status ${response.statusCode}',
      statusCode: response.statusCode,
      code: decoded['code'] as String?,
      details: decoded['details'],
    );
  }
}
