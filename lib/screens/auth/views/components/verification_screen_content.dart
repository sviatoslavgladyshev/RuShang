import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/constants.dart';
import 'verification_code_input.dart';

class VerificationScreenContent extends StatefulWidget {
  final bool isEmail;
  final String contactInfo; // email or phone number
  final String? verificationId; // Firebase verification ID for phone
  final VoidCallback? onVerified;
  final VoidCallback? onResend;

  const VerificationScreenContent({
    super.key,
    required this.isEmail,
    required this.contactInfo,
    this.verificationId,
    this.onVerified,
    this.onResend,
  });

  @override
  State<VerificationScreenContent> createState() => _VerificationScreenContentState();
}

class _VerificationScreenContentState extends State<VerificationScreenContent> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String _enteredCode = '';
  bool _isVerifying = false;
  int _resendCountdown = 60;
  Timer? _countdownTimer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _canResend = false;
    _resendCountdown = 60;
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() {
          _resendCountdown--;
        });
      } else {
        setState(() {
          _canResend = true;
        });
        timer.cancel();
      }
    });
  }

  void _handleCodeCompleted(String code) {
    setState(() {
      _enteredCode = code;
    });
    _verifyCode();
  }

  Future<void> _verifyCode() async {
    if (_enteredCode.length != 6) return;

    setState(() {
      _isVerifying = true;
    });

    try {
      if (widget.isEmail) {
        // Email verification - for now, just accept any code (implement email verification separately)
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          setState(() {
            _isVerifying = false;
          });
          widget.onVerified?.call();
        }
      } else {
        // Phone verification with Firebase
        if (widget.verificationId == null) {
          throw Exception('Verification ID is missing');
        }

        final credential = PhoneAuthProvider.credential(
          verificationId: widget.verificationId!,
          smsCode: _enteredCode,
        );

        // Sign in with the credential (this verifies the code)
        await FirebaseAuth.instance.signInWithCredential(credential);

        if (mounted) {
          setState(() {
            _isVerifying = false;
          });
          widget.onVerified?.call();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is FirebaseAuthException
                  ? (e.message ?? 'Invalid verification code')
                  : 'Verification failed: ${e.toString()}',
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _handleResend() {
    if (!_canResend) return;
    widget.onResend?.call();
    _startCountdown();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.verificationCodeSent ?? 'Verification code sent',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: defaultPadding / 2),
          Text(
            '${l10n?.verificationCodeSentTo ?? "We've sent a verification code to"} ${widget.contactInfo}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.7),
                ),
          ),
          const SizedBox(height: defaultPadding * 2),
          VerificationCodeInput(
            length: 6,
            onCompleted: _handleCodeCompleted,
            autoFocus: true,
          ),
          const SizedBox(height: defaultPadding * 2),
          if (_isVerifying)
            Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _enteredCode.length == 6 ? _verifyCode : null,
                child: Text(l10n?.verify ?? 'Verify'),
              ),
            ),
          const SizedBox(height: defaultPadding),
          Center(
            child: TextButton(
              onPressed: _canResend ? _handleResend : null,
              child: Text(
                _canResend
                    ? (l10n?.resendCode ?? 'Resend code')
                    : l10n?.resendCodeIn(_resendCountdown) ?? 
                      'Resend code in ${_resendCountdown}s',
                style: TextStyle(
                  color: _canResend
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

