import 'dart:convert';
import 'package:shop/services/api_service.dart';
import 'package:shop/services/auth_api_service.dart';
import 'package:shop/services/auth_storage.dart';

class AuthService {
  /// Send OTP to phone using backend
  static Future<bool> sendOtp(String phone) async {
    try {
      final resp = await ApiService.post('/auth/send-otp', body: {'phone': phone});
      return resp['success'] == true;
    } catch (e) {
      // Fallback to mock behaviour in development
      print('AuthService.sendOtp (mock fallback): $e');
      return true;
    }
  }

  /// Verify OTP; saves JWT token on success
  static Future<bool> verifyOtp(String phone, String code) async {
    try {
      final resp = await ApiService.post('/auth/verify-otp', body: {'phone': phone, 'code': code});
      if (resp['success'] == true && resp['data'] != null && resp['data']['token'] != null) {
        final token = resp['data']['token'] as String;
        await AuthStorage.saveToken(token);
        return true;
      }
      return false;
    } catch (e) {
      print('AuthService.verifyOtp (mock fallback): $e');
      // Mock fallback: store a fake token so UI can continue during scaffold
      await AuthStorage.saveToken('dev-mock-token');
      return true;
    }
  }

  /// Login with email/password using backend
  static Future<bool> loginWithEmail(String email, String password) async {
    try {
      final resp = await AuthApiService.loginEmail(email: email, password: password);
      if (resp['success'] == true && resp['data'] != null && resp['data']['token'] != null) {
        final token = resp['data']['token'] as String;
        await AuthStorage.saveToken(token);
        return true;
      }
      return false;
    } catch (e) {
      print('AuthService.loginWithEmail error: $e');
      return false;
    }
  }

  /// Register with email/password (backend)
  static Future<bool> registerWithEmail({required String email, required String password, required String firstName, String? lastName, String? phone}) async {
    try {
      final resp = await AuthApiService.registerEmail(email: email, password: password, firstName: firstName, lastName: lastName, phone: phone);
      if (resp['success'] == true && resp['data'] != null && resp['data']['token'] != null) {
        final token = resp['data']['token'] as String;
        await AuthStorage.saveToken(token);
        return true;
      }
      return false;
    } catch (e) {
      print('AuthService.registerWithEmail error: $e');
      return false;
    }
  }

  static Future<String?> currentToken() async {
    return await AuthStorage.readToken();
  }

  static Future<void> signOut() async {
    await AuthStorage.clearToken();
  }

  /// Returns whether a token appears stored locally
  static Future<bool> isLoggedIn() async {
    final t = await AuthStorage.readToken();
    return t != null && t.isNotEmpty;
  }

  /// Decode stored JWT and return `sub` (user id) if present
  static Future<String?> currentUserId() async {
    final token = await AuthStorage.readToken();
    if (token == null || token.isEmpty) return null;
    try {
      final parts = token.split('.');
      if (parts.length < 2) return null;
      final payload = parts[1];
      String normalized = base64Url.normalize(payload);
      final decoded = jsonDecode(utf8.decode(base64Url.decode(normalized))) as Map<String, dynamic>;
      return decoded['sub'] as String?;
    } catch (e) {
      print('AuthService.currentUserId decode error: $e');
      return null;
    }
  }
}
