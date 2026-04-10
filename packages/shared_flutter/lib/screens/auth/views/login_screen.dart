import 'package:flutter/material.dart';
import 'package:shop/app/product_context.dart';
import 'package:shop/components/app_toast.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/services/auth_service.dart';

import 'components/auth_image_carousel.dart';
import 'components/google_mark.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isEmailSigningIn = false;
  bool _isGoogleSigningIn = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _completeLoginFlow() async {
    final session = await AuthService.resolveSession(
      expectedAccountType: ProductContext.expectedAccountType,
    );
    if (!mounted) return;

    switch (session.state) {
      case AuthResolutionState.ready:
        Navigator.pushNamedAndRemoveUntil(
          context,
          authCheckScreenRoute,
          (route) => false,
        );
        return;
      case AuthResolutionState.missingProfile:
      case AuthResolutionState.needsBusinessProfile:
        Navigator.pushNamedAndRemoveUntil(
          context,
          signUpScreenRoute,
          (route) => false,
        );
        return;
      case AuthResolutionState.wrongProductAccountType:
        await AuthService.signOut();
        if (!mounted) return;
        AppToast.show(
          context,
          message: ProductContext.isBusinessApp
              ? 'This account belongs in the client app.'
              : 'This account belongs in the business app.',
          backgroundColor: Theme.of(context).colorScheme.error,
        );
        return;
      case AuthResolutionState.unauthenticated:
        AppToast.show(
          context,
          message: 'Please sign in to continue.',
          backgroundColor: Theme.of(context).colorScheme.error,
        );
        return;
    }
  }

  Future<void> _handleEmailSignIn() async {
    if (_isEmailSigningIn || !_formKey.currentState!.validate()) return;
    setState(() => _isEmailSigningIn = true);

    try {
      await AuthService.loginWithEmail(
        _emailController.text.trim(),
        _passwordController.text,
      );
      await _completeLoginFlow();
    } catch (error) {
      if (!mounted) return;
      AppToast.show(
        context,
        message: AuthService.describeAuthError(error),
        backgroundColor: Theme.of(context).colorScheme.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isEmailSigningIn = false);
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    if (_isGoogleSigningIn) return;
    setState(() => _isGoogleSigningIn = true);

    try {
      final user = await AuthService.signInWithGoogle();
      if (user == null || !mounted) return;
      await _completeLoginFlow();
    } catch (error) {
      if (!mounted) return;
      AppToast.show(
        context,
        message: AuthService.describeAuthError(error),
        backgroundColor: Theme.of(context).colorScheme.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isGoogleSigningIn = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppScaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AuthImageCarousel(height: 0.3),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(defaultPadding * 1.5),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.welcomeBack ?? 'Welcome back!',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: defaultPadding),
                      Text(
                        ProductContext.isBusinessApp
                            ? 'Sign in to manage your business profile, bookings, coupons, and connections.'
                            : 'Sign in to discover places, manage bookings, and save your favorites.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: defaultPadding * 1.5),
                      AppTextFormField(
                        controller: _emailController,
                        hintText: l10n?.emailAddress ?? 'Email address',
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          final email = value?.trim() ?? '';
                          if (email.isEmpty) {
                            return l10n?.enterYourEmail ??
                                'Please enter your email';
                          }
                          if (!email.contains('@')) {
                            return l10n?.pleaseEnterValidEmail ??
                                'Please enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: defaultPadding),
                      AppTextFormField(
                        controller: _passwordController,
                        hintText: l10n?.password ?? 'Password',
                        obscureText: _obscurePassword,
                        validator: (value) {
                          if ((value ?? '').isEmpty) {
                            return l10n?.enterPassword ??
                                'Please enter your password';
                          }
                          return null;
                        },
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() => _obscurePassword = !_obscurePassword);
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      Align(
                        alignment: Alignment.centerRight,
                        child: AppTextButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              passwordRecoveryScreenRoute,
                            );
                          },
                          child: Text(
                            l10n?.forgotPassword ?? 'Forgot password?',
                            style: const TextStyle(
                              color: blackColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      SizedBox(
                        width: double.infinity,
                        child: ShadcnPrimaryButton(
                          color: blackColor,
                          onPressed:
                              _isEmailSigningIn ? null : _handleEmailSignIn,
                          loading: _isEmailSigningIn,
                          child: Text(l10n?.login ?? 'Log in'),
                        ),
                      ),
                      const SizedBox(height: defaultPadding * 1.5),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: defaultPadding,
                            ),
                            child: Text(
                              'or',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: defaultPadding * 1.5),
                      SizedBox(
                        width: double.infinity,
                        child: ShadcnPrimaryButton(
                          color: blackColor,
                          onPressed:
                              _isGoogleSigningIn ? null : _handleGoogleSignIn,
                          loading: _isGoogleSigningIn,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const GoogleMark(onDark: true),
                              const SizedBox(width: 12),
                              Text(
                                l10n?.signInWithGoogle ?? 'Sign in with Google',
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: defaultPadding),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(l10n?.noAccount ?? "Don't have an account?"),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(context, signUpScreenRoute);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Text(
                                l10n?.signUp ?? 'Sign up',
                                style: const TextStyle(
                                  color: blackColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
