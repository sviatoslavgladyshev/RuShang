import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shop/services/auth_storage.dart';
import 'package:shop/services/firebase_backend_service.dart';

enum GoogleAuthFlowError { notConfigured, failed }

class GoogleAuthFlowException implements Exception {
  const GoogleAuthFlowException(this.error, [this.message]);

  final GoogleAuthFlowError error;
  final String? message;

  @override
  String toString() => message ?? error.name;
}

class AuthService {
  static final FirebaseAuth _auth = FirebaseBackendService.auth;
  static bool _googleInitialized = false;
  static StreamSubscription<User?>? _authTokenSyncSubscription;

  static Future<void> initialize() async {
    if (_authTokenSyncSubscription != null) return;

    _authTokenSyncSubscription = _auth.idTokenChanges().listen((user) async {
      await _syncStoredToken(user);
    });

    await _syncStoredToken(_auth.currentUser);
  }

  static Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize();
    _googleInitialized = true;
  }

  static Future<void> _syncStoredToken(User? user) async {
    if (user == null) {
      await AuthStorage.clearToken();
      return;
    }

    final token = await user.getIdToken();
    if (token == null || token.isEmpty) {
      await AuthStorage.clearToken();
      return;
    }

    await AuthStorage.saveToken(token);
  }

  static Future<User?> signInWithGoogle() async {
    await AuthStorage.clearToken();

    final currentUser = _auth.currentUser;
    if (currentUser != null &&
        currentUser.providerData
            .any((provider) => provider.providerId == 'google.com')) {
      await _syncStoredToken(currentUser);
      return currentUser;
    }

    try {
      await _ensureGoogleInitialized();
      final googleAccount = await GoogleSignIn.instance.authenticate();
      final googleAuth = googleAccount.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw const GoogleAuthFlowException(
          GoogleAuthFlowError.failed,
          'Google Sign-In did not return an ID token.',
        );
      }

      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );

      final result = await _auth.signInWithCredential(credential);
      if (result.user == null) {
        throw const GoogleAuthFlowException(GoogleAuthFlowError.failed);
      }
      await _syncStoredToken(result.user);
      return result.user;
    } on GoogleSignInException catch (error) {
      switch (error.code) {
        case GoogleSignInExceptionCode.canceled:
        case GoogleSignInExceptionCode.interrupted:
          return null;
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
          throw GoogleAuthFlowException(
            GoogleAuthFlowError.notConfigured,
            error.description,
          );
        default:
          throw GoogleAuthFlowException(
            GoogleAuthFlowError.failed,
            error.description,
          );
      }
    } on FirebaseAuthException catch (error) {
      throw GoogleAuthFlowException(
        GoogleAuthFlowError.failed,
        error.message,
      );
    }
  }

  static Future<bool> sendOtp(String phone) async => false;

  static Future<bool> verifyOtp(String phone, String code) async => false;

  static Future<bool> sendEmailCode(String email) async => false;

  static Future<bool> verifyEmailCode(String email, String code) async => false;

  static Future<bool> loginWithEmail(String email, String password) async =>
      false;

  static Future<bool> registerWithEmail({
    required String email,
    required String password,
    required String firstName,
    String? lastName,
    String? phone,
  }) async =>
      false;

  static Future<bool> forgotPassword(String email) async => false;

  static Future<bool> resetPassword(
    String email,
    String code,
    String newPassword,
  ) async =>
      false;

  static Future<bool> changePassword(
    String currentPassword,
    String newPassword,
  ) async =>
      false;

  static Future<bool> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) {
      return false;
    }

    try {
      await FirebaseBackendService.users.doc(user.uid).delete();
      final businesses =
          await FirebaseBackendService.getBusinessesForOwner(user.uid);
      for (final business in businesses) {
        if (business.id != null) {
          await FirebaseBackendService.businesses.doc(business.id!).delete();
        }
      }
      await user.delete();
      await AuthStorage.clearToken();

      try {
        await _ensureGoogleInitialized();
        await GoogleSignIn.instance.disconnect();
      } catch (_) {
        // Best effort: account deletion should not fail because local Google
        // session cleanup could not complete.
      }

      return true;
    } on FirebaseAuthException {
      return false;
    }
  }

  static Future<String?> currentToken() async {
    final token = await _auth.currentUser?.getIdToken();
    if (token != null && token.isNotEmpty) {
      await AuthStorage.saveToken(token);
    }
    return token;
  }

  static Stream<User?> authStateChanges() => _auth.authStateChanges();

  static Future<void> signOut() async {
    await _auth.signOut();
    await AuthStorage.clearToken();

    try {
      await _ensureGoogleInitialized();
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Firebase sign-out is the primary requirement. Google sign-out is
      // best-effort so a local plugin/configuration issue does not block logout.
    }
  }

  static Future<bool> isLoggedIn() async {
    return _auth.currentUser != null;
  }

  static Future<String?> currentUserId() async {
    return _auth.currentUser?.uid;
  }
}
