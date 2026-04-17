import 'dart:math';
import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/screens/auth/views/components/sign_up_form.dart';
import 'package:expandly/screens/auth/views/components/verification_screen_content.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/utils/account_type_manager.dart';
import 'package:expandly/services/user_service.dart';
import 'package:expandly/services/auth_api_service.dart';
import 'package:expandly/services/auth_service.dart';
import 'package:expandly/services/image_upload_service.dart';
import 'package:expandly/services/google_places_service.dart';
import 'package:expandly/screens/auth/views/components/custom_phone_input.dart';
import 'package:expandly/components/custom_country_picker.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:expandly/utils/phone_formatter.dart';
import 'package:expandly/main.dart';
import 'package:expandly/models/category_model.dart';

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
  String? _emailVerificationCode;
  bool _hasAttemptedSubmit = false;
  bool _passwordsMatch = false;
  bool _confirmPasswordHasText = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  
  final TextEditingController _businessDescriptionController = TextEditingController();
  final TextEditingController _businessAddressController = TextEditingController();
  final TextEditingController _businessPhoneController = TextEditingController();
  final TextEditingController _businessWebsiteController = TextEditingController();
  String? _businessCategory;
  String? _businessImageUrl;
  File? _selectedBusinessImage;
  Country? _businessPhoneCountry;
  String? _businessPhoneCountryCode;
  
  List<PlacePrediction> _addressPredictions = [];
  bool _isLoadingAddress = false;
  Timer? _addressDebounce;
  
  int _carouselPage = 0;

  String _encodeEmailForDocId(String email) {
    final bytes = utf8.encode(email);
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  String _decodeEmailFromDocId(String encodedEmail) {
    try {
      final padded = encodedEmail + '=' * (4 - encodedEmail.length % 4);
      final bytes = base64Url.decode(padded);
      return utf8.decode(bytes);
    } catch (e) {
      return encodedEmail;
    }
  }

  @override
  void initState() {
    super.initState();
    _businessPhoneCountry = Country(name: 'China', code: 'CN', dialCode: '+86');
    _businessPhoneCountryCode = '+86';
    _updateStatusBarForCarousel(0);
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
      
      if ((_isEmailAuth && _email != null && _email!.isNotEmpty) ||
          (!_isEmailAuth && _fullPhoneNumber != null && _fullPhoneNumber!.isNotEmpty)) {
        
        if (!_isEmailAuth && _fullPhoneNumber != null) {
          await _sendVerificationCode();
        } else if (_isEmailAuth && _email != null) {
          await _sendEmailVerificationCode();
        } else {
          setState(() {
            _currentStep = 2;
          });
        }
      } else {
        AppToast.show(
          context,
          message: AppLocalizations.of(context)!.requiredField ?? 'Please fill all fields',
          backgroundColor: Theme.of(context).colorScheme.error,
        );
      }
    }
  }


  Future<void> _sendVerificationCode() async {
    if (_fullPhoneNumber == null || _fullPhoneNumber!.isEmpty) {
      if (mounted) {
        AppToast.show(
          context,
          message: AppLocalizations.of(context)!.pleaseEnterValidPhone,
          backgroundColor: Theme.of(context).colorScheme.error,
        );
      }
      return;
    }
    
    if (!mounted) return;
    
    setState(() {
      _isEmailAuth = false;
    });
    
    String phoneNumber = _fullPhoneNumber!;
    if (!phoneNumber.startsWith('+')) {
      phoneNumber = '+$phoneNumber';
    }
    
    print('📱 Sending verification code to: $phoneNumber');
    print('   - isEmailAuth: $_isEmailAuth (should be false)');
    print('   - fullPhoneNumber: $_fullPhoneNumber');
    
    setState(() {
      _isSendingCode = true;
    });

    try {
      final sent = await AuthService.sendOtp(phoneNumber);
      if (!sent) {
        throw Exception('Failed to send OTP');
      }

      if (mounted) {
        setState(() {
          _isEmailAuth = false;
          _verificationId = null;
          _isSendingCode = false;
          _currentStep = 2;
        });

        AppToast.show(
          context,
          message: AppLocalizations.of(context)!.verificationCodeSentToPhone,
          backgroundColor: Colors.green,
        );
      }
    } catch (e, stackTrace) {
      print('Exception sending verification code: $e');
      print('Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          _isSendingCode = false;
        });
        AppToast.show(
          context,
          message: AppLocalizations.of(context)!.unexpectedError,
          backgroundColor: Theme.of(context).colorScheme.error,
        );
      }
    }
  }

  Future<void> _sendEmailVerificationCode() async {
    if (_email == null || _email!.isEmpty) return;

    setState(() {
      _isSendingCode = true;
    });

    try {
      final sent = await AuthService.sendEmailCode(_email!);
      if (!sent) throw Exception('Failed to send email code');

      if (mounted) {
        setState(() {
          _isSendingCode = false;
          _currentStep = 2;
        });
        AppToast.show(
          context,
          message: AppLocalizations.of(context)!.verificationCodeSentToEmail,
          backgroundColor: Colors.green,
        );
      }
    } catch (e) {
      print('Error sending email verification code: $e');
      if (mounted) {
        setState(() {
          _isSendingCode = false;
        });
        AppToast.show(
          context,
          message: AppLocalizations.of(context)!.unexpectedError,
          backgroundColor: Theme.of(context).colorScheme.error,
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
      if (_email != null && _email!.isNotEmpty) {
        print('📧 Resending email verification code to: $_email');
        await _sendEmailVerificationCode();
      } else {
        if (mounted) {
          AppToast.show(
            context,
            message: AppLocalizations.of(context)!.unexpectedError,
            backgroundColor: Theme.of(context).colorScheme.error,
          );
        }
      }
    } else {
    if (_fullPhoneNumber != null && _fullPhoneNumber!.isNotEmpty) {
        print('📱 Resending verification code to: $_fullPhoneNumber');
      await _sendVerificationCode();
    } else {
      if (mounted) {
        AppToast.show(
          context,
          message: AppLocalizations.of(context)!.phoneNumberMissing,
          backgroundColor: Theme.of(context).colorScheme.error,
        );
        }
      }
    }
  }

  Future<void> _handleStep3Complete() async {
    setState(() {
      _hasAttemptedSubmit = true;
    });
    
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    
    final passwordError = passwordValidator(context)(password);
    if (passwordError != null) {
      AppToast.show(
        context,
        message: passwordError,
        backgroundColor: Theme.of(context).colorScheme.error,
      );
      return;
    }
    
    if (password != confirmPassword) {
      AppToast.show(
        context,
        message: AppLocalizations.of(context)!.passwordsDoNotMatch,
        backgroundColor: Theme.of(context).colorScheme.error,
      );
      return;
    }
    
    if (!_agreeToTerms) {
      AppToast.show(
        context,
        message: AppLocalizations.of(context)!.agreeToTermsError,
        backgroundColor: Theme.of(context).colorScheme.error,
      );
      return;
    }

    AccountTypeManager.setAccountType(_accountType);
    
    if (_accountType == 'business') {
      setState(() {
        _currentStep = 4;
        _hasAttemptedSubmit = false;
      });
      return;
    }
    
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

    try {
      final firstName = _name?.split(' ').first ?? _name ?? '';
      
      if (firstName.isEmpty) {
        AppToast.show(
          context,
          message: AppLocalizations.of(context)!.requiredField ?? 'First name is required',
          backgroundColor: Theme.of(context).colorScheme.error,
        );
        return;
      }

      final additionalData = <String, dynamic>{
        'accountType': _accountType,
        'email': _email,
        'phone': _phone,
        'countryCode': _countryCode,
        'fullPhoneNumber': _fullPhoneNumber,
        'isEmailAuth': _isEmailAuth,
      };

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const AppLoadingOverlay(),
        );
      }

      if (_isEmailAuth && _email != null && _email!.isNotEmpty) {
        final lastName = _name?.split(' ').skip(1).join(' ') ?? '';
        
        final registered = await AuthService.registerWithEmail(
          email: _email!,
          password: password,
          firstName: firstName,
          lastName: lastName.isNotEmpty ? lastName : null,
          phone: _phone,
        );
        if (!registered) throw Exception('registration_failed');
      } else if (!_isEmailAuth && _fullPhoneNumber != null) {
        final loggedIn = await AuthService.isLoggedIn();
        if (!loggedIn) {
          throw Exception('Phone authentication user not found. Please verify your phone number again.');
        }
      } else {
        throw Exception('No valid authentication method');
      }

      if (_accountType == 'business') {
        if (mounted) {
          Navigator.of(context).pop();
        }
        setState(() {
          _currentStep = 4;
        });
        return;
      }

      await UserService.saveUserData(
        firstName: firstName,
        language: language,
        additionalData: additionalData,
      );

      if (mounted) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          entryPointScreenRoute,
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        AppToast.show(
          context,
          message: AppLocalizations.of(context)!.failedToSaveUserData,
          backgroundColor: Theme.of(context).colorScheme.error,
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
        AppToast.show(
          context,
          message: AppLocalizations.of(context)!.failedToPickImage,
          backgroundColor: Theme.of(context).colorScheme.error,
        );
      }
    }
  }

  Future<void> _pickBusinessImageFromFiles() async {
    try {
      if (mounted) {
        AppToast.show(
          context,
          message: 'Please use your device file manager to select a JPG or PNG file',
          backgroundColor: Theme.of(context).colorScheme.error,
        );
      }
    } catch (e) {
      if (mounted) {
        AppToast.show(
          context,
          message: AppLocalizations.of(context)!.failedToPickImage,
          backgroundColor: Theme.of(context).colorScheme.error,
        );
      }
    }
  }

  void _showCategoryPicker() {
    showAppBottomSheet(
      context,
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
                  return AppListTile(
                    title: Text(category.title),
                    onTap: () {
                      setState(() {
                        _businessCategory = category.title;
                      });
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: defaultPadding),
          ],
        ),
      ),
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

    final details = await GooglePlacesService.getPlaceDetails(prediction.placeId);
    if (details != null && mounted) {
      setState(() {
        _businessAddressController.text = details.formattedAddress;
      });
    }
  }

  Future<void> _showImageSourceDialog() async {
    showAppBottomSheet(
      context,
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
            AppListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              subtitle: const Text('Select a photo from your gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickBusinessImage(ImageSource.gallery);
              },
            ),
            AppListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a Picture'),
              subtitle: const Text('Capture a new photo with camera'),
              onTap: () {
                Navigator.pop(context);
                _pickBusinessImage(ImageSource.camera);
              },
            ),
            AppListTile(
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
  }

  Future<void> _handleStep4Complete() async {
    final l10n = AppLocalizations.of(context);
    if (_businessCategory == null || _businessCategory!.isEmpty) {
      AppToast.show(
        context,
        message: l10n?.pleaseSelectCategory ?? 'Please select a category',
        backgroundColor: Theme.of(context).colorScheme.error,
      );
      return;
    }

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AppLoadingOverlay(),
      );
    }

    try {
      String? uploadedImageUrl = _businessImageUrl;
      if (_selectedBusinessImage != null) {
        try {
          uploadedImageUrl = await ImageUploadService.uploadProfileImage(_selectedBusinessImage!);
        } catch (e) {
          if (mounted) {
            Navigator.of(context).pop();
            AppToast.show(
              context,
              message: '${l10n?.failedToPickImage ?? "Failed to upload image"}: $e',
              backgroundColor: Theme.of(context).colorScheme.error,
            );
          }
          return;
        }
      }

      final firstName = _name?.split(' ').first ?? _name ?? '';
      final lastName = _name?.split(' ').skip(1).join(' ') ?? '';

      final response = await AuthApiService.registerBusiness(
        email: _email ?? '',
        firstName: firstName,
        lastName: lastName.isNotEmpty ? lastName : null,
        phone: _phone,
        businessName: firstName,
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

      if (mounted) {
        Navigator.of(context).pop();
      }

      if (response['success'] == true) {
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            entryPointScreenRoute,
            (route) => false,
          );
        }
      } else {
        if (mounted) {
          AppToast.show(
            context,
            message: response['error'] ?? (l10n?.failedToSaveUserData ?? 'Failed to register business'),
            backgroundColor: Theme.of(context).colorScheme.error,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        AppToast.show(
          context,
          message: '${l10n.errorOccurred}: $e',
          backgroundColor: Theme.of(context).colorScheme.error,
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

  void _updateStatusBarForCarousel(int pageIndex) {
    final isDarkImage = pageIndex <= 2;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDarkImage ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDarkImage ? Brightness.dark : Brightness.light,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    
    final isDarkImage = _carouselPage <= 2;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDarkImage ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDarkImage ? Brightness.dark : Brightness.light,
      ),
      child: AppScaffold(
        body: Column(
          children: [
            SizedBox(
              height: screenHeight * 0.25,
              child: AuthImageCarousel(
                height: 0.25,
                onPageChanged: (pageIndex) {
                  setState(() {
                    _carouselPage = pageIndex;
                  });
                  _updateStatusBarForCarousel(pageIndex);
                },
              ),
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
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _accountType = 'individual';
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: defaultPadding * 0.5,
                              vertical: defaultPadding * 0.5,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: _accountType == 'individual'
                                    ? blackColor
                                    : blackColor20,
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(defaultBorderRadious * 1.5),
                              color: _accountType == 'individual'
                                  ? blackColor
                                  : Colors.transparent,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.person_outline,
                                  color: _accountType == 'individual'
                                      ? Colors.white
                                      : blackColor60,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                              Text(
                                  l10n?.individual ?? "Individual",
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: 14,
                                    fontWeight: _accountType == 'individual'
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: _accountType == 'individual'
                                        ? Colors.white
                                        : blackColor80,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: defaultPadding),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _accountType = 'business';
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: defaultPadding * 0.5,
                              vertical: defaultPadding * 0.5,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: _accountType == 'business'
                                    ? blackColor
                                    : blackColor20,
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(defaultBorderRadious * 1.5),
                              color: _accountType == 'business'
                                  ? blackColor
                                  : Colors.transparent,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.business_outlined,
                                  color: _accountType == 'business'
                                      ? Colors.white
                                      : blackColor60,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                              Text(
                                  l10n?.business ?? "Business",
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: 14,
                                    fontWeight: _accountType == 'business'
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: _accountType == 'business'
                                        ? Colors.white
                                        : blackColor80,
                                  ),
                                ),
                              ],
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
                                  child: ShadcnPrimaryButton(
                                    color: blackColor,
                                    onPressed: _isSendingCode ? null : _handleStep1Next,
                                    loading: _isSendingCode,
                                    child: Text(l10n?.next ?? "Next"),
                                  ),
                                ),
                              ],

                              // Step 2: Verification
                              if (_currentStep == 2) ...[
                                Row(
                                  children: [
                                    AppIconButton(
                                      onPressed: () {
                                        setState(() {
                                          _currentStep = 1;
                                        });
                                      },
                                      icon: const Icon(Icons.arrow_back),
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
                                    AppIconButton(
                                      onPressed: () {
                                        setState(() {
                                          _currentStep = 2;
                                        });
                                      },
                                      icon: const Icon(Icons.arrow_back),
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
                                AppTextFormField(
                                  controller: _passwordController,
                                  validator: passwordValidator(context),
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.next,
                                  onChanged: (value) {
                                    setState(() {
                                      _passwordsMatch = value.isNotEmpty 
                                          && _confirmPasswordController.text.isNotEmpty
                                          && value == _confirmPasswordController.text;
                                    });
                                  },
                                  hintText: l10n?.password ?? 'Password',
                                  prefixIcon: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                                    child: HugeIcon(
                                      icon: HugeIcons.strokeRoundedLock,
                                      size: 20,
                                      color: blackColor60,
                                    ),
                                  ),
                                  suffixIcon: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                      child: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 18,
                                        color: blackColor60,
                                      ),
                                    ),
                                  ),
                                ),
                                if (l10n?.passwordHelperText != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4, left: 2),
                                    child: Text(
                                      l10n!.passwordHelperText,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: defaultPadding),
                                AppTextFormField(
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
                                    setState(() {
                                      _confirmPasswordHasText = value.isNotEmpty;
                                      _passwordsMatch = value.isNotEmpty 
                                          && _passwordController.text.isNotEmpty
                                          && value == _passwordController.text;
                                    });
                                  },
                                  hintText: l10n?.confirmPasswordHint ?? 'Confirm password',
                                  prefixIcon: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                                    child: HugeIcon(
                                      icon: HugeIcons.strokeRoundedLock,
                                      size: 20,
                                      color: blackColor60,
                                    ),
                                  ),
                                  suffixIcon: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (_confirmPasswordHasText)
                                        Padding(
                                          padding: const EdgeInsets.only(left: 8),
                                          child: Icon(
                                            _passwordsMatch 
                                                ? Icons.check_circle_outline
                                                : Icons.error_outline,
                                            size: 20,
                                            color: _passwordsMatch 
                                                ? Colors.green 
                                                : Theme.of(context).colorScheme.error,
                                          ),
                                        ),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _obscureConfirmPassword = !_obscureConfirmPassword;
                                          });
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                          child: Icon(
                                            _obscureConfirmPassword
                                                ? Icons.visibility_outlined
                                                : Icons.visibility_off_outlined,
                                            size: 18,
                                            color: blackColor60,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_confirmPasswordHasText)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4, left: 2),
                                    child: Text(
                                      _passwordsMatch 
                                          ? (l10n?.passwordsMatch ?? 'Passwords match') 
                                          : (l10n?.passwordsDoNotMatch ?? 'Passwords do not match'),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: _passwordsMatch 
                                            ? Colors.green 
                                            : Theme.of(context).colorScheme.error,
                                      ),
                                    ),
                                  ),
                  const SizedBox(height: defaultPadding),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppCheckbox(
                        onChanged: (value) {
                          setState(() {
                            _agreeToTerms = value;
                          });
                        },
                        value: _agreeToTerms,
                        activeColor: primaryColor,
                        borderColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text.rich(
                            TextSpan(
                              text: "${l10n?.agreeWith} ",
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                              ),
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
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                  ),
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
                                  child: ShadcnPrimaryButton(
                                    color: blackColor,
                                    onPressed: _handleStep3Complete,
                                    child: Text(l10n?.continueButton ?? "Continue"),
                                  ),
                                ),
                              ],

                              // Step 4: Business Details
                              if (_currentStep == 4) ...[
                                Row(
                                  children: [
                                    AppIconButton(
                                      onPressed: () {
                                        setState(() {
                                          _currentStep = 3;
                                        });
                                      },
                                      icon: const Icon(Icons.arrow_back),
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
                                        Text(
                                          'Category *',
                                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                        const SizedBox(height: defaultPadding / 2),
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
                                        AppTextFormField(
                                          controller: _businessDescriptionController,
                                          maxLines: 4,
                                          hintText: l10n?.describeBusinessHint ?? 'Describe your business',
                                        ),
                                        const SizedBox(height: defaultPadding),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            AppTextFormField(
                                              controller: _businessAddressController,
                                              onChanged: _onAddressChanged,
                                              hintText: l10n?.enterAddressHint ?? 'Enter business address',
                                              prefixIcon: Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                                                child: Icon(
                                                  Icons.location_on_outlined,
                                                  size: 20,
                                                  color: blackColor60,
                                                ),
                                              ),
                                              suffixIcon: _isLoadingAddress
                                                  ? const Padding(
                                                      padding: EdgeInsets.all(12.0),
                                                      child: AppSpinner(size: 5),
                                                    )
                                                  : Padding(
                                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                                      child: Icon(
                                                        Icons.search_outlined,
                                                        size: 18,
                                                        color: blackColor60,
                                                      ),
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
                                                    return AppListTile(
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
                                        AppTextFormField(
                                          controller: _businessWebsiteController,
                                          keyboardType: TextInputType.url,
                                          hintText: 'https://example.com',
                                          prefixIcon: Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                                            child: HugeIcon(
                                              icon: HugeIcons.strokeRoundedGlobe,
                                              size: 20,
                                              color: blackColor60,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: defaultPadding),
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
                                          child: ShadcnPrimaryButton(
                                            color: blackColor,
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
                      AppTextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, logInScreenRoute);
                        },
                                      child: Text(
                                        l10n?.login ?? "Log in",
                                        style: const TextStyle(
                                          color: blackColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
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
        ),
      );
  }
}
