import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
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
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCountdown > 0) {
        setState(() {
          _resendCountdown--;
        });
      } else {
        if (mounted) {
          setState(() {
            _canResend = true;
          });
        }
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

  String _getUserFriendlyErrorMessage(dynamic error) {
    final errorString = error.toString();
    final l10n = AppLocalizations.of(context)!;
    if (errorString.contains('code_expired')) {
      return l10n.verificationCodeExpired;
    } else if (errorString.contains('invalid_code')) {
      return l10n.invalidVerificationCode;
    } else if (errorString.contains('missing_verification')) {
      return l10n.verificationError;
    }
    return l10n.unexpectedError;
  }

  Future<void> _verifyCode() async {
    if (_enteredCode.length != 6) return;
    
    // For email verification, verify against Firestore
    if (widget.isEmail) {
      setState(() {
        _isVerifying = true;
      });
      
      try {
        // Encode email for document ID lookup (must match encoding used when storing)
        String emailDocId = widget.contactInfo;
        try {
          // Try to encode if it looks like an email (contains @)
          if (widget.contactInfo.contains('@')) {
            final bytes = utf8.encode(widget.contactInfo);
            emailDocId = base64Url.encode(bytes).replaceAll('=', '');
          }
        } catch (e) {
          // If encoding fails, use original
          emailDocId = widget.contactInfo;
        }
        
        // Check code in Firestore
        final doc = await FirebaseFirestore.instance
            .collection('email_verification_codes')
            .doc(emailDocId)
            .get();
        
        if (!doc.exists) {
          throw Exception('code_expired');
        }
        
        final data = doc.data()!;
        final storedCode = data['code'] as String;
        final expiresAt = (data['expiresAt'] as Timestamp).toDate();
        
        // Check if expired
        if (DateTime.now().isAfter(expiresAt)) {
          await doc.reference.delete();
          throw Exception('code_expired');
        }
        
        // Verify code
        if (_enteredCode != storedCode) {
          throw Exception('invalid_code');
        }
        
        // Code is valid - delete it
        await doc.reference.delete();
        
        print('✅ Email verification code verified successfully');
        
        if (mounted) {
          setState(() {
            _isVerifying = false;
          });
          widget.onVerified?.call();
        }
      } catch (e) {
        print('❌ Email verification failed: $e');
        if (mounted) {
          setState(() {
            _isVerifying = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _getUserFriendlyErrorMessage(e),
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
      return;
    }
    
    // Phone verification

    setState(() {
      _isVerifying = true;
    });

    try {
      // Phone verification with Firebase
      if (widget.verificationId == null) {
        throw Exception('missing_verification');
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
    } catch (e) {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.invalidVerificationCode,
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _checkEmailVerification() async {
    setState(() {
      _isVerifying = true;
    });

    try {
      // Reload user to get latest email verification status
      await FirebaseAuth.instance.currentUser?.reload();
      final user = FirebaseAuth.instance.currentUser;
      
      if (user != null && user.emailVerified) {
        // Email is verified
        if (mounted) {
          setState(() {
            _isVerifying = false;
          });
          widget.onVerified?.call();
        }
      } else {
        // Email not verified yet
        if (mounted) {
          setState(() {
            _isVerifying = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.emailNotVerifiedYet,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppLocalizations.of(context)!.emailVerificationInstructions(widget.contactInfo),
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 6),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16),
            ),
          );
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
              AppLocalizations.of(context)!.unexpectedError,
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
            widget.isEmail 
                ? (l10n?.verificationCodeSent ?? 'Verification email sent')
                : (l10n?.verificationCodeSent ?? 'Verification code sent'),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: defaultPadding / 2),
          Text(
            widget.isEmail
                ? '${l10n?.verificationCodeSentTo ?? "We've sent a verification code to"} ${widget.contactInfo}\n\nPlease check your inbox and enter the 6-digit code below:'
                : '${l10n?.verificationCodeSentTo ?? "We've sent a verification code to"} ${widget.contactInfo}\n\nEnter the 6-digit code below:',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.7),
                ),
          ),
          const SizedBox(height: defaultPadding * 2),
          // Show code input for BOTH email and phone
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
                    ? (widget.isEmail 
                        ? (l10n?.resendCode ?? 'Resend email')
                        : (l10n?.resendCode ?? 'Resend code'))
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

