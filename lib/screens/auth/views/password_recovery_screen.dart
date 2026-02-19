import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:shop/components/shadcn_back_button.dart';
import 'package:shop/components/app_toast.dart';
import 'package:shop/services/auth_service.dart';
import 'components/auth_image_carousel.dart';

class PasswordRecoveryScreen extends StatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isSending = false;
  bool _isResetting = false;
  bool _codeSent = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  static const double _iconSize = 20;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSendCode() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    setState(() => _isSending = true);

    try {
      final success = await AuthService.forgotPassword(email);
      if (mounted) {
        if (success) {
          setState(() => _codeSent = true);
          AppToast.show(
            context,
            message: AppLocalizations.of(context)?.passwordResetEmailSent ??
                'Reset code has been sent to your email.',
            backgroundColor: Colors.green,
          );
        } else {
          setState(() => _codeSent = true);
          AppToast.show(
            context,
            message: AppLocalizations.of(context)?.passwordResetEmailSent ??
                'If the email exists, a reset code has been sent.',
            backgroundColor: Colors.green,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        AppToast.show(
          context,
          message: AppLocalizations.of(context)?.unexpectedError ??
              'An unexpected error occurred. Please try again.',
          backgroundColor: Theme.of(context).colorScheme.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _handleResetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    final code = _codeController.text.trim();
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (code.length != 6) {
      AppToast.show(context,
          message: 'Please enter the 6-digit code',
          backgroundColor: Theme.of(context).colorScheme.error);
      return;
    }

    if (newPassword != confirmPassword) {
      AppToast.show(context,
          message: AppLocalizations.of(context)?.passwordsDoNotMatch ??
              'Passwords do not match',
          backgroundColor: Theme.of(context).colorScheme.error);
      return;
    }

    setState(() => _isResetting = true);

    try {
      final success = await AuthService.resetPassword(
        _emailController.text.trim(),
        code,
        newPassword,
      );

      if (mounted) {
        if (success) {
          AppToast.show(context,
              message: 'Password has been reset. Please log in.',
              backgroundColor: Colors.green);
          Navigator.pop(context);
        } else {
          AppToast.show(context,
              message: 'Invalid or expired code. Please try again.',
              backgroundColor: Theme.of(context).colorScheme.error);
        }
      }
    } catch (e) {
      if (mounted) {
        AppToast.show(context,
            message: AppLocalizations.of(context)?.unexpectedError ??
                'An unexpected error occurred.',
            backgroundColor: Theme.of(context).colorScheme.error);
      }
    } finally {
      if (mounted) setState(() => _isResetting = false);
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
                          ShadcnBackButton(
                            onPressed: () {
                              if (_codeSent) {
                                setState(() => _codeSent = false);
                              } else {
                                Navigator.pop(context);
                              }
                            },
                          ),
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

                      if (!_codeSent) ...[
                        Text(
                          l10n?.enterEmailForRecovery ??
                              'Enter your email address and we\'ll send you a code to reset your password.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: defaultPadding * 1.5),
                        AppTextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n?.requiredField ?? 'Required field';
                            }
                            return emaildValidator(context)(value);
                          },
                          hintText: l10n?.enterYourEmail ?? 'Enter your email',
                          prefixIcon: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                            child: Icon(Icons.email_outlined, size: _iconSize, color: blackColor60),
                          ),
                        ),
                        const SizedBox(height: defaultPadding * 1.5),
                        SizedBox(
                          width: double.infinity,
                          child: ShadcnPrimaryButton(
                            color: blackColor,
                            onPressed: _isSending ? null : _handleSendCode,
                            loading: _isSending,
                            child: Text(l10n?.send ?? 'Send Code'),
                          ),
                        ),
                      ],

                      if (_codeSent) ...[
                        Text(
                          'Enter the 6-digit code sent to ${_emailController.text.trim()} and your new password.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: defaultPadding * 1.5),
                        AppTextFormField(
                          controller: _codeController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          maxLength: 6,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n?.requiredField ?? 'Required';
                            }
                            if (value.length != 6) return 'Code must be 6 digits';
                            return null;
                          },
                          hintText: '6-digit code',
                          prefixIcon: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                            child: Icon(Icons.lock_outline, size: _iconSize, color: blackColor60),
                          ),
                        ),
                        const SizedBox(height: defaultPadding),
                        AppTextFormField(
                          controller: _newPasswordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.next,
                          validator: passwordValidator(context),
                          hintText: l10n?.password ?? 'New password',
                          prefixIcon: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                            child: Icon(Icons.lock_outline, size: _iconSize, color: blackColor60),
                          ),
                          suffixIcon: GestureDetector(
                            onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              child: Icon(
                                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                size: 18,
                                color: blackColor60,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: defaultPadding),
                        AppTextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          textInputAction: TextInputAction.done,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n?.requiredField ?? 'Required';
                            }
                            if (value != _newPasswordController.text) {
                              return l10n?.passwordsDoNotMatch ?? 'Passwords do not match';
                            }
                            return null;
                          },
                          hintText: l10n?.confirmPasswordHint ?? 'Confirm password',
                          prefixIcon: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                            child: Icon(Icons.lock_outline, size: _iconSize, color: blackColor60),
                          ),
                          suffixIcon: GestureDetector(
                            onTap: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              child: Icon(
                                _obscureConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                size: 18,
                                color: blackColor60,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: defaultPadding * 1.5),
                        SizedBox(
                          width: double.infinity,
                          child: ShadcnPrimaryButton(
                            color: blackColor,
                            onPressed: _isResetting ? null : _handleResetPassword,
                            loading: _isResetting,
                            child: Text(l10n?.passwordRecovery ?? 'Reset Password'),
                          ),
                        ),
                        const SizedBox(height: defaultPadding),
                        Center(
                          child: AppTextButton(
                            onPressed: _isSending ? null : _handleSendCode,
                            child: Text(
                              l10n?.resendCode ?? 'Resend Code',
                              style: TextStyle(color: Theme.of(context).colorScheme.primary),
                            ),
                          ),
                        ),
                      ],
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
