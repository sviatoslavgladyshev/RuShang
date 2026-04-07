import 'package:flutter/material.dart';
import 'package:shop/components/app_toast.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/components/shadcn_back_button.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/services/auth_service.dart';
import 'package:shop/services/user_service.dart';

import 'components/auth_image_carousel.dart';
import 'components/google_mark.dart';

class PasswordRecoveryScreen extends StatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  bool _isSigningIn = false;

  Future<void> _handleGoogleSignIn() async {
    if (_isSigningIn) return;

    setState(() => _isSigningIn = true);

    try {
      final user = await AuthService.signInWithGoogle();
      if (!mounted || user == null) return;

      final hasProfile = await UserService.currentUserDocumentExists();
      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        hasProfile ? authCheckScreenRoute : signUpScreenRoute,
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
                    Row(
                      children: [
                        ShadcnBackButton(
                            onPressed: () => Navigator.pop(context)),
                        const SizedBox(width: defaultPadding),
                        Expanded(
                          child: Text(
                            l10n?.passwordRecovery ?? 'Password Recovery',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: defaultPadding),
                    Text(
                      l10n?.passwordSignInRemoved ??
                          'Password sign-in has been removed. Use Continue with Google instead.',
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
                              l10n?.continueWithGoogle ??
                                  'Continue with Google',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: defaultPadding),
                    SizedBox(
                      width: double.infinity,
                      child: ShadcnGhostButton(
                        onPressed: () => Navigator.pushNamedAndRemoveUntil(
                          context,
                          logInScreenRoute,
                          (route) => false,
                        ),
                        child: Text(l10n?.login ?? 'Back to Login'),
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
