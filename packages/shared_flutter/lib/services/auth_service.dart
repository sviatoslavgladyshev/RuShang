import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:expandly/services/auth_storage.dart';
import 'package:expandly/services/firebase_backend_service.dart';
import 'package:expandly/services/user_service.dart';
import 'package:expandly/utils/account_type_manager.dart';

enum GoogleAuthFlowError { notConfigured, failed }

class GoogleAuthFlowException implements Exception {
  const GoogleAuthFlowException(this.error, [this.message]);

  final GoogleAuthFlowError error;
  final String? message;

  @override
  String toString() => message ?? error.name;
}

enum AppleAuthFlowError { notAvailable, failed }

class AppleAuthFlowException implements Exception {
  const AppleAuthFlowException(this.error, [this.message]);

  final AppleAuthFlowError error;
  final String? message;

  @override
  String toString() => message ?? error.name;
}

enum AuthResolutionState {
  unauthenticated,
  missingProfile,
  needsBusinessProfile,
  wrongProductAccountType,
  ready,
}

class AuthResolvedSession {
  const AuthResolvedSession({
    required this.state,
    this.user,
    this.profile,
    this.accountType,
  });

  final AuthResolutionState state;
  final User? user;
  final Map<String, dynamic>? profile;
  final String? accountType;

  bool get isAuthenticated => user != null;
  bool get isReady => state == AuthResolutionState.ready;
}

class AuthService {
  static final FirebaseAuth _auth = FirebaseBackendService.auth;
  static bool _googleInitialized = false;
  static StreamSubscription<User?>? _authTokenSyncSubscription;
  static const String _fallbackGoogleClientId =
      '91931949948-88pnfahhnm1ugjtfg7rqr1l71to1ko10.apps.googleusercontent.com';

  static Future<void> initialize() async {
    if (_authTokenSyncSubscription != null) return;

    _authTokenSyncSubscription = _auth.idTokenChanges().listen((user) async {
      await _syncStoredToken(user);
    });

    await _syncStoredToken(_auth.currentUser);
  }

  static Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;

    final configuredClientId = _resolveGoogleClientId();
    final iosClientId = _resolveGoogleIosClientId();

    if (defaultTargetPlatform == TargetPlatform.android &&
        (configuredClientId == null || configuredClientId.isEmpty)) {
      throw const GoogleAuthFlowException(
        GoogleAuthFlowError.notConfigured,
        'Google Sign-In is not configured: GOOGLE_ANDROID_CLIENT_ID (or GOOGLE_WEB_CLIENT_ID) must be provided for Android.',
      );
    }

