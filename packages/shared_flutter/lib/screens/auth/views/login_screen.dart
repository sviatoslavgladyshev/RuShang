import 'package:flutter/material.dart';
import 'package:shop/app/product_context.dart';
import 'package:shop/components/app_toast.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/services/auth_service.dart';
import 'package:shop/services/user_service.dart';

import 'components/auth_image_carousel.dart';
import 'components/google_mark.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isSigningIn = false;

  Future<void> _handleGoogleSignIn() async {
    if (_isSigningIn) return;

    setState(() => _isSigningIn = true);

    try {
      final user = await AuthService.signInWithGoogle();
      if (!mounted || user == null) return;

      final hasProfile = await UserService.currentUserDocumentExists();
      if (!mounted) return;

      if (hasProfile) {
        final profile = await UserService.getUserData();
        if (!mounted) return;

        final accountType = profile?['accountType'] as String?;
        if (accountType != ProductContext.expectedAccountType) {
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
        }

        await UserService.ensureCurrentUserDocument();
        if (!mounted) return;

        Navigator.pushNamedAndRemoveUntil(
          context,
          authCheckScreenRoute,
          (route) => false,
        );
        return;
      }

      Navigator.pushNamedAndRemoveUntil(
        context,
        signUpScreenRoute,
        (route) => false,
      );
    } on GoogleAuthFlowException catch (error) {
      if (!mounted) return;

      final l10n = AppLocalizations.of(context);
      final message = error.error == GoogleAuthFlowError.notConfigured
          ? (l10n?.googleAuthNotConfigured ??
              'Google Sign-In is not configured yet. Finish the Firebase setup first.')
          : (l10n?.googleSignInFailed ??
              'Google sign-in failed. Please try again.');

      AppToast.show(
        context,
        message: message,
        backgroundColor: Theme.of(context).colorScheme.error,
      );
    } catch (_) {
      if (!mounted) return;

      AppToast.show(
        context,
        message: AppLocalizations.of(context)?.googleSignInFailed ??
            'Google sign-in failed. Please try again.',
        backgroundColor: Theme.of(context).colorScheme.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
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
                          ? 'Use your Google account to sign in to the business workspace.'
                          : (l10n?.googleAuthDescription ??
                              'Use your Google account to continue into RuShang.'),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: defaultPadding * 1.5),
                    SizedBox(
                      width: double.infinity,
                      child: ShadcnPrimaryButton(
                        color: blackColor,
                        onPressed: _isSigningIn ? null : _handleGoogleSignIn,
                        loading: _isSigningIn,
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
          ],
        ),
      ),
    );
  }
}
