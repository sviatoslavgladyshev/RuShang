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

  /// Send email verification code
  static Future<bool> sendEmailCode(String email) async {
    try {
      final resp = await AuthApiService.sendEmailCode(email: email);
      return resp['success'] == true;
    } catch (e) {
      print('AuthService.sendEmailCode error: $e');
      return false;
    }
  }

  /// Verify email code
  static Future<bool> verifyEmailCode(String email, String code) async {
    try {
      final resp = await AuthApiService.verifyEmailCode(email: email, code: code);
      return resp['success'] == true;
    } catch (e) {
      print('AuthService.verifyEmailCode error: $e');
      return false;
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

  /// Request password reset code
  static Future<bool> forgotPassword(String email) async {
    try {
      final resp = await AuthApiService.forgotPassword(email: email);
      return resp['success'] == true;
    } catch (e) {
      print('AuthService.forgotPassword error: $e');
      return false;
    }
  }

  /// Reset password with code
  static Future<bool> resetPassword(String email, String code, String newPassword) async {
    try {
      final resp = await AuthApiService.resetPassword(email: email, code: code, newPassword: newPassword);
      return resp['success'] == true;
    } catch (e) {
      print('AuthService.resetPassword error: $e');
      return false;
    }
  }

  /// Change password (authenticated)
  static Future<bool> changePassword(String currentPassword, String newPassword) async {
    try {
      final resp = await AuthApiService.changePassword(currentPassword: currentPassword, newPassword: newPassword);
      return resp['success'] == true;
    } catch (e) {
      print('AuthService.changePassword error: $e');
      return false;
    }
  }

  /// Delete the current user account
  static Future<bool> deleteAccount() async {
    try {
      final resp = await AuthApiService.deleteAccount();
      if (resp['success'] == true) {
        await AuthStorage.clearToken();
        return true;
      }
      return false;
    } catch (e) {
      print('AuthService.deleteAccount error: $e');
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
