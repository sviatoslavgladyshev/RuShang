import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop/services/api_service.dart';

class UserService {
  /// Save user data via backend API (PUT /users/me)
  static Future<String> saveUserData({
    required String firstName,
    required String language,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final body = <String, dynamic>{
        'firstName': firstName,
        'language': language,
      };
      if (additionalData != null) body.addAll(additionalData);

      final resp = await ApiService.put('/users/me', body: body);
      if (resp['success'] == true && resp['data'] != null) {
        return resp['data']['id'] as String? ?? '';
      }
      throw Exception('Failed to save user data');
    } catch (e) {
      throw Exception('Failed to save user data: $e');
    }
  }

  /// Get current user's language preference
  /// First checks SharedPreferences, then falls back to device locale
  static Future<String> getCurrentLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageCode = prefs.getString('language_code');

      if (languageCode != null) {
        return languageCode;
      }

      return 'en'; // Default fallback
    } catch (e) {
      return 'en'; // Default fallback on error
    }
  }

  /// Update user's language preference (persist locally and on server)
  static Future<void> updateUserLanguage(String languageCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language_code', languageCode);

      // Update on backend as well
      await ApiService.put('/users/me', body: {'language': languageCode});
    } catch (e) {
      throw Exception('Failed to update user language: $e');
    }
  }

  /// Get user data from backend
  static Future<Map<String, dynamic>?> getUserData() async {
    try {
      final resp = await ApiService.get('/users/me');
      if (resp['success'] == true && resp['data'] != null) return resp['data'] as Map<String, dynamic>;
      return null;
    } catch (e) {
      throw Exception('Failed to get user data: $e');
    }
  }

  /// Update user's profile image URL
  static Future<void> updateProfileImageUrl(String imageUrl) async {
    try {
      await ApiService.put('/users/me', body: {'profileImageUrl': imageUrl});
    } catch (e) {
      throw Exception('Failed to update profile image: $e');
    }
  }

  /// Get user data by user ID (for viewing other users' profiles)
  static Future<Map<String, dynamic>?> getUserDataById(String userId) async {
    try {
      final resp = await ApiService.get('/users/$userId');
      if (resp['success'] == true && resp['data'] != null) return resp['data'] as Map<String, dynamic>;
      return null;
    } catch (e) {
      throw Exception('Failed to get user data: $e');
    }
  }
}