    await GoogleSignIn.instance.initialize(
      // Android expects serverClientId (web OAuth client), while iOS uses
      // clientId. Passing both with the same value can cause flaky behavior.
      serverClientId: defaultTargetPlatform == TargetPlatform.android
          ? configuredClientId
          : null,
      clientId: defaultTargetPlatform == TargetPlatform.iOS
          ? (iosClientId ?? configuredClientId)
          : null,
    );
    _googleInitialized = true;
  }

  static String? _resolveGoogleClientId() {
    String? normalize(String? value) {
      if (value == null) return null;
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    final candidates = <String?>[
      normalize(dotenv.env['GOOGLE_ANDROID_CLIENT_ID']),
      normalize(dotenv.env['GOOGLE_WEB_CLIENT_ID']),
      normalize(dotenv.env['GOOGLE_CLIENT_ID']),
      normalize(
        const String.fromEnvironment('GOOGLE_ANDROID_CLIENT_ID'),
      ),
      normalize(
        const String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'),
      ),
      normalize(
        const String.fromEnvironment('GOOGLE_CLIENT_ID'),
      ),
      normalize(_fallbackGoogleClientId),
    ];

    for (final candidate in candidates) {
      if (candidate != null) return candidate;
    }
    return null;
  }

  static String? _resolveGoogleIosClientId() {
    String? normalize(String? value) {
      if (value == null) return null;
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    final candidates = <String?>[
      normalize(dotenv.env['GOOGLE_IOS_CLIENT_ID']),
      normalize(const String.fromEnvironment('GOOGLE_IOS_CLIENT_ID')),
    ];

    for (final candidate in candidates) {
      if (candidate != null) return candidate;
    }
    return null;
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
    } on PlatformException catch (error) {
      final details = '${error.code} ${error.message}'.toLowerCase();
      if (details.contains('gidclientid') ||
          details.contains('no active configuration')) {
        throw GoogleAuthFlowException(
          GoogleAuthFlowError.notConfigured,
          error.message,
        );
      }
      throw GoogleAuthFlowException(
        GoogleAuthFlowError.failed,
        error.message,
      );
    } catch (error) {
      throw GoogleAuthFlowException(
        GoogleAuthFlowError.failed,
        error.toString(),
      );
    }
  }

  static Future<User?> signInWithApple() async {
    await AuthStorage.clearToken();

    if (defaultTargetPlatform != TargetPlatform.iOS &&
        defaultTargetPlatform != TargetPlatform.macOS) {
      throw const AppleAuthFlowException(
        AppleAuthFlowError.notAvailable,
        'Apple Sign-In is only available on Apple platforms.',
      );
    }

    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final idToken = appleCredential.identityToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AppleAuthFlowException(
          AppleAuthFlowError.failed,
          'Apple Sign-In did not return an identity token.',
        );
      }

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: idToken,
        accessToken: appleCredential.authorizationCode,
      );

      final result = await _auth.signInWithCredential(oauthCredential);
      final user = result.user;
      if (user == null) {
        throw const AppleAuthFlowException(AppleAuthFlowError.failed);
      }

      final givenName = appleCredential.givenName?.trim();
      final familyName = appleCredential.familyName?.trim();
      final displayName = [
        if (givenName != null && givenName.isNotEmpty) givenName,
        if (familyName != null && familyName.isNotEmpty) familyName,
      ].join(' ');
      if (displayName.isNotEmpty && (user.displayName ?? '').trim().isEmpty) {
        await user.updateDisplayName(displayName);
      }

      await _syncStoredToken(user);
      return user;
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        return null;
      }
      throw AppleAuthFlowException(
        AppleAuthFlowError.failed,
        error.message,
      );
    } on FirebaseAuthException catch (error) {
      throw AppleAuthFlowException(
        AppleAuthFlowError.failed,
        error.message,
      );
    } catch (error) {
      if (error is AppleAuthFlowException) rethrow;
      throw AppleAuthFlowException(
        AppleAuthFlowError.failed,
        error.toString(),
      );
    }
  }

  static Future<User?> signInAsGuest({String? accountType}) async {
    await AuthStorage.clearToken();

    final credential = await _auth.signInAnonymously();
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'anonymous-auth-failed',
        message: 'Could not continue as guest.',
      );
    }

    final resolvedAccountType =
        accountType ?? AccountTypeManager.getAccountType() ?? 'individual';
    await UserService.saveUserData(
      firstName: 'Guest',
      language: await UserService.getCurrentLanguage(),
      additionalData: {
        'accountType': resolvedAccountType,
        'isGuest': true,
      },
    );
    AccountTypeManager.setAccountType(resolvedAccountType);

    await _syncStoredToken(user);
    return user;
  }

  static Future<bool> sendOtp(String phone) async {
    throw UnsupportedError('Phone OTP auth is not enabled in this build.');
  }

  static Future<bool> verifyOtp(String phone, String code) async {
    throw UnsupportedError('Phone OTP auth is not enabled in this build.');
  }

  static Future<bool> sendEmailCode(String email) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null || user.email != email) {
      throw FirebaseAuthException(
        code: 'user-mismatch',
        message:
            'Sign in with the target email before requesting verification.',
      );
    }
    if (!user.emailVerified) {
      await user.sendEmailVerification();
    }
    return true;
  }

  static Future<bool> verifyEmailCode(String email, String code) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null || user.email != email) {
      throw FirebaseAuthException(
        code: 'user-mismatch',
        message: 'Sign in with the target email before verifying it.',
      );
    }
    await user.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  static Future<bool> loginWithEmail(String email, String password) async {
    await AuthStorage.clearToken();
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _syncStoredToken(credential.user);
    return credential.user != null;
  }

  static Future<bool> registerWithEmail({
    required String email,
    required String password,
    required String firstName,
    String? lastName,
    String? phone,
  }) async {
    await AuthStorage.clearToken();
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-creation-failed',
        message: 'Account creation failed.',
      );
    }

    final displayName = [
      firstName.trim(),
      if (lastName != null && lastName.trim().isNotEmpty) lastName.trim(),
    ].join(' ');
    if (displayName.isNotEmpty) {
      await user.updateDisplayName(displayName);
    }
    if (!user.emailVerified) {
      await user.sendEmailVerification();
    }
    await _syncStoredToken(user);
    return true;
  }

  static Future<bool> forgotPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
    return true;
  }

  static Future<bool> resetPassword(
    String email,
    String code,
    String newPassword,
  ) async {
    throw UnsupportedError(
      'Firebase password reset should be completed from the email reset link.',
    );
  }

  static Future<bool> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw FirebaseAuthException(
        code: 'not-authenticated',
        message: 'You must be signed in to change your password.',
      );
    }

    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
    return true;
  }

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
      AccountTypeManager.setAccountType(null);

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
    AccountTypeManager.setAccountType(null);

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

  static Future<bool> sendEmailVerificationIfNeeded() async {
    final user = _auth.currentUser;
    if (user == null || user.emailVerified) return false;
    await user.sendEmailVerification();
    return true;
  }

  static Future<AuthResolvedSession> resolveSession({
    String? expectedAccountType,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      return const AuthResolvedSession(
        state: AuthResolutionState.unauthenticated,
      );
    }

    await user.reload();
    final refreshedUser = _auth.currentUser ?? user;
    if (refreshedUser.isAnonymous) {
      final guestAccountType = expectedAccountType ??
          AccountTypeManager.getAccountType() ??
          'individual';
      AccountTypeManager.setAccountType(guestAccountType);
      return AuthResolvedSession(
        state: AuthResolutionState.ready,
        user: refreshedUser,
        profile: {
          'id': refreshedUser.uid,
          'accountType': guestAccountType,
          'isGuest': true,
        },
        accountType: guestAccountType,
      );
    }

    var profile = await UserService.getUserData();
    if (profile == null) {
      return AuthResolvedSession(
        state: AuthResolutionState.missingProfile,
        user: refreshedUser,
      );
    }

    profile = await UserService.ensureBusinessProfileLinked(profile);
    final accountType = profile?['accountType'] as String?;
    if (accountType != null) {
      AccountTypeManager.setAccountType(accountType);
    }

    if (expectedAccountType != null &&
        accountType != null &&
        accountType != expectedAccountType) {
      return AuthResolvedSession(
        state: AuthResolutionState.wrongProductAccountType,
        user: refreshedUser,
        profile: profile,
        accountType: accountType,
      );
    }

    if (accountType == null || accountType.isEmpty) {
      return AuthResolvedSession(
        state: AuthResolutionState.missingProfile,
        user: refreshedUser,
        profile: profile,
      );
    }

    if (accountType == 'business') {
      final hasBusinessProfile =
          await UserService.currentBusinessProfileExists();
      if (!hasBusinessProfile) {
        return AuthResolvedSession(
          state: AuthResolutionState.needsBusinessProfile,
          user: refreshedUser,
          profile: profile,
          accountType: accountType,
        );
      }
    }

    return AuthResolvedSession(
      state: AuthResolutionState.ready,
      user: refreshedUser,
      profile: profile,
      accountType: accountType,
    );
  }

  static String describeAuthError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'user-not-found':
          return 'No account was found for that email address.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Your email or password is incorrect.';
        case 'email-already-in-use':
          return 'An account already exists for that email address.';
        case 'weak-password':
          return 'Your password is too weak. Use at least 6 characters.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        case 'requires-recent-login':
          return 'Please sign in again before performing this action.';
        case 'network-request-failed':
          return 'Network error. Please check your connection and try again.';
        default:
          return error.message ?? 'Authentication failed.';
      }
    }
    if (error is GoogleAuthFlowException) {
      return error.message ?? 'Google sign-in failed.';
    }
    if (error is AppleAuthFlowException) {
      return error.message ?? 'Apple sign-in failed.';
    }
    return error.toString();
  }
}
