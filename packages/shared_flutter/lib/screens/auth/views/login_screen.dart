import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:expandly/app/product_context.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/dev_preview.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/services/auth_api_service.dart';
import 'package:expandly/services/auth_service.dart';

import 'components/auth_image_carousel.dart';
import 'components/google_mark.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isGoogleSigningIn = false;
  bool _isAppleSigningIn = false;
  bool _isGuestSigningIn = false;

  Future<void> _openPreviewContinuation() async {
    final nextRoute = ProductContext.isBusinessApp
        ? signUpScreenRoute
        : entryPointScreenRoute;
    await Navigator.pushNamed(context, nextRoute);
  }

  Future<void> _completeClientBootstrap() async {
    final l10n = AppLocalizations.of(context);
    final registered = await AuthApiService.registerCurrentIndividualFromAuthProfile();
    if (!mounted) return;

    if (!registered) {
      AppToast.show(
        context,
        message: l10n?.failedToSaveUserData ??
            'We could not create your account right now. Please try again.',
        backgroundColor: Theme.of(context).colorScheme.error,
      );
      return;
    }

    Navigator.pushNamedAndRemoveUntil(
      context,
      authCheckScreenRoute,
      (route) => false,
    );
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
        if (ProductContext.isClientApp) {
          await _completeClientBootstrap();
          return;
        }
        Navigator.pushNamedAndRemoveUntil(
          context,
          signUpScreenRoute,
          (route) => false,
        );
        return;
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
        final l10n = AppLocalizations.of(context);
        AppToast.show(
          context,
          message: ProductContext.isBusinessApp
              ? l10n?.wrongAppClientAccount ??
                  'This account belongs in the client app.'
              : l10n?.wrongAppBusinessAccount ??
                  'This account belongs in the business app.',
          backgroundColor: Theme.of(context).colorScheme.error,
        );
        return;
      case AuthResolutionState.unauthenticated:
        final l10n = AppLocalizations.of(context);
        AppToast.show(
          context,
          message: l10n?.pleaseSignInToContinue ??
              'Please sign in to continue.',
          backgroundColor: Theme.of(context).colorScheme.error,
        );
        return;
    }
  }

  Future<void> _handleGoogleSignIn() async {
    if (_isGoogleSigningIn) return;
    if (shouldBypassDevPreviewActions()) {
      await _openPreviewContinuation();
      return;
    }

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

  Future<void> _handleAppleSignIn() async {
    if (_isAppleSigningIn) return;
    if (shouldBypassDevPreviewActions()) {
      await _openPreviewContinuation();
      return;
    }

    setState(() => _isAppleSigningIn = true);

    try {
      final user = await AuthService.signInWithApple();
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
        setState(() => _isAppleSigningIn = false);
      }
    }
  }

  Future<void> _handleGuestSignIn() async {
    if (_isGuestSigningIn) return;
    if (shouldBypassDevPreviewActions()) {
      await _openPreviewContinuation();
      return;
    }

    setState(() => _isGuestSigningIn = true);

    try {
      final user = await AuthService.signInAsGuest(
        accountType: ProductContext.expectedAccountType,
      );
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
        setState(() => _isGuestSigningIn = false);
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
                          ? l10n?.loginScreenDescriptionBusiness ??
                              'Sign in to manage your business profile, bookings, coupons, and connections.'
                          : l10n?.loginScreenDescriptionClient ??
                              'Sign in to discover places, manage bookings, and save your favorites.',
                      style: Theme.of(context).textTheme.bodyMedium,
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
                              l10n?.continueWithGoogle ??
                                  'Continue with Google',
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!kIsWeb &&
                        (defaultTargetPlatform == TargetPlatform.iOS ||
                            defaultTargetPlatform == TargetPlatform.macOS)) ...[
                      const SizedBox(height: defaultPadding),
                      SizedBox(
                        width: double.infinity,
                        child: ShadcnPrimaryButton(
                          color: blackColor,
                          onPressed:
                              _isAppleSigningIn ? null : _handleAppleSignIn,
                          loading: _isAppleSigningIn,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.apple, color: whiteColor),
                              const SizedBox(width: 12),
                              Text(
                                l10n?.continueWithApple ??
                                    'Continue with Apple',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: defaultPadding),
                    SizedBox(
                      width: double.infinity,
                      child: ShadcnPrimaryButton(
                        color: blackColor,
                        onPressed:
                            _isGuestSigningIn ? null : _handleGuestSignIn,
                        loading: _isGuestSigningIn,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.person_outline, color: whiteColor),
                            const SizedBox(width: 12),
                            Text(
                              l10n?.continueAsGuest ??
                                  'Continue as Guest',
                            ),
                          ],
                        ),
                      ),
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
