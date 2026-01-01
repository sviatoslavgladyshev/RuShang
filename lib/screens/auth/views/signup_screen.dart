import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/screens/auth/views/components/sign_up_form.dart';
import 'package:shop/screens/auth/views/components/verification_screen_content.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/utils/account_type_manager.dart';
import 'package:shop/services/user_service.dart';
import 'package:shop/main.dart';

import '../../../constants.dart';
import 'components/auth_image_carousel.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  int _currentStep = 1;
  bool _agreeToTerms = false;
  String? _accountType = 'individual';
  bool _isEmailAuth = true;
  String? _name;
  String? _email;
  String? _phone;
  String? _countryCode;
  String? _fullPhoneNumber;
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  String? _verificationId;
  bool _isSendingCode = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleStep1Next() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      // Data should already be collected via _handleStep1Data callback
      if ((_isEmailAuth && _email != null && _email!.isNotEmpty) ||
          (!_isEmailAuth && _fullPhoneNumber != null && _fullPhoneNumber!.isNotEmpty)) {
        
        // If phone authentication, send verification code
        if (!_isEmailAuth && _fullPhoneNumber != null) {
          await _sendVerificationCode();
        } else {
          setState(() {
            _currentStep = 2;
          });
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.requiredField ?? 'Please fill all fields',
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _sendVerificationCode() async {
    if (_fullPhoneNumber == null || _fullPhoneNumber!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please enter a valid phone number'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      return;
    }
    
    if (!mounted) return;
    
    // Ensure phone number is in E.164 format (starts with +)
    String phoneNumber = _fullPhoneNumber!;
    if (!phoneNumber.startsWith('+')) {
      phoneNumber = '+$phoneNumber';
    }
    
    // Debug: Print phone number being used
    print('Sending verification code to: $phoneNumber');
    
    setState(() {
      _isSendingCode = true;
    });

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) {
          // Auto-verification completed (Android only)
          print('Auto-verification completed');
          if (mounted) {
            setState(() {
              _isSendingCode = false;
              _currentStep = 2;
            });
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          print('Verification failed: ${e.code} - ${e.message}');
          if (mounted) {
            setState(() {
              _isSendingCode = false;
            });
            String errorMessage = 'Failed to send verification code';
            if (e.code == 'invalid-phone-number') {
              errorMessage = 'Invalid phone number format. Please check your number.';
            } else if (e.code == 'too-many-requests') {
              errorMessage = 'Too many requests. Please try again later.';
            } else if (e.message != null) {
              errorMessage = e.message!;
            }
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(errorMessage),
                backgroundColor: Theme.of(context).colorScheme.error,
                duration: const Duration(seconds: 5),
              ),
            );
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          print('Verification code sent successfully. Verification ID: $verificationId');
          print('Resend token: $resendToken');
          if (mounted) {
            setState(() {
              _verificationId = verificationId;
              _isSendingCode = false;
              _currentStep = 2;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Verification code sent to $phoneNumber\nPlease check your messages. If you don\'t receive it, check:\n1. SMS region is enabled in Firebase Console\n2. Phone auth is enabled\n3. Try resending in 60 seconds'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 8),
              ),
            );
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          print('Code auto-retrieval timeout. Verification ID: $verificationId');
          if (mounted) {
            _verificationId = verificationId;
          }
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e, stackTrace) {
      print('Exception sending verification code: $e');
      print('Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          _isSendingCode = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  void _handleStep1Data({
    required String name,
    required bool isEmail,
    String? email,
    String? phone,
    String? countryCode,
    String? fullPhoneNumber,
  }) {
    setState(() {
      _name = name;
      _isEmailAuth = isEmail;
      _email = email;
      _phone = phone;
      _countryCode = countryCode;
      _fullPhoneNumber = fullPhoneNumber;
    });
  }

  void _handleVerificationComplete() {
    setState(() {
      _currentStep = 3;
    });
  }

  Future<void> _handleResendCode() async {
    if (_fullPhoneNumber != null && _fullPhoneNumber!.isNotEmpty) {
      print('Resending verification code to: $_fullPhoneNumber');
      await _sendVerificationCode();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Phone number is missing. Please go back and enter your phone number again.'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _handleStep3Complete() async {
    if (_formKey.currentState!.validate()) {
      if (!_agreeToTerms) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.agreeToTermsError,
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
        return;
      }

      // Save account type
      AccountTypeManager.setAccountType(_accountType);
      
      // Get current language from app state or SharedPreferences
      String language;
      try {
        final appState = MyApp.of(context);
        if (appState != null) {
          language = appState.locale.languageCode;
        } else {
          language = await UserService.getCurrentLanguage();
        }
      } catch (e) {
        language = await UserService.getCurrentLanguage();
      }

      // Save user data to Firestore
      try {
        // Extract first name from full name (take first word)
        final firstName = _name?.split(' ').first ?? _name ?? '';
        
        if (firstName.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.requiredField ?? 'First name is required',
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
          return;
        }

        // Prepare additional user data
        final additionalData = <String, dynamic>{
          'accountType': _accountType,
          'email': _email,
          'phone': _phone,
          'countryCode': _countryCode,
          'fullPhoneNumber': _fullPhoneNumber,
          'isEmailAuth': _isEmailAuth,
        };

        // Show loading indicator
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Save user data to Firestore
        await UserService.saveUserData(
          firstName: firstName,
          language: language,
          additionalData: additionalData,
        );

        // Close loading indicator
        if (mounted) {
          Navigator.of(context).pop(); // Close loading dialog
        }

        // Navigate to main app
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            entryPointScreenRoute,
            (route) => false,
          );
        }
      } catch (e) {
        // Close loading indicator if still open
        if (mounted) {
          Navigator.of(context).pop(); // Close loading dialog if open
        }

        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to save user data: ${e.toString()}',
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: IntrinsicHeight(
        child: Column(
          children: [
                    // Image carousel (ignores top safe area)
                    SizedBox(
                      height: screenHeight * 0.25,
                      child: const AuthImageCarousel(height: 0.25),
                    ),
                    Expanded(
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: defaultPadding,
                            vertical: defaultPadding * 1.5,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Step 1: Basic Information
                              if (_currentStep == 1) ...[
                  Text(
                                  l10n?.letsGetStarted ?? "Let's get started!",
                                  style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: defaultPadding),
                  Text(
                                  l10n?.signUpDescription ?? "Please enter your valid data in order to create an account.",
                  ),
                  const SizedBox(height: defaultPadding),
                  Text(
                                  l10n?.accountType ?? "Account Type",
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _accountType = 'individual';
                              });
                            },
                            borderRadius: BorderRadius.circular(defaultBorderRadious),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: defaultPadding * 0.75,
                                vertical: defaultPadding * 0.75,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _accountType == 'individual'
                                      ? primaryColor
                                      : blackColor20,
                                  width: _accountType == 'individual' ? 2 : 1.5,
                                ),
                                borderRadius: BorderRadius.circular(defaultBorderRadious),
                                color: _accountType == 'individual'
                                    ? primaryColor.withOpacity(0.08)
                                    : Colors.transparent,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person_outline,
                                    color: _accountType == 'individual'
                                        ? primaryColor
                                        : blackColor60,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 10),
                                Text(
                                    l10n?.individual ?? "Individual",
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: _accountType == 'individual'
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: _accountType == 'individual'
                                          ? primaryColor
                                          : blackColor80,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: defaultPadding),
                      Expanded(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _accountType = 'business';
                              });
                            },
                            borderRadius: BorderRadius.circular(defaultBorderRadious),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: defaultPadding * 0.75,
                                vertical: defaultPadding * 0.75,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _accountType == 'business'
                                      ? primaryColor
                                      : blackColor20,
                                  width: _accountType == 'business' ? 2 : 1.5,
                                ),
                                borderRadius: BorderRadius.circular(defaultBorderRadious),
                                color: _accountType == 'business'
                                    ? primaryColor.withOpacity(0.08)
                                    : Colors.transparent,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.business_outlined,
                                    color: _accountType == 'business'
                                        ? primaryColor
                                        : blackColor60,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 10),
                                Text(
                                    l10n?.business ?? "Business",
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: _accountType == 'business'
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: _accountType == 'business'
                                          ? primaryColor
                                          : blackColor80,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                                const SizedBox(height: defaultPadding),
                                Flexible(
                                  child: SignUpForm(
                                    key: const ValueKey('signup_form'),
                    formKey: _formKey,
                                    shouldValidate: true,
                    accountType: _accountType,
                                    onDataChanged: _handleStep1Data,
                                  ),
                                ),
                                const SizedBox(height: defaultPadding),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _isSendingCode ? null : _handleStep1Next,
                                    child: _isSendingCode
                                        ? SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                Theme.of(context).colorScheme.onPrimary,
                                              ),
                                            ),
                                          )
                                        : Text(l10n?.next ?? "Next"),
                                  ),
                                ),
                              ],

                              // Step 2: Verification
                              if (_currentStep == 2) ...[
                                IconButton(
                                  icon: const Icon(Icons.arrow_back),
                                  onPressed: () {
                                    setState(() {
                                      _currentStep = 1;
                                    });
                                  },
                                ),
                                const SizedBox(height: defaultPadding),
                                Flexible(
                                  child: VerificationScreenContent(
                                    isEmail: _isEmailAuth,
                                    contactInfo: _isEmailAuth ? (_email ?? '') : (_fullPhoneNumber ?? ''),
                                    verificationId: _verificationId,
                                    onVerified: _handleVerificationComplete,
                                    onResend: _handleResendCode,
                                  ),
                                ),
                              ],

                              // Step 3: Password & Terms
                              if (_currentStep == 3) ...[
                                IconButton(
                                  icon: const Icon(Icons.arrow_back),
                                  onPressed: () {
                                    setState(() {
                                      _currentStep = 2;
                                    });
                                  },
                                ),
                                const SizedBox(height: defaultPadding * 0.5),
                                Text(
                                  l10n?.step3 ?? "Password & Terms",
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: defaultPadding),
                                TextFormField(
                                  controller: _passwordController,
                                  validator: passwordValidator(context),
                                  obscureText: true,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    hintText: l10n?.password,
                                    helperText: l10n?.passwordHelperText,
                                    helperMaxLines: 1,
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                                      borderSide: BorderSide(
                                        color: Theme.of(context).dividerColor.withOpacity(0.3),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                                      borderSide: BorderSide(
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                                      borderSide: BorderSide(
                                        color: Theme.of(context).dividerColor.withOpacity(0.3),
                                      ),
                                    ),
                                    prefixIcon: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: defaultPadding * 0.75),
                                      child: SvgPicture.asset(
                                        "assets/icons/Lock.svg",
                                        height: 24,
                                        width: 24,
                                        colorFilter: ColorFilter.mode(
                                          Theme.of(context)
                                              .textTheme
                                              .bodyLarge!
                                              .color!
                                              .withOpacity(0.3),
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: defaultPadding),
                                TextFormField(
                                  controller: _confirmPasswordController,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return l10n?.requiredField;
                                    }
                                    if (value != _passwordController.text) {
                                      return l10n?.confirmPassword != null 
                                          ? "Passwords do not match"
                                          : "Passwords do not match";
                                    }
                                    return null;
                                  },
                                  obscureText: true,
                                  textInputAction: TextInputAction.done,
                                  decoration: InputDecoration(
                                    hintText: l10n?.confirmPasswordHint,
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                                      borderSide: BorderSide(
                                        color: Theme.of(context).dividerColor.withOpacity(0.3),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                                      borderSide: BorderSide(
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                                      borderSide: BorderSide(
                                        color: Theme.of(context).dividerColor.withOpacity(0.3),
                                      ),
                                    ),
                                    prefixIcon: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: defaultPadding * 0.75),
                                      child: SvgPicture.asset(
                                        "assets/icons/Lock.svg",
                                        height: 24,
                                        width: 24,
                                        colorFilter: ColorFilter.mode(
                                          Theme.of(context)
                                              .textTheme
                                              .bodyLarge!
                                              .color!
                                              .withOpacity(0.3),
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                    ),
                                  ),
                  ),
                  const SizedBox(height: defaultPadding),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        onChanged: (value) {
                          setState(() {
                            _agreeToTerms = value ?? false;
                          });
                        },
                        value: _agreeToTerms,
                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text.rich(
                            TextSpan(
                                            text: "${l10n?.agreeWith} ",
                                            style: Theme.of(context).textTheme.bodySmall,
                              children: [
                                TextSpan(
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      Navigator.pushNamed(
                                          context, termsOfServicesScreenRoute);
                                    },
                                                text: "${l10n?.termsOfService} ",
                                  style: const TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                TextSpan(
                                                text: l10n?.privacyPolicy,
                                ),
                              ],
                            ),
                            textAlign: TextAlign.left,
                          ),
                        ),
                      )
                    ],
                  ),
                                if (!_agreeToTerms)
                    Padding(
                                    padding: const EdgeInsets.only(top: defaultPadding / 4),
                      child: Text(
                                      l10n?.agreeToTermsError ?? '',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                                        fontSize: 11,
                        ),
                      ),
                  ),
                                const SizedBox(height: defaultPadding),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _handleStep3Complete,
                                    child: Text(l10n?.continueButton ?? "Continue"),
                                  ),
                                ),
                              ],

                              // Login link (only on step 1)
                              if (_currentStep == 1) ...[
                                const SizedBox(height: defaultPadding),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                                    Text(
                                      l10n?.haveAccount ?? "Do you have an account?",
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, logInScreenRoute);
                        },
                                      child: Text(l10n?.login ?? "Log in"),
                                    )
                                  ],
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
              ),
            );
          },
        ),
    );
  }
}
