import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:shop/components/shadcn_back_button.dart';
import 'package:shop/components/app_toast.dart';
import 'components/auth_image_carousel.dart';

class PasswordRecoveryScreen extends StatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isSending = false;
  static const double _iconSize = 20;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  InputDecoration _shadInputDecoration({
    required String hintText,
    required Widget prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: blackColor60,
        fontSize: 16,
      ),
      filled: true,
      fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: blackColor20, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: blackColor, width: 1),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: blackColor20, width: 1),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      prefixIcon: prefixIcon,
    );
  }

  Future<void> _handleSendResetLink() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();
    if (email.isEmpty) {
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      // TODO: Implement password reset email sending logic
      await Future.delayed(const Duration(seconds: 1)); // Simulate API call
      
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        AppToast.show(
          context,
          message: l10n?.passwordResetEmailSent ?? 'Password reset link has been sent to your email.',
          backgroundColor: Colors.green,
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        AppToast.show(
          context,
          message: l10n?.unexpectedError ?? 
                   'An unexpected error occurred. Please try again.',
          backgroundColor: Theme.of(context).colorScheme.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.of(context).size;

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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Back button and title on same line
                      Row(
                        children: [
                          ShadcnBackButton(
                            onPressed: () => Navigator.pop(context),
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
                      Text(
                        l10n?.enterEmailForRecovery ?? 
                        'Enter your email address and we\'ll send you a link to reset your password.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: defaultPadding * 1.5),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n?.requiredField ?? 'Required field';
                          }
                          return emaildValidator(context)(value);
                        },
                        decoration: _shadInputDecoration(
                          hintText: l10n?.enterYourEmail ?? 'Enter your email',
                          prefixIcon: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                            child: Icon(
                              Icons.email_outlined,
                              size: _iconSize,
                              color: blackColor60,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: defaultPadding * 1.5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: blackColor20,
                              width: 1,
                            ),
                          ),
                          child: ShadcnPrimaryButton(
                            color: blackColor,
                            onPressed: _isSending ? null : _handleSendResetLink,
                            loading: _isSending,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(l10n?.send ?? 'Send'),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.chevron_right,
                                  size: 20,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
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
