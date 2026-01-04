import 'dart:math';
import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/screens/auth/views/components/sign_up_form.dart';
import 'package:shop/screens/auth/views/components/verification_screen_content.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/utils/account_type_manager.dart';
import 'package:shop/services/user_service.dart';
import 'package:shop/services/auth_api_service.dart';
import 'package:shop/services/image_upload_service.dart';
import 'package:shop/services/google_places_service.dart';
import 'package:shop/screens/auth/views/components/custom_phone_input.dart';
import 'package:shop/components/custom_country_picker.dart';
import 'package:shop/utils/phone_formatter.dart';
import 'package:shop/main.dart';
import 'package:shop/models/category_model.dart';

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
  String? _emailVerificationCode; // Store the generated email code
  bool _hasAttemptedSubmit = false; // Track if user tried to submit step 3
  bool _passwordsMatch = false; // Track if passwords match
  bool _confirmPasswordHasText = false; // Track if confirm password field has text
  bool _obscurePassword = true; // Track password visibility
  bool _obscureConfirmPassword = true; // Track confirm password visibility
  String? _createdUserId; // Store the user ID after creation in step 3
  bool _isLoadingStep3 = false; // Loading state for step 3 button
  bool _isLoadingStep4 = false; // Loading state for step 4 button
  
  // Business details fields (step 4)
  final TextEditingController _businessDescriptionController = TextEditingController();
  final TextEditingController _businessAddressController = TextEditingController();
  final TextEditingController _businessPhoneController = TextEditingController();
  final TextEditingController _businessWebsiteController = TextEditingController();
  String? _businessCategory;
  String? _businessImageUrl;
  File? _selectedBusinessImage;
  Country? _businessPhoneCountry;
  String? _businessPhoneCountryCode;
  
  // Google Places Autocomplete
  List<PlacePrediction> _addressPredictions = [];
  bool _isLoadingAddress = false;
  Timer? _addressDebounce;
  bool _isSelectingAddress = false; // Flag to prevent search when selecting

  // Helper function to encode email for use as Firestore document ID
  // This ensures special characters in emails don't cause issues
  String _encodeEmailForDocId(String email) {
    // Use base64url encoding (URL-safe) to handle any email format
    final bytes = utf8.encode(email);
    return base64Url.encode(bytes).replaceAll('=', ''); // Remove padding
  }

  // Helper function to decode email from document ID
  String _decodeEmailFromDocId(String encodedEmail) {
    try {
      // Add padding if needed
      final padded = encodedEmail + '=' * (4 - encodedEmail.length % 4);
      final bytes = base64Url.decode(padded);
      return utf8.decode(bytes);
    } catch (e) {
      // If decoding fails, return as-is (fallback)
      return encodedEmail;
    }
  }

  @override
  void initState() {
    super.initState();
    // Initialize business phone country to China (default)
    _businessPhoneCountry = Country(name: 'China', code: 'CN', dialCode: '+86');
    _businessPhoneCountryCode = '+86';
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _businessDescriptionController.dispose();
    _businessAddressController.dispose();
    _businessPhoneController.dispose();
    _businessWebsiteController.dispose();
    _addressDebounce?.cancel();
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
        } else if (_isEmailAuth && _email != null) {
          // For email authentication, send verification code (or show code input)
          await _sendEmailVerificationCode();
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
            content: Text(AppLocalizations.of(context)!.pleaseEnterValidPhone),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      return;
    }
    
    if (!mounted) return;
    
    // Ensure we're in phone auth mode
    setState(() {
      _isEmailAuth = false;
    });
    
    // Ensure phone number is in E.164 format (starts with +)
    String phoneNumber = _fullPhoneNumber!;
    if (!phoneNumber.startsWith('+')) {
      phoneNumber = '+$phoneNumber';
    }
    
    // Debug: Print phone number being used
    print('📱 Sending verification code to: $phoneNumber');
    print('   - isEmailAuth: $_isEmailAuth (should be false)');
    print('   - fullPhoneNumber: $_fullPhoneNumber');
    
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
          print('❌ Verification failed: ${e.code} - ${e.message}');
          if (mounted) {
            setState(() {
              _isSendingCode = false;
            });
            final l10n = AppLocalizations.of(context)!;
            String errorMessage = l10n.failedToSendVerificationCode;
            String? actionMessage;
            
            if (e.code == 'invalid-phone-number') {
              errorMessage = l10n.invalidPhoneNumberFormat;
            } else if (e.code == 'too-many-requests') {
              errorMessage = l10n.tooManyVerificationAttempts;
              actionMessage = l10n.tooManyAttemptsMessage;
            } else if (e.code == 'quota-exceeded') {
              errorMessage = l10n.smsQuotaExceeded;
              actionMessage = l10n.smsQuotaExceededMessage;
            } else if (e.code == 'missing-phone-number') {
              errorMessage = l10n.phoneNumberRequired;
            } else if (e.code == 'invalid-verification-code') {
              errorMessage = l10n.invalidVerificationCode;
            } else if (e.message != null) {
              errorMessage = e.message!;
            }
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            errorMessage,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (actionMessage != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        actionMessage,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ],
                ),
                backgroundColor: Theme.of(context).colorScheme.error,
                duration: Duration(seconds: actionMessage != null ? 10 : 5),
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.all(16),
              ),
            );
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          print('✅ Verification code sent successfully. Verification ID: $verificationId');
          print('📱 Resend token: $resendToken');
          print('🔄 Transitioning to verification screen (step 2)');
          if (mounted) {
            setState(() {
              _isEmailAuth = false; // Ensure phone auth mode
              _verificationId = verificationId;
              _isSendingCode = false;
              _currentStep = 2;
            });
            print('✅ State updated: _currentStep = $_currentStep');
            print('   - isEmailAuth: $_isEmailAuth (should be false)');
            print('   - verificationId: ${_verificationId != null ? "set" : "null"}');
            print('   - contactInfo: ${_isEmailAuth ? (_email ?? '') : (_fullPhoneNumber ?? '')}');
            // Show success message with better visibility
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context)!.verificationCodeSentToPhone,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppLocalizations.of(context)!.codeSentToPhoneMessage(phoneNumber),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 6),
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.all(16),
              ),
            );
          } else {
            print('❌ Widget not mounted, cannot update state');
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
            content: Text(AppLocalizations.of(context)!.unexpectedError),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _sendEmailVerificationCode() async {
    if (_email == null || _email!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.pleaseEnterValidEmail),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      return;
    }
    
    if (!mounted) return;
    
    setState(() {
      _isSendingCode = true;
    });
    
    try {
      // Generate a random 6-digit code
      final random = Random();
      final code = (100000 + random.nextInt(900000)).toString();
      _emailVerificationCode = code;
      
      print('📧 Generating email verification code');
      print('   - email: $_email');
      print('   - code: $code');
      print('   ⚠️  FOR TESTING: Your verification code is: $code');
      print('   ⚠️  In production, this code would be sent via email');
      
      // Store code in Firestore with expiration (10 minutes)
      // Encode email for use as document ID to handle special characters
      final emailDocId = _encodeEmailForDocId(_email!);
      final expiresAt = DateTime.now().add(const Duration(minutes: 10));
      
      // Delete any existing code for this email first (to avoid update permission issues)
      final docRef = FirebaseFirestore.instance
          .collection('email_verification_codes')
          .doc(emailDocId);
      
      try {
        await docRef.delete();
      } catch (e) {
        // Ignore if document doesn't exist
      }
      
      // Now create the new code (this will be a create operation, not update)
      await docRef.set({
        'code': code,
        'email': _email,
        'expiresAt': Timestamp.fromDate(expiresAt),
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      print('✅ Code stored in Firestore');
      
      // Trigger email sending via Cloud Function (create a trigger document)
      try {
        // Get current language for email localization
        final locale = Localizations.localeOf(context);
        final languageCode = locale.languageCode;
        
        await FirebaseFirestore.instance
            .collection('email_send_requests')
            .add({
          'to': _email,
          'code': code,
          'type': 'verification',
          'language': languageCode, // Include language for email localization
          'createdAt': FieldValue.serverTimestamp(),
        });
        print('📧 Email send request created - Cloud Function will send email');
      } catch (e) {
        print('⚠️ Could not create email send request: $e');
      }
      
      if (mounted) {
        print('🔄 Setting _currentStep = 2');
        setState(() {
          _isSendingCode = false;
          _currentStep = 2; // Go to verification screen
          _verificationId = 'email_${_email}'; // Use email as verification ID for email auth
        });
        print('✅ State updated: _currentStep = $_currentStep, _isEmailAuth = $_isEmailAuth');
        
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.email_outlined, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n?.verificationCodeSentTitle ?? 'Verification code sent!',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${l10n != null && _email != null ? l10n!.checkEmailForCode(_email!) : 'Please check your email at $_email for the 6-digit verification code.'}\n\n${l10n?.checkSpamFolder ?? 'If you don\'t receive it, check your spam folder.'}',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 6),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
          ),
        );
      } else {
        print('❌ Widget not mounted, cannot update state');
      }
    } catch (e) {
      print('❌ Error generating email code: $e');
      if (mounted) {
        setState(() {
          _isSendingCode = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.unexpectedError),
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
    if (_isEmailAuth) {
      // Resend email verification code
      if (_email != null && _email!.isNotEmpty) {
        print('📧 Resending email verification code to: $_email');
        await _sendEmailVerificationCode();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.unexpectedError),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    } else {
      // Resend phone verification code
    if (_fullPhoneNumber != null && _fullPhoneNumber!.isNotEmpty) {
        print('📱 Resending verification code to: $_fullPhoneNumber');
      await _sendVerificationCode();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.phoneNumberMissing),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
        }
      }
    }
  }

  Future<void> _handleStep3Complete() async {
    // Prevent multiple submissions
    if (_isLoadingStep3) return;
    
    // Mark that user has attempted to submit
    setState(() {
      _hasAttemptedSubmit = true;
      _isLoadingStep3 = true;
    });
    
    // Validate password fields manually since step 3 doesn't use _formKey
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    
    // Validate password
    final passwordError = passwordValidator(context)(password);
    if (passwordError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(passwordError),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }
    
    // Validate password match
    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.passwordsDoNotMatch,
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }
    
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

      // Loading is now shown in button, no need for dialog

      // Create Firebase Auth user account (for both individual and business)
      UserCredential? userCredential;
      if (_isEmailAuth && _email != null && _email!.isNotEmpty) {
        // Create user with email and password
        print('🔐 Creating Firebase Auth user with email: $_email');
        try {
          userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: _email!,
            password: password,
          );
          final userId = userCredential.user?.uid;
          print('✅ Firebase Auth user created successfully: $userId');
          
          // Store the user ID for use in step 4
          if (userId != null) {
            _createdUserId = userId;
            print('💾 Stored user ID for step 4: $_createdUserId');
            
            // Force reload the user to ensure auth state is set
            if (userCredential.user != null) {
              try {
                await userCredential.user!.reload();
                await userCredential.user!.getIdToken(true); // Force token refresh
                print('✅ User reloaded and token refreshed');
              } catch (e) {
                print('⚠️ Error reloading user: $e');
              }
            }
            
            // Wait a moment for auth state to propagate
            await Future.delayed(const Duration(milliseconds: 500));
            
            // Verify auth state is available
            final currentUser = FirebaseAuth.instance.currentUser;
            if (currentUser != null) {
              print('✅ Auth state confirmed: ${currentUser.uid}');
            } else {
              print('⚠️ Auth state not yet available, will retry in step 4');
              // Try one more time with a longer delay
              await Future.delayed(const Duration(milliseconds: 500));
              final retryUser = FirebaseAuth.instance.currentUser;
              if (retryUser != null) {
                print('✅ Auth state confirmed on retry: ${retryUser.uid}');
              } else {
                print('❌ Auth state still not available after retry');
              }
            }
          }
        } catch (e) {
          print('❌ Error creating Firebase Auth user: $e');
          // Check if user already exists
          if (e is FirebaseAuthException && e.code == 'email-already-in-use') {
            // Try to sign in instead
            print('⚠️ User already exists, attempting to sign in...');
            userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
              email: _email!,
              password: password,
            );
            final userId = userCredential.user?.uid;
            print('✅ Signed in existing user: $userId');
            
            // Store the user ID for use in step 4
            if (userId != null) {
              _createdUserId = userId;
              print('💾 Stored user ID for step 4: $_createdUserId');
              
              // Force reload the user to ensure auth state is set
              if (userCredential.user != null) {
                try {
                  await userCredential.user!.reload();
                  await userCredential.user!.getIdToken(true); // Force token refresh
                  print('✅ User reloaded and token refreshed');
                } catch (e) {
                  print('⚠️ Error reloading user: $e');
                }
              }
              
              // Wait a moment for auth state to propagate
              await Future.delayed(const Duration(milliseconds: 500));
              
              // Verify auth state is available
              final currentUser = FirebaseAuth.instance.currentUser;
              if (currentUser != null) {
                print('✅ Auth state confirmed: ${currentUser.uid}');
              } else {
                print('⚠️ Auth state not yet available, will retry in step 4');
                // Try one more time with a longer delay
                await Future.delayed(const Duration(milliseconds: 500));
                final retryUser = FirebaseAuth.instance.currentUser;
                if (retryUser != null) {
                  print('✅ Auth state confirmed on retry: ${retryUser.uid}');
                } else {
                  print('❌ Auth state still not available after retry');
                }
              }
            }
          } else {
            rethrow;
          }
        }
      } else if (!_isEmailAuth && _fullPhoneNumber != null) {
        // For phone auth, user should already be created during verification
        // But if not, we need to handle it
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser == null) {
          print('❌ Phone authentication user not found');
          throw Exception('Phone authentication user not found. Please verify your phone number again.');
        }
        print('✅ Using existing phone auth user: ${currentUser.uid}');
        
        // Store the user ID for use in step 4
        _createdUserId = currentUser.uid;
        print('💾 Stored user ID for step 4: $_createdUserId');
        
        // Wait a moment for auth state to propagate (if needed)
        await Future.delayed(const Duration(milliseconds: 300));
      } else {
        print('❌ No valid authentication method');
        throw Exception('No valid authentication method');
      }

      // For business accounts, save basic user data (business details will be collected in tutorial)
      if (_accountType == 'business') {
        // Save business account with just businessName (from step 1)
        // Business details (category, address, etc.) will be collected in the in-app tutorial
        await UserService.saveUserData(
          firstName: firstName, // This will be saved as businessName in the service
          language: language,
          additionalData: {
            ...additionalData,
            'businessName': firstName, // Ensure businessName is set
            'tutorialCompleted': false, // Flag to indicate tutorial is not completed yet
          },
        );
      } else {
        // Save user data to Firestore for individual accounts
        await UserService.saveUserData(
          firstName: firstName,
          language: language,
          additionalData: additionalData,
        );
      }

      // Reset loading state
      if (mounted) {
        setState(() {
          _isLoadingStep3 = false;
        });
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
      // Reset loading state
      if (mounted) {
        setState(() {
          _isLoadingStep3 = false;
        });
        
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.failedToSaveUserData,
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _pickBusinessImage(ImageSource source) async {
    try {
      final File? image = await ImageUploadService.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedBusinessImage = image;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.failedToPickImage),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _pickBusinessImageFromFiles() async {
    try {
      // For file picker, we'll use a platform channel or file_picker package
      // For now, show a dialog explaining to use file manager
      // Note: This requires file_picker package to be added
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please use your device file manager to select a JPG or PNG file'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      // TODO: Implement proper file picker when file_picker package is added
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.failedToPickImage),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _showCategoryPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(defaultBorderRadious * 2),
              topRight: Radius.circular(defaultBorderRadious * 2),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: defaultPadding / 2),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).dividerColor.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: defaultPadding),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                  child: Text(
                    AppLocalizations.of(context)?.selectCategory ?? 'Select Category',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(height: defaultPadding),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: getDemoCategoriesWithImage(context).length,
                    itemBuilder: (context, index) {
                      final category = getDemoCategoriesWithImage(context)[index];
                      return ListTile(
                        title: Text(category.title),
                        onTap: () {
                          setState(() {
                            _businessCategory = category.title;
                          });
                          Navigator.pop(context);
                        },
                        selected: _businessCategory == category.title,
                      );
                    },
                  ),
                ),
                const SizedBox(height: defaultPadding),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _onAddressChanged(String query) async {
    // Don't search if we're programmatically setting the address
    if (_isSelectingAddress) {
      return;
    }
    
    _addressDebounce?.cancel();
    
    if (query.isEmpty) {
      setState(() {
        _addressPredictions = [];
        _isLoadingAddress = false;
      });
      return;
    }

    // Only search if query has at least 3 characters to avoid too many results
    if (query.length < 3) {
      setState(() {
        _addressPredictions = [];
        _isLoadingAddress = false;
      });
      return;
    }

    setState(() {
      _isLoadingAddress = true;
    });

    _addressDebounce = Timer(const Duration(milliseconds: 500), () async {
      // Double check we're not selecting
      if (_isSelectingAddress || !mounted) {
        return;
      }
      
      final predictions = await GooglePlacesService.getAutocompletePredictions(
        query,
        language: Localizations.localeOf(context).languageCode,
      );
      
      // Filter out any predictions with empty mainText or description
      final validPredictions = predictions.where((p) => 
        p.mainText.isNotEmpty && 
        p.description.isNotEmpty &&
        p.placeId.isNotEmpty
      ).toList();
      
      if (mounted && !_isSelectingAddress) {
        setState(() {
          _addressPredictions = validPredictions;
          _isLoadingAddress = false;
        });
      }
    });
  }

  Future<void> _selectAddress(PlacePrediction prediction) async {
    // Cancel any pending searches
    _addressDebounce?.cancel();
    
    // Set flag to prevent search trigger BEFORE clearing predictions
    _isSelectingAddress = true;
    
    // Clear predictions immediately
    setState(() {
      _addressPredictions = [];
      _isLoadingAddress = false;
    });

    // Optionally fetch place details for more precise address
    final details = await GooglePlacesService.getPlaceDetails(prediction.placeId);
    final selectedAddress = details?.formattedAddress ?? prediction.description;
    
    if (mounted) {
      // Set the address text while flag is set (onChanged will check flag and return early)
      _businessAddressController.text = selectedAddress;
      
      // Move cursor to end
      _businessAddressController.selection = TextSelection.fromPosition(
        TextPosition(offset: selectedAddress.length),
      );
      
      // Reset flag after a longer delay to ensure text field has fully updated
      // This prevents the onChanged callback from triggering a new search
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _isSelectingAddress = false;
        }
      });
    } else {
      _isSelectingAddress = false;
    }
  }

  Future<void> _showImageSourceDialog() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(defaultBorderRadious * 2),
              topRight: Radius.circular(defaultBorderRadious * 2),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: defaultPadding / 2),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).dividerColor.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: defaultPadding),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                  child: Text(
                    'Select Photo',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(height: defaultPadding * 1.5),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Choose from Gallery'),
                  subtitle: const Text('Select a photo from your gallery'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickBusinessImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Take a Picture'),
                  subtitle: const Text('Capture a new photo with camera'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickBusinessImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.folder),
                  title: const Text('Choose from Files'),
                  subtitle: const Text('Select JPG or PNG file from device'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickBusinessImageFromFiles();
                  },
                ),
                const SizedBox(height: defaultPadding),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleStep4Complete() async {
    // Prevent multiple submissions
    if (_isLoadingStep4) return;
    
    final l10n = AppLocalizations.of(context);
    // Validate business fields
    if (_businessCategory == null || _businessCategory!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n?.pleaseSelectCategory ?? 'Please select a category'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    // Set loading state
    setState(() {
      _isLoadingStep4 = true;
    });

    try {
      // Upload business image if selected
      String? uploadedImageUrl = _businessImageUrl;
      if (_selectedBusinessImage != null) {
        try {
          // Use stored user ID from step 3, or get current user, or fallback to email/phone
          String? userId = _createdUserId;
          
          // If we don't have stored ID, try to get from current user
          if (userId == null) {
            final currentUser = FirebaseAuth.instance.currentUser;
            userId = currentUser?.uid;
            print('🔍 Current user from FirebaseAuth: ${userId ?? "null"}');
          } else {
            print('✅ Using stored user ID from step 3: $userId');
          }
          
          // Final fallback
          if (userId == null) {
            userId = _email ?? _fullPhoneNumber ?? 'temp';
            print('⚠️ Using fallback user ID: $userId');
          }
          
          print('📤 Uploading image with user ID: $userId');
          uploadedImageUrl = await ImageUploadService.uploadProfileImage(_selectedBusinessImage!, userId: userId);
        } catch (e) {
          if (mounted) {
            setState(() {
              _isLoadingStep4 = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${l10n?.failedToPickImage ?? "Failed to upload image"}: $e'),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
          return;
        }
      }

      // For business accounts, _name is the business name from step 1
      final businessName = _name ?? '';
      
      if (businessName.isEmpty) {
        if (mounted) {
          setState(() {
            _isLoadingStep4 = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n?.requiredField ?? 'Business name is required'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        return;
      }

      // Register business user via API
      // For business accounts, we use business name as firstName (API requirement)
      final response = await AuthApiService.registerBusiness(
        email: _email ?? '',
        firstName: businessName, // Use business name as firstName (API requirement)
        lastName: null, // No lastName for business
        phone: _phone,
        businessName: businessName, // Use the actual business name from step 1
        businessCategory: _businessCategory!,
        businessDescription: null,
        businessAddress: _businessAddressController.text.isNotEmpty 
            ? _businessAddressController.text 
            : null,
        businessPhone: _businessPhoneController.text.isNotEmpty 
            ? (_businessPhoneCountryCode != null 
                ? '$_businessPhoneCountryCode${PhoneFormatter.unformatPhoneNumber(_businessPhoneController.text)}'
                : _businessPhoneController.text)
            : null,
        businessWebsite: _businessWebsiteController.text.isNotEmpty 
            ? _businessWebsiteController.text 
            : null,
        businessImage: uploadedImageUrl,
      );

      // Reset loading state
      if (mounted) {
        setState(() {
          _isLoadingStep4 = false;
        });
      }

      if (response['success'] == true) {
        // Navigate to main app
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            entryPointScreenRoute,
            (route) => false,
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['error'] ?? (l10n?.failedToSaveUserData ?? 'Failed to register business')),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    } catch (e) {
      // Reset loading state
      if (mounted) {
        setState(() {
          _isLoadingStep4 = false;
        });
        
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.errorOccurred}: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Widget _buildImagePlaceholder(BuildContext context) {
    return Center(
      child: ClipOval(
        child: Container(
          width: 150,
          height: 150,
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_photo_alternate,
                size: 48,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 8),
              Text(
                'Tap to add image',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Column(
        children: [
          // Image carousel (ignores top safe area)
          SizedBox(
            height: screenHeight * 0.25,
            child: const AuthImageCarousel(height: 0.25),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              bottom: true,
              child: SingleChildScrollView(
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
                                Builder(
                                  builder: (context) {
                                    print('📱 Rendering verification screen (step 2)');
                                    print('   - isEmail: $_isEmailAuth');
                                    print('   - contactInfo: ${_isEmailAuth ? (_email ?? '') : (_fullPhoneNumber ?? '')}');
                                    print('   - verificationId: ${_verificationId != null ? "set (${_verificationId!.substring(0, 20)}...)" : "null"}');
                                    return const SizedBox.shrink();
                                  },
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.arrow_back),
                                      onPressed: () {
                                        setState(() {
                                          _currentStep = 1;
                                        });
                                      },
                                    ),
                                    Expanded(
                                      child: Text(
                                        l10n?.step2 ?? "Verification",
                                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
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
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.arrow_back),
                                      onPressed: () {
                                        setState(() {
                                          _currentStep = 2;
                                        });
                                      },
                                    ),
                                    Expanded(
                                      child: Text(
                                        l10n?.step3 ?? "Password & Terms",
                                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: defaultPadding),
                                TextFormField(
                                  controller: _passwordController,
                                  validator: passwordValidator(context),
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.next,
                                  onChanged: (value) {
                                    // Check if passwords match when password field changes
                                    setState(() {
                                      _passwordsMatch = value.isNotEmpty 
                                          && _confirmPasswordController.text.isNotEmpty
                                          && value == _confirmPasswordController.text;
                                    });
                                  },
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
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword ? Icons.visibility : Icons.visibility_off,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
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
                                  obscureText: _obscureConfirmPassword,
                                  textInputAction: TextInputAction.done,
                                  onChanged: (value) {
                                    // Check if passwords match when confirm password field changes
                                    setState(() {
                                      _confirmPasswordHasText = value.isNotEmpty;
                                      _passwordsMatch = value.isNotEmpty 
                                          && _passwordController.text.isNotEmpty
                                          && value == _passwordController.text;
                                    });
                                  },
                                  decoration: InputDecoration(
                                    hintText: l10n?.confirmPasswordHint,
                                    helperText: _confirmPasswordHasText
                                        ? (_passwordsMatch 
                                            ? (l10n?.passwordsMatch ?? 'Passwords match') 
                                            : (l10n?.passwordsDoNotMatch ?? 'Passwords do not match'))
                                        : null,
                                    helperMaxLines: 1,
                                    helperStyle: TextStyle(
                                      color: _confirmPasswordHasText
                                          ? (_passwordsMatch 
                                              ? Colors.green 
                                              : Theme.of(context).colorScheme.error)
                                          : null,
                                    ),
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
                                    suffixIcon: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (_confirmPasswordHasText)
                                          Padding(
                                            padding: const EdgeInsets.only(left: 8),
                                            child: Icon(
                                              _passwordsMatch ? Icons.check_circle : Icons.error,
                                              color: _passwordsMatch 
                                                  ? Colors.green 
                                                  : Theme.of(context).colorScheme.error,
                                              size: 20,
                                            ),
                                          ),
                                        IconButton(
                                          icon: Icon(
                                            _obscureConfirmPassword ? Icons.visibility : Icons.visibility_off,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _obscureConfirmPassword = !_obscureConfirmPassword;
                                            });
                                          },
                                        ),
                                      ],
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
                                if (!_agreeToTerms && _hasAttemptedSubmit)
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
                                    onPressed: _isLoadingStep3 ? null : _handleStep3Complete,
                                    child: _isLoadingStep3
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
                                        : Text(l10n?.continueButton ?? "Continue"),
                                  ),
                                ),
                              ],

                              // Step 4 removed - business details are now collected in the in-app tutorial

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
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
    );
  }
}
