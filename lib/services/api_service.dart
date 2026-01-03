import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

/// Base API service for making HTTP requests to the backend
class ApiService {
  // Update this with your Firebase Functions URL after deployment
  static const String baseUrl = 'https://us-central1-orienta-cn.cloudfunctions.net/api';
  
  // For local development with emulator:
  // static const String baseUrl = 'http://localhost:5001/orienta-cn/us-central1/api';

  /// Get the current user's auth token
  /// Forces refresh to ensure we have a valid token
  static Future<String?> _getAuthToken({bool forceRefresh = false}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      print('API: No current user found');
      return null;
    }
    try {
      final token = await user.getIdToken(forceRefresh);
      if (token == null || token.isEmpty) {
        print('API: Failed to get token');
        return null;
      }
      return token;
    } catch (e) {
      print('API: Error getting token: $e');
      // Try to refresh the token
      try {
        await user.getIdToken(true);
        return await user.getIdToken();
      } catch (refreshError) {
        print('API: Error refreshing token: $refreshError');
        return null;
      }
    }
  }

  /// Make a GET request
  static Future<Map<String, dynamic>> get(String endpoint, {Map<String, String>? queryParams}) async {
    try {
      final token = await _getAuthToken();
      
      var uri = Uri.parse('$baseUrl$endpoint');
      if (queryParams != null && queryParams.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      return _handleResponse(response);
    } catch (e) {
      print('API GET error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Make a POST request
  static Future<Map<String, dynamic>> post(String endpoint, {Map<String, dynamic>? body}) async {
    try {
      // Force token refresh for POST requests to ensure we have a valid token
      final token = await _getAuthToken(forceRefresh: true);
      if (token == null) {
        return {
          'success': false,
          'error': 'Authentication required. Please log in again.',
          'authError': true,
        };
      }
      
      final url = '$baseUrl$endpoint';
      
      print('API POST: $url');
      if (body != null) {
        print('API POST body: ${jsonEncode(body)}');
      }

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: body != null ? jsonEncode(body) : null,
      );

      print('API POST response status: ${response.statusCode}');
      
      // If we get 401, try refreshing token once more
      if (response.statusCode == 401) {
        print('API: Got 401, attempting token refresh...');
        final refreshedToken = await _getAuthToken(forceRefresh: true);
        if (refreshedToken != null && refreshedToken != token) {
          // Retry with new token
          final retryResponse = await http.post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $refreshedToken',
            },
            body: body != null ? jsonEncode(body) : null,
          );
          return _handleResponse(retryResponse);
        }
      }

      return _handleResponse(response);
    } catch (e) {
      print('API POST error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Make a PUT request
  static Future<Map<String, dynamic>> put(String endpoint, {Map<String, dynamic>? body}) async {
    try {
      final token = await _getAuthToken();

      final response = await http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: body != null ? jsonEncode(body) : null,
      );

      return _handleResponse(response);
    } catch (e) {
      print('API PUT error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Make a DELETE request
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final token = await _getAuthToken();

      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      return _handleResponse(response);
    } catch (e) {
      print('API DELETE error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Handle HTTP response
  static Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      // Check if response is HTML (likely an error page)
      if (response.headers['content-type']?.contains('text/html') == true ||
          response.body.trim().startsWith('<')) {
        return {
          'success': false,
          'error': 'Server returned HTML instead of JSON. Status: ${response.statusCode}. URL may be incorrect or endpoint not found.',
          'statusCode': response.statusCode,
          'body': response.body.length > 200 ? response.body.substring(0, 200) : response.body,
        };
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      } else {
        // Check for authentication errors
        if (response.statusCode == 401) {
          // User token is invalid or user was deleted
          // Sign out the user
          FirebaseAuth.instance.signOut();
          return {
            'success': false,
            'error': data['error'] ?? 'Authentication failed. Please log in again.',
            'statusCode': response.statusCode,
            'authError': true,
          };
        }
        
        return {
          'success': false,
          'error': data['error'] ?? 'Request failed with status ${response.statusCode}',
          'statusCode': response.statusCode,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to parse response: $e. Status: ${response.statusCode}. Body: ${response.body.length > 200 ? response.body.substring(0, 200) : response.body}',
        'statusCode': response.statusCode,
      };
    }
  }
}

