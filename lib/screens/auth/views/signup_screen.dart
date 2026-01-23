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
    // Mark that user has attempted to submit
    setState(() {
      _hasAttemptedSubmit = true;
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
    
    // If business account, go to step 4 for business details
    if (_accountType == 'business') {
      setState(() {
        _currentStep = 4;
        _hasAttemptedSubmit = false;
      });
      return;
    }
    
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
          print('✅ Firebase Auth user created successfully: ${userCredential.user?.uid}');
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
            print('✅ Signed in existing user: ${userCredential.user?.uid}');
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
      } else {
        print('❌ No valid authentication method');
        throw Exception('No valid authentication method');
      }

      // If business account, we'll handle registration in step 4
      if (_accountType == 'business') {
        // Close loading indicator
        if (mounted) {
          Navigator.of(context).pop(); // Close loading dialog
        }
        // Go to step 4 for business details
        setState(() {
          _currentStep = 4;
        });
        return;
      }

      // Save user data to Firestore for individual accounts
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
                    'Select Category',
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
    _addressDebounce?.cancel();
    
    if (query.isEmpty) {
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
      final predictions = await GooglePlacesService.getAutocompletePredictions(
        query,
        language: Localizations.localeOf(context).languageCode,
      );
      
      if (mounted) {
        setState(() {
          _addressPredictions = predictions;
          _isLoadingAddress = false;
        });
      }
    });
  }

  Future<void> _selectAddress(PlacePrediction prediction) async {
    setState(() {
      _businessAddressController.text = prediction.description;
      _addressPredictions = [];
    });

    // Optionally fetch place details for more precise address
    final details = await GooglePlacesService.getPlaceDetails(prediction.placeId);
    if (details != null && mounted) {
      setState(() {
        _businessAddressController.text = details.formattedAddress;
      });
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

    try {
      // Upload business image if selected
      String? uploadedImageUrl = _businessImageUrl;
      if (_selectedBusinessImage != null) {
        try {
          uploadedImageUrl = await ImageUploadService.uploadProfileImage(_selectedBusinessImage!);
        } catch (e) {
          if (mounted) {
            Navigator.of(context).pop(); // Close loading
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

      // Extract first name from full name
      final firstName = _name?.split(' ').first ?? _name ?? '';
      final lastName = _name?.split(' ').skip(1).join(' ') ?? '';

      // Register business user via API
      final response = await AuthApiService.registerBusiness(
        email: _email ?? '',
        firstName: firstName,
        lastName: lastName.isNotEmpty ? lastName : null,
        phone: _phone,
        businessName: firstName, // Use first name as business name
        businessCategory: _businessCategory!,
        businessDescription: _businessDescriptionController.text.isNotEmpty 
            ? _businessDescriptionController.text 
            : null,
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

      // Close loading indicator
      if (mounted) {
        Navigator.of(context).pop();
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
      // Close loading indicator
      if (mounted) {
        Navigator.of(context).pop();
      }

      if (mounted) {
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
                                    final verIdPreview = _verificationId != null
                                      ? (_verificationId!.length > 20
                                        ? '${_verificationId!.substring(0, 20)}...'
                                        : _verificationId!)
                                      : 'null';
                                    print('   - verificationId: ${_verificationId != null ? "set ($verIdPreview)" : "null"}');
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
                                    onPressed: _handleStep3Complete,
                                    child: Text(l10n?.continueButton ?? "Continue"),
                                  ),
                                ),
                              ],

                              // Step 4: Business Details (only for business accounts)
                              if (_currentStep == 4) ...[
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.arrow_back),
                                      onPressed: () {
                                        setState(() {
                                          _currentStep = 3;
                                        });
                                      },
                                    ),
                                    Expanded(
                                      child: Text(
                                        l10n?.businessInformation ?? 'Business Information',
                                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: defaultPadding),
                                SingleChildScrollView(
                                  physics: const ClampingScrollPhysics(),
                                  child: Padding(
                                    padding: EdgeInsets.zero,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Category Label (no margin)
                                        Text(
                                          'Category *',
                                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                        const SizedBox(height: defaultPadding / 2),
                                        // Category Dropdown (no left margin, custom UI)
                                        SizedBox(
                                          width: 200,
                                          child: GestureDetector(
                                            onTap: _showCategoryPicker,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: defaultPadding,
                                                vertical: defaultPadding * 0.75,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.transparent,
                                                border: Border.all(
                                                  color: Theme.of(context).dividerColor.withOpacity(0.3),
                                                ),
                                                borderRadius: BorderRadius.circular(defaultBorderRadious),
                                              ),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      _businessCategory ?? 'Select category',
                                                      style: Theme.of(context).textTheme.bodyMedium,
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  Icon(
                                                    Icons.arrow_drop_down,
                                                    color: Theme.of(context).colorScheme.onSurface,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: defaultPadding),
                                        TextFormField(
                                          controller: _businessDescriptionController,
                                          maxLines: 4,
                                          decoration: InputDecoration(
                                            labelText: l10n?.descriptionLabel ?? 'Description',
                                            hintText: l10n?.describeBusinessHint ?? 'Describe your business',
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
                                          ),
                                        ),
                                        const SizedBox(height: defaultPadding),
                                        // Address with Google Places Autocomplete
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextFormField(
                                              controller: _businessAddressController,
                                              onChanged: _onAddressChanged,
                                              decoration: InputDecoration(
                                                labelText: l10n?.addressLabel ?? 'Address',
                                                hintText: l10n?.enterAddressHint ?? 'Enter business address',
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
                                                prefixIcon: const Icon(Icons.location_on),
                                                suffixIcon: _isLoadingAddress
                                                    ? const SizedBox(
                                                        width: 20,
                                                        height: 20,
                                                        child: Padding(
                                                          padding: EdgeInsets.all(12.0),
                                                          child: CircularProgressIndicator(strokeWidth: 2),
                                                        ),
                                                      )
                                                    : const Icon(Icons.search),
                                              ),
                                            ),
                                            if (_addressPredictions.isNotEmpty)
                                              Container(
                                                margin: const EdgeInsets.only(top: 4),
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context).scaffoldBackgroundColor,
                                                  border: Border.all(
                                                    color: Theme.of(context).dividerColor,
                                                  ),
                                                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black.withOpacity(0.1),
                                                      blurRadius: 4,
                                                      offset: const Offset(0, 2),
                                                    ),
                                                  ],
                                                ),
                                                constraints: const BoxConstraints(maxHeight: 200),
                                                child: ListView.builder(
                                                  shrinkWrap: true,
                                                  itemCount: _addressPredictions.length,
                                                  itemBuilder: (context, index) {
                                                    final prediction = _addressPredictions[index];
                                                    return ListTile(
                                                      dense: true,
                                                      leading: const Icon(Icons.location_on, size: 20),
                                                      title: Text(
                                                        prediction.mainText,
                                                        style: Theme.of(context).textTheme.bodyMedium,
                                                      ),
                                                      subtitle: Text(
                                                        prediction.secondaryText,
                                                        style: Theme.of(context).textTheme.bodySmall,
                                                      ),
                                                      onTap: () => _selectAddress(prediction),
                                                    );
                                                  },
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: defaultPadding),
                                        // Business Phone with Country Code (same UI as signup)
                                        CustomPhoneInput(
                                          controller: _businessPhoneController,
                                          initialCountryCode: 'CN',
                                          hintText: l10n?.enterPhoneNumber ?? 'Enter phone number',
                                          onCountryChanged: (country) {
                                            if (mounted) {
                                              setState(() {
                                                _businessPhoneCountry = country;
                                                _businessPhoneCountryCode = country.dialCode;
                                              });
                                              // Reformat phone number when country changes
                                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                                if (mounted && _businessPhoneController.text.isNotEmpty) {
                                                  final unformatted = PhoneFormatter.unformatPhoneNumber(_businessPhoneController.text);
                                                  final formatted = PhoneFormatter.formatPhoneNumber(unformatted, country);
                                                  if (_businessPhoneController.text != formatted) {
                                                    _businessPhoneController.value = TextEditingValue(
                                                      text: formatted,
                                                      selection: TextSelection.collapsed(offset: formatted.length),
                                                    );
                                                  }
                                                }
                                              });
                                            }
                                          },
                                        ),
                                        const SizedBox(height: defaultPadding),
                                        TextFormField(
                                          controller: _businessWebsiteController,
                                          keyboardType: TextInputType.url,
                                          decoration: InputDecoration(
                                            labelText: l10n?.websiteLabel ?? 'Website',
                                            hintText: 'https://example.com',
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
                                            prefixIcon: const Icon(Icons.language),
                                          ),
                                        ),
                                        const SizedBox(height: defaultPadding),
                                        // Business Logo Upload
                                        Text(
                                          l10n?.businessLogo ?? 'Business Logo',
                                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                        const SizedBox(height: defaultPadding / 2),
                                        GestureDetector(
                                          onTap: _showImageSourceDialog,
                                          child: Container(
                                            width: double.infinity,
                                            height: 150,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: Theme.of(context).dividerColor,
                                                width: 1,
                                              ),
                                              borderRadius: BorderRadius.circular(defaultBorderRadious),
                                            ),
                                            child: _selectedBusinessImage != null
                                                ? ClipRRect(
                                                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                                                    child: Image.file(
                                                      _selectedBusinessImage!,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  )
                                                : _businessImageUrl != null && _businessImageUrl!.isNotEmpty
                                                    ? ClipRRect(
                                                        borderRadius: BorderRadius.circular(defaultBorderRadious),
                                                        child: Image.network(
                                                          _businessImageUrl!,
                                                          fit: BoxFit.cover,
                                                          errorBuilder: (context, error, stackTrace) {
                                                            return _buildImagePlaceholder(context);
                                                          },
                                                        ),
                                                      )
                                                    : _buildImagePlaceholder(context),
                                          ),
                                        ),
                                        const SizedBox(height: defaultPadding * 2),
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton(
                                            onPressed: _handleStep4Complete,
                                            child: Text(l10n?.completeRegistration ?? "Complete Registration"),
                                          ),
                                        ),
                                      ],
                                    ),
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
                  ),
                ],
              ),
    );
  }
}
