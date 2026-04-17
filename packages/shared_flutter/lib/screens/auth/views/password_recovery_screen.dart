import 'package:flutter/material.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_back_button.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/services/auth_service.dart';

import 'components/auth_image_carousel.dart';

class PasswordRecoveryScreen extends StatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submitReset() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      await AuthService.forgotPassword(_emailController.text.trim());
      if (!mounted) return;
      AppToast.show(
        context,
        message: AppLocalizations.of(context)?.passwordResetEmailSent ??
            'Password reset link has been sent to your email.',
      );
      Navigator.pushNamedAndRemoveUntil(
        context,
        logInScreenRoute,
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;
      AppToast.show(
        context,
        message: AuthService.describeAuthError(error),
        backgroundColor: Theme.of(context).colorScheme.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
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
                      Row(
                        children: [
                          ShadcnBackButton(onPressed: () => Navigator.pop(context)),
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
                        l10n?.enterEmailForRecovery ??
                            'Enter your email to recover your password',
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
                      const SizedBox(height: defaultPadding * 1.5),
                      SizedBox(
                        width: double.infinity,
                        child: ShadcnPrimaryButton(
                          color: blackColor,
                          onPressed: _isSubmitting ? null : _submitReset,
                          loading: _isSubmitting,
                          child: Text(l10n?.passwordRecovery ?? 'Send reset link'),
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
            ),
          ],
        ),
      ),
    );
  }
}
