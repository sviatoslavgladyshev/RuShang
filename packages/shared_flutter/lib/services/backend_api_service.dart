import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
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
  static const bool _useLocalBackend = bool.fromEnvironment(
    'RUSHANG_USE_LOCAL_BACKEND',
    defaultValue: true,
  );
  static const bool _localAuthDisabled = bool.fromEnvironment(
    'RUSHANG_LOCAL_BACKEND_AUTH_DISABLED',
    defaultValue: true,
  );
  static const String _localClientBackendUrl = String.fromEnvironment(
    'RUSHANG_LOCAL_CLIENT_BACKEND_URL',
    defaultValue: '',
  );
  static const String _localBusinessBackendUrl = String.fromEnvironment(
    'RUSHANG_LOCAL_BUSINESS_BACKEND_URL',
    defaultValue: '',
  );
  static const String _localClientUserId = String.fromEnvironment(
    'RUSHANG_LOCAL_CLIENT_USER_ID',
    defaultValue: 'local_client',
  );
  static const String _localBusinessUserId = String.fromEnvironment(
    'RUSHANG_LOCAL_BUSINESS_USER_ID',
    defaultValue: 'local_business',
  );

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
    if (user == null && !_canUseLocalAuth) {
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

    http.Response response;
    try {
      response = await _sendRequest(
        functionName: functionName,
        method: method,
        uri: uri,
        body: encodedBody,
        forceRefreshToken: false,
      );
    } on TimeoutException {
      throw BackendApiException(
        'The request timed out. Check your network connection or try again.',
        statusCode: 408,
        code: 'request-timeout',
      );
    }
    if (response.statusCode == 401) {
      try {
        response = await _sendRequest(
          functionName: functionName,
          method: method,
          uri: uri,
          body: encodedBody,
          forceRefreshToken: true,
        );
      } on TimeoutException {
        throw BackendApiException(
          'The request timed out while refreshing your session. Please try again.',
          statusCode: 408,
          code: 'request-timeout',
        );
      }
    }

    return _decodeResponse(response);
  }

  static Future<http.Response> _sendRequest({
    required String functionName,
    required String method,
    required Uri uri,
    String? body,
    required bool forceRefreshToken,
  }) async {
    final user = FirebaseBackendService.auth.currentUser;
    if (user == null && !_canUseLocalAuth) {
      throw BackendApiException(
          AppLocalizationsCurrent.instance.authenticationRequired,
          icon: HugeIcons.strokeRoundedAlert02);
    }

    final token = user == null
        ? 'local-dev-token'
        : await user.getIdToken(forceRefreshToken);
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
    if (_canUseLocalAuth) {
      final isBusiness = functionName == _businessFunction;
      headers['X-Local-User-Id'] =
          isBusiness ? _localBusinessUserId : _localClientUserId;
      headers['X-Local-Account-Type'] = isBusiness ? 'business' : 'individual';
    }

    // Local backends are expected to respond quickly; production Cloud Function
    // cold-starts can take a few seconds.  Cap both to prevent indefinite hangs.
    const timeout = Duration(seconds: 30);

    switch (method.toUpperCase()) {
      case 'GET':
        return http.get(uri, headers: headers).timeout(timeout);
      case 'POST':
        return http.post(uri, headers: headers, body: body).timeout(timeout);
      case 'PUT':
        return http.put(uri, headers: headers, body: body).timeout(timeout);
      case 'PATCH':
        return http.patch(uri, headers: headers, body: body).timeout(timeout);
      case 'DELETE':
        return http.delete(uri, headers: headers).timeout(timeout);
      default:
        throw BackendApiException('Unsupported HTTP method: $method');
    }
  }

  static Uri _buildUri({
    required String functionName,
    required String path,
    Map<String, dynamic>? queryParameters,
  }) {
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

    if (_useLocalBackend) {
      final baseUrl = _localBackendBaseUrl(functionName);
      final baseUri = Uri.parse(baseUrl);
      final basePath = baseUri.path.endsWith('/')
          ? baseUri.path.substring(0, baseUri.path.length - 1)
          : baseUri.path;
      return baseUri.replace(
        path: '$basePath$normalizedPath',
        queryParameters: filteredQuery.isEmpty ? null : filteredQuery,
      );
    }

    final projectId = Firebase.app().options.projectId;
    if (projectId.isEmpty) {
      throw BackendApiException('Firebase project configuration is missing');
    }

    return Uri.https(
      '$_region-$projectId.cloudfunctions.net',
      '/$functionName$normalizedPath',
      filteredQuery.isEmpty ? null : filteredQuery,
    );
  }

  static bool get _canUseLocalAuth => _useLocalBackend && _localAuthDisabled;

  static String _localBackendBaseUrl(String functionName) {
    if (functionName == _businessFunction &&
        _localBusinessBackendUrl.trim().isNotEmpty) {
      return _localBusinessBackendUrl.trim();
    }
    if (functionName == _clientFunction &&
        _localClientBackendUrl.trim().isNotEmpty) {
      return _localClientBackendUrl.trim();
    }

    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : 'localhost';
    final port = functionName == _businessFunction ? 5002 : 5001;
    return 'http://$host:$port';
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
            'Start the local backend or verify the endpoint path.',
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
