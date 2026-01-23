import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

/// Base API service for making HTTP requests to the backend
/// TODO: Backend API disabled for development - all methods return mock data
class ApiService {
  // Update this with your Firebase Functions URL after deployment
  // TODO: Disabled for development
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

  /// Determine if endpoint returns a single object or a list
  static dynamic _getMockData(String endpoint) {
    // Endpoints that return single objects (Map)
    if (endpoint.contains('/messages/') || 
        endpoint.contains('/service-requests/') ||
        (endpoint.contains('/business-offers/') && !endpoint.endsWith('/my')) ||
        (endpoint.contains('/b2b-offers/') && !endpoint.endsWith('/b2b-offers')) ||
        endpoint.contains('/users/')) {
      return {};
    }
    // Default: return empty list for collection endpoints
    return [];
  }

  /// Make a GET request
  static Future<Map<String, dynamic>> get(String endpoint, {Map<String, String>? queryParams}) async {
    // TODO: Backend disabled for development - returning empty response
    print('⚠️ API GET disabled: $endpoint');
    return {'success': true, 'data': _getMockData(endpoint)};
  }

  /// Make a POST request
  static Future<Map<String, dynamic>> post(String endpoint, {Map<String, dynamic>? body}) async {
    // TODO: Backend disabled for development - returning success
    print('⚠️ API POST disabled: $endpoint');
    return {'success': true, 'data': {}};
  }

  /// Make a PUT request
  static Future<Map<String, dynamic>> put(String endpoint, {Map<String, dynamic>? body}) async {
    // TODO: Backend disabled for development - returning success
    print('⚠️ API PUT disabled: $endpoint');
    return {'success': true, 'data': {}};
  }

  /// Make a DELETE request
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    // TODO: Backend disabled for development - returning success
    print('⚠️ API DELETE disabled: $endpoint');
    return {'success': true, 'data': {}};
  }

  // Original methods below (disabled)
  /*
  All HTTP methods and helpers disabled for development.
  Backend API is not being called.
  */
}

