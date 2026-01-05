import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shop/constants.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/utils/phone_formatter.dart';

import 'components/login_form.dart';
import 'components/auth_image_carousel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? _email;
  String? _password;
  bool _isEmailAuth = true;
  bool _isSigningIn = false;

  void _onFormDataChanged({
    required String contact,
    required String password,
    required bool isEmail,
  }) {
    setState(() {
      _email = contact;
      _password = password;
      _isEmailAuth = isEmail;
    });
  }

  Future<void> _handleSignIn() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_email == null || _password == null) {
      return;
    }

    final contact = _email!;
    final password = _password!;

    setState(() {
      _isSigningIn = true;
    });

    try {
      if (_isEmailAuth) {
        // Email sign in
        print('🔐 Signing in with email: $contact');
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: contact,
          password: password,
        );
        print('✅ Signed in successfully');
      } else {
        // Phone sign in not supported in login - show error
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.phoneSignInNotSupported ?? 'Phone sign in requires verification. Please use email.'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        setState(() {
          _isSigningIn = false;
        });
        return;
      }

      // Navigate to main app after successful sign in
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          entryPointScreenRoute,
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      print('❌ Sign in error: ${e.code} - ${e.message}');
      String errorMessage;
      final l10n = AppLocalizations.of(context);
      
      switch (e.code) {
        case 'user-not-found':
          errorMessage = l10n?.userNotFound ?? 'No account found with this email.';
          break;
        case 'wrong-password':
          errorMessage = l10n?.wrongPassword ?? 'Incorrect password.';
          break;
        case 'invalid-email':
          errorMessage = l10n?.invalidEmail ?? 'Invalid email address.';
          break;
        case 'user-disabled':
          errorMessage = l10n?.userDisabled ?? 'This account has been disabled.';
          break;
        case 'too-many-requests':
          errorMessage = l10n?.tooManyRequests ?? 'Too many failed attempts. Please try again later.';
          break;
        default:
          errorMessage = e.message ?? (l10n?.signInFailed ?? 'Sign in failed. Please try again.');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } catch (e) {
      print('❌ Unexpected sign in error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.unexpectedError ?? 'An unexpected error occurred. Please try again.'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSigningIn = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Image carousel (ignores top safe area)
            const AuthImageCarousel(height: 0.3),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(defaultPadding * 1.5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.welcomeBack,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: defaultPadding),
                    Text(
                      AppLocalizations.of(context)!.loginDescription,
                    ),
                    const SizedBox(height: defaultPadding * 1.5),
                    LogInForm(
                      formKey: _formKey,
                      onDataChanged: _onFormDataChanged,
                    ),
                    const SizedBox(height: defaultPadding * 1.5),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSigningIn ? null : _handleSignIn,
                        child: _isSigningIn
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Theme.of(context).colorScheme.onPrimary,
                                  ),
                                ),
                              )
                            : Text(AppLocalizations.of(context)!.login),
                      ),
                    ),
                    const SizedBox(height: defaultPadding),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(AppLocalizations.of(context)!.noAccount),
                        TextButton(
                          onPressed: () {
                            Future.microtask(() {
                              if (mounted) {
                                Navigator.pushNamed(context, signUpScreenRoute);
                              }
                            });
                          },
                          child: Text(AppLocalizations.of(context)!.signUp),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
