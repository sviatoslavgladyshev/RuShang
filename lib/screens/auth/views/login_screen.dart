import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/route/custom_page_route.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/utils/phone_formatter.dart';
import 'package:shop/services/auth_service.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:shop/components/app_toast.dart';

import 'components/login_form.dart';
import 'components/auth_image_carousel.dart';
import 'components/verification_screen_content.dart';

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
        print('🔐 Signing in with email: $contact');
        final success = await AuthService.loginWithEmail(contact, password);
        if (!success) {
          throw Exception('invalid-credentials');
        }
        print('✅ Signed in successfully (backend JWT)');
      } else {
        try {
          final phone = contact;
          final sent = await AuthService.sendOtp(phone);
          if (!sent) {
            throw Exception('Failed to send OTP');
          }

          if (!mounted) return;
          Navigator.of(context).push(createCustomPageRoute(
            child: AppScaffold(
              appBar: AppTopBar(title: Text('Verify phone'), showBackButton: true),
              body: Padding(
                padding: const EdgeInsets.all(16.0),
                child: VerificationScreenContent(
                  isEmail: false,
                  contactInfo: phone,
                  verificationId: null,
                  onVerified: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      entryPointScreenRoute,
                      (route) => false,
                    );
                  },
                  onResend: () async {
                    await AuthService.sendOtp(phone);
                  },
                ),
              ),
            ),
            settings: const RouteSettings(name: 'verify_phone'),
          ));
        } catch (e) {
          if (mounted) {
            AppToast.show(
              context,
              message: AppLocalizations.of(context)!.unexpectedError ?? 'An unexpected error occurred. Please try again.',
              backgroundColor: Theme.of(context).colorScheme.error,
            );
          }
        }

        setState(() {
          _isSigningIn = false;
        });
        return;
      }

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          entryPointScreenRoute,
          (route) => false,
        );
      }
    } on Exception catch (e) {
      print('❌ Sign in error: $e');
      String errorMessage;
      final l10n = AppLocalizations.of(context);

      final msg = e.toString();
      if (msg.contains('invalid-credentials')) {
        errorMessage = l10n?.wrongPassword ?? 'Incorrect email or password.';
      } else if (msg.contains('user-not-found')) {
        errorMessage = l10n?.userNotFound ?? 'No account found with this email.';
      } else if (msg.contains('invalid-email') || msg.contains('invalid_email')) {
        errorMessage = l10n?.invalidEmail ?? 'Invalid email address.';
      } else if (msg.contains('user-disabled')) {
        errorMessage = l10n?.userDisabled ?? 'This account has been disabled.';
      } else if (msg.contains('too-many-requests')) {
        errorMessage = l10n?.tooManyRequests ?? 'Too many failed attempts. Please try again later.';
      } else {
        errorMessage = l10n?.signInFailed ?? 'Sign in failed. Please try again.';
      }

      if (mounted) {
        AppToast.show(
          context,
          message: errorMessage,
          backgroundColor: Theme.of(context).colorScheme.error,
        );
      }
    } catch (e) {
      print('❌ Unexpected sign in error: $e');
      if (mounted) {
        AppToast.show(
          context,
          message: AppLocalizations.of(context)!.unexpectedError ?? 'An unexpected error occurred. Please try again.',
          backgroundColor: Theme.of(context).colorScheme.error,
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

    return AppScaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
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
                    Align(
                      alignment: Alignment.centerRight,
                      child: AppTextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, passwordRecoveryScreenRoute);
                        },
                        child: Text(
                          AppLocalizations.of(context)!.forgotPassword ?? 'Forgot Password?',
                          style: const TextStyle(
                            color: blackColor60,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: double.infinity,
                      child: ShadcnPrimaryButton(
                        color: blackColor,
                        onPressed: _isSigningIn ? null : _handleSignIn,
                        loading: _isSigningIn,
                        child: Text(AppLocalizations.of(context)!.login),
                      ),
                    ),
                    const SizedBox(height: defaultPadding),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(AppLocalizations.of(context)!.noAccount),
                        GestureDetector(
                          onTap: () {
                            Future.microtask(() {
                              if (mounted) {
                                Navigator.pushNamed(context, signUpScreenRoute);
                              }
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            child: Text(
                              AppLocalizations.of(context)!.signUp,
                              style: const TextStyle(
                                color: blackColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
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
