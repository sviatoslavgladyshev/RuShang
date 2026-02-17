import 'package:shop/services/api_service.dart';

/// Service for handling user registration and authentication with the API
/// TODO: Backend authentication disabled for development - all methods return mock data
class AuthApiService {
  /// Register a new individual user (server-side email/password)
  static Future<Map<String, dynamic>> registerEmail({
    required String email,
    required String password,
    required String firstName,
    String? lastName,
    String? phone,
  }) async {
    try {
      final response = await ApiService.post('/auth/register', body: {
        'email': email,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
      });

      return response;
    } catch (e) {
      print('Error registering (email): $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Login using server-side email/password
  static Future<Map<String, dynamic>> loginEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiService.post('/auth/login', body: {
        'email': email,
        'password': password,
      });
      return response;
    } catch (e) {
      print('Error logging in (email): $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Register a new individual user (original placeholder kept for compatibility)
  static Future<Map<String, dynamic>> registerIndividual({
    required String email,
    required String firstName,
    String? lastName,
    String? phone,
    String? profileImageUrl,
  }) async {
    try {
      final response = await ApiService.post('/users/register', body: {
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'profileImageUrl': profileImageUrl,
      });

      return response;
    } catch (e) {
      print('Error registering individual: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Register a new business user
  static Future<Map<String, dynamic>> registerBusiness({
    required String email,
    required String firstName,
    String? lastName,
    String? phone,
    required String businessName,
    required String businessCategory,
    String? businessDescription,
    String? businessAddress,
    String? businessPhone,
    String? businessWebsite,
    String? businessImage,
    String? targetAudience,
    String? telegram,
    String? wechat,
    String? whatsapp,
    String? instagram,
    List<String>? companyPhotos,
    String? availability,
  }) async {
    try {
      final response = await ApiService.post('/users/register-business', body: {
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'businessName': businessName,
        'businessCategory': businessCategory,
        'businessDescription': businessDescription,
        'businessAddress': businessAddress,
        'businessPhone': businessPhone,
        'businessWebsite': businessWebsite,
        'businessImage': businessImage,
        'targetAudience': targetAudience,
        'telegram': telegram,
        'wechat': wechat,
        'whatsapp': whatsapp,
        'instagram': instagram,
        'companyPhotos': companyPhotos,
        'availability': availability,
      });

      return response;
    } catch (e) {
      print('Error registering business: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Upgrade an individual account to a business account
  static Future<Map<String, dynamic>> upgradeToBusiness({
    required String businessName,
    required String businessCategory,
    String? businessDescription,
    String? businessAddress,
    String? businessPhone,
    String? businessWebsite,
    String? businessImage,
  }) async {
    try {
      final response = await ApiService.post('/users/upgrade-to-business', body: {
        'businessName': businessName,
        'businessCategory': businessCategory,
        'businessDescription': businessDescription,
        'businessAddress': businessAddress,
        'businessPhone': businessPhone,
        'businessWebsite': businessWebsite,
        'businessImage': businessImage,
      });

      return response;
    } catch (e) {
      print('Error upgrading to business: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Get current user profile
  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await ApiService.get('/users/me');
      return response;
    } catch (e) {
      print('Error getting profile: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Get business dashboard
  static Future<Map<String, dynamic>> getDashboard() async {
    try {
      final response = await ApiService.get('/users/me/dashboard');
      return response;
    } catch (e) {
      print('Error getting dashboard: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Get user statistics
  static Future<Map<String, dynamic>> getStats({String type = 'user'}) async {
    try {
      final response = await ApiService.get('/users/me/stats', queryParams: {'type': type});
      return response;
    } catch (e) {
      print('Error getting stats: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Update user profile
  static Future<Map<String, dynamic>> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? profileImageUrl,
    Map<String, dynamic>? location,
    Map<String, dynamic>? preferences,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (firstName != null) body['firstName'] = firstName;
      if (lastName != null) body['lastName'] = lastName;
      if (phone != null) body['phone'] = phone;
      if (profileImageUrl != null) body['profileImageUrl'] = profileImageUrl;
      if (location != null) body['location'] = location;
      if (preferences != null) body['preferences'] = preferences;

      final response = await ApiService.put('/users/me', body: body);
      return response;
    } catch (e) {
      print('Error updating profile: $e');
      return {'success': false, 'error': e.toString()};
    }
  }
}

