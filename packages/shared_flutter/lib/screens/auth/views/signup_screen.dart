import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shop/app/product_context.dart';
import 'package:shop/components/app_toast.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/category_model.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/screens/auth/views/components/custom_phone_input.dart';
import 'package:shop/services/auth_api_service.dart';
import 'package:shop/services/auth_service.dart';
import 'package:shop/services/google_places_service.dart';
import 'package:shop/services/image_upload_service.dart';
import 'package:shop/services/user_service.dart';
import 'package:shop/utils/phone_formatter.dart';

import 'components/auth_image_carousel.dart';
import 'components/google_mark.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  int _currentStep = 1;
  String _accountType = 'individual';
  bool _isSigningIn = false;
  bool _isCreatingEmailAccount = false;
  bool _isSubmittingBusiness = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _businessDescriptionController =
      TextEditingController();
  final TextEditingController _businessAddressController =
      TextEditingController();
  final TextEditingController _businessPhoneController =
      TextEditingController();
  final TextEditingController _businessWebsiteController =
      TextEditingController();

  String? _businessCategory;
  File? _selectedBusinessImage;
  String? _businessPhoneCountryCode;
  List<PlacePrediction> _addressPredictions = [];
  bool _isLoadingAddress = false;
  Timer? _addressDebounce;
  int _carouselPage = 0;

  @override
  void initState() {
    super.initState();
    _accountType = ProductContext.defaultAccountType;
    _businessPhoneCountryCode = '+86';
    _updateStatusBarForCarousel(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bootstrapExistingSession();
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _businessNameController.dispose();
    _businessDescriptionController.dispose();
    _businessAddressController.dispose();
    _businessPhoneController.dispose();
    _businessWebsiteController.dispose();
    _addressDebounce?.cancel();
    super.dispose();
  }

  Future<void> _bootstrapExistingSession() async {
    final authProfile = UserService.getCurrentAuthUserProfile();
    if (authProfile != null) {
      _prefillFromAuthProfile(authProfile);
    }

    final session = await AuthService.resolveSession(
      expectedAccountType: ProductContext.expectedAccountType,
    );
    if (!mounted) return;

    if (session.state == AuthResolutionState.ready) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        authCheckScreenRoute,
        (route) => false,
      );
      return;
    }

    if (session.state == AuthResolutionState.wrongProductAccountType) {
      await AuthService.signOut();
      if (!mounted) return;
      AppToast.show(
        context,
        message: ProductContext.isBusinessApp
            ? 'This account belongs in the client app.'
            : 'This account belongs in the business app.',
        backgroundColor: Theme.of(context).colorScheme.error,
      );
      return;
    }

    if (ProductContext.isBusinessApp && session.isAuthenticated) {
      final profile =
          session.profile ?? authProfile ?? const <String, dynamic>{};
      _prefillFromProfile(profile);
      setState(() => _currentStep = 2);
    }
  }

  void _prefillFromAuthProfile(Map<String, dynamic> profile) {
    final firstName = (profile['firstName'] as String? ?? '').trim();
    final lastName = (profile['lastName'] as String? ?? '').trim();
    final fullName =
        [firstName, lastName].where((part) => part.isNotEmpty).join(' ').trim();
    if (fullName.isNotEmpty && _fullNameController.text.trim().isEmpty) {
      _fullNameController.text = fullName;
    }
    final email = (profile['email'] as String? ?? '').trim();
    if (email.isNotEmpty && _emailController.text.trim().isEmpty) {
      _emailController.text = email;
    }
    final businessName = (profile['businessName'] as String? ?? '').trim();
    if (businessName.isNotEmpty &&
        _businessNameController.text.trim().isEmpty) {
      _businessNameController.text = businessName;
    }
  }

  void _prefillFromProfile(Map<String, dynamic> profile) {
    _prefillFromAuthProfile(profile);
    if (_businessCategory == null) {
      _businessCategory = (profile['businessCategory'] as String?)?.trim();
    }
    if (_businessDescriptionController.text.trim().isEmpty) {
      _businessDescriptionController.text =
          (profile['businessDescription'] as String? ?? '').trim();
    }
    if (_businessAddressController.text.trim().isEmpty) {
      _businessAddressController.text =
          (profile['businessAddress'] as String? ?? '').trim();
    }
    if (_businessPhoneController.text.trim().isEmpty) {
      _businessPhoneController.text =
          (profile['businessPhone'] as String? ?? '').trim();
    }
    if (_businessWebsiteController.text.trim().isEmpty) {
      _businessWebsiteController.text =
          (profile['businessWebsite'] as String? ?? '').trim();
    }
  }

  ({String firstName, String? lastName}) _splitFullName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return (firstName: 'User', lastName: null);
    }
    final parts = trimmed.split(RegExp(r'\s+'));
    return (
      firstName: parts.first,
      lastName: parts.length > 1 ? parts.skip(1).join(' ') : null,
    );
  }

  Future<void> _prepareBusinessBootstrap({
    required String firstName,
    String? lastName,
    String? email,
  }) async {
    await UserService.saveUserData(
      firstName: firstName,
      language: await UserService.getCurrentLanguage(),
      additionalData: {
        'email': email,
        'lastName': lastName,
        'accountType': 'business',
      },
    );
  }

  Future<void> _handleEmailContinue() async {
    if (_isCreatingEmailAccount) return;

    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (fullName.isEmpty) {
      AppToast.show(
        context,
        message: 'Please enter your full name.',
        backgroundColor: Theme.of(context).colorScheme.error,
      );
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      AppToast.show(
        context,
        message: 'Please enter a valid email address.',
        backgroundColor: Theme.of(context).colorScheme.error,
      );
      return;
    }

    final authProfile = UserService.getCurrentAuthUserProfile();
    final hasExistingAuthSession = authProfile != null;
    if (!hasExistingAuthSession) {
      if (password.length < 6) {
        AppToast.show(
          context,
          message: 'Use a password with at least 6 characters.',
          backgroundColor: Theme.of(context).colorScheme.error,
        );
        return;
      }
      if (password != confirmPassword) {
        AppToast.show(
          context,
          message: 'Passwords do not match.',
          backgroundColor: Theme.of(context).colorScheme.error,
        );
        return;
      }
    }

    setState(() => _isCreatingEmailAccount = true);
    final names = _splitFullName(fullName);

    try {
      if (!hasExistingAuthSession) {
        await AuthService.registerWithEmail(
          email: email,
          password: password,
          firstName: names.firstName,
          lastName: names.lastName,
        );
      }

      final activeProfile = UserService.getCurrentAuthUserProfile();
      final resolvedEmail = (activeProfile?['email'] as String?) ?? email;
      await AuthService.sendEmailVerificationIfNeeded();

      if (ProductContext.isBusinessApp) {
        await _prepareBusinessBootstrap(
          firstName: names.firstName,
          lastName: names.lastName,
          email: resolvedEmail,
        );
        if (!mounted) return;
        setState(() => _currentStep = 2);
        return;
      }

      final response = await AuthApiService.registerIndividual(
        email: resolvedEmail,
        firstName: names.firstName,
        lastName: names.lastName,
        phone: activeProfile?['phone'] as String?,
        profileImageUrl: activeProfile?['profileImageUrl'] as String?,
      );
      if (!mounted) return;

      if (response['success'] == true) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          authCheckScreenRoute,
          (route) => false,
        );
        return;
      }

      AppToast.show(
        context,
        message: response['error'] as String? ?? 'Failed to create account.',
        backgroundColor: Theme.of(context).colorScheme.error,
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
        setState(() => _isCreatingEmailAccount = false);
      }
    }
  }

  Future<void> _handleGoogleContinue() async {
    if (_isSigningIn) return;

    setState(() => _isSigningIn = true);

    try {
      final user = await AuthService.signInWithGoogle();
      if (!mounted || user == null) return;

      final session = await AuthService.resolveSession(
        expectedAccountType: ProductContext.expectedAccountType,
      );
      if (!mounted) return;

      if (session.state == AuthResolutionState.ready) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          authCheckScreenRoute,
          (route) => false,
        );
        return;
      }

      if (session.state == AuthResolutionState.wrongProductAccountType) {
        await AuthService.signOut();
        if (!mounted) return;
        AppToast.show(
          context,
          message: ProductContext.isBusinessApp
              ? 'This account belongs in the client app.'
              : 'This account belongs in the business app.',
          backgroundColor: Theme.of(context).colorScheme.error,
        );
        return;
      }

      if (ProductContext.isBusinessApp) {
        final profile = UserService.getCurrentAuthUserProfile();
        if (profile != null) {
          final names = _splitFullName(
            [
              profile['firstName'] as String? ?? '',
              profile['lastName'] as String? ?? '',
            ].where((part) => part.trim().isNotEmpty).join(' '),
          );
          await _prepareBusinessBootstrap(
            firstName: names.firstName,
            lastName: names.lastName,
            email: profile['email'] as String?,
          );
          _prefillFromAuthProfile(profile);
        }
        if (!mounted) return;
        setState(() => _currentStep = 2);
        return;
      }

      final profile = UserService.getCurrentAuthUserProfile();
      final names = _splitFullName(
        [
          profile?['firstName'] as String? ?? '',
          profile?['lastName'] as String? ?? '',
        ].where((part) => part.trim().isNotEmpty).join(' '),
      );
      final response = await AuthApiService.registerIndividual(
        email: profile?['email'] as String? ?? '',
        firstName: names.firstName,
        lastName: names.lastName,
        phone: profile?['phone'] as String?,
        profileImageUrl: profile?['profileImageUrl'] as String?,
      );
      if (!mounted) return;

      if (response['success'] != true) {
        AppToast.show(
          context,
          message: response['error'] as String? ?? 'Failed to create account.',
          backgroundColor: Theme.of(context).colorScheme.error,
        );
        return;
      }

      Navigator.pushNamedAndRemoveUntil(
        context,
        authCheckScreenRoute,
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

  Future<void> _handleBusinessRegistration() async {
    final l10n = AppLocalizations.of(context);
    final authProfile = UserService.getCurrentAuthUserProfile();

    if (authProfile == null) {
      AppToast.show(
        context,
        message: l10n?.googleSignInFailed ??
            'Google sign-in failed. Please try again.',
        backgroundColor: Theme.of(context).colorScheme.error,
      );
      setState(() => _currentStep = 1);
      return;
    }

    if (_businessNameController.text.trim().isEmpty) {
      AppToast.show(
        context,
        message:
            l10n?.pleaseEnterBusinessNameSignup ?? 'Please enter business name',
        backgroundColor: Theme.of(context).colorScheme.error,
      );
      return;
    }

    if (_businessCategory == null || _businessCategory!.isEmpty) {
      AppToast.show(
        context,
        message: l10n?.pleaseSelectCategory ?? 'Please select a category',
        backgroundColor: Theme.of(context).colorScheme.error,
      );
      return;
    }

    setState(() => _isSubmittingBusiness = true);

    try {
      final names = _splitFullName(_fullNameController.text);
      String? uploadedImageUrl = authProfile['profileImageUrl'] as String?;
      if (_selectedBusinessImage != null) {
        uploadedImageUrl = await ImageUploadService.uploadProfileImage(
            _selectedBusinessImage!);
      }

      final response = await AuthApiService.registerBusiness(
        email: authProfile['email'] as String? ?? '',
        firstName: (authProfile['firstName'] as String?) ?? names.firstName,
        lastName: (authProfile['lastName'] as String?) ?? names.lastName,
        phone: authProfile['phone'] as String?,
        businessName: _businessNameController.text.trim(),
        businessCategory: _businessCategory!,
        businessDescription: _businessDescriptionController.text.trim().isEmpty
            ? null
            : _businessDescriptionController.text.trim(),
        businessAddress: _businessAddressController.text.trim().isEmpty
            ? null
            : _businessAddressController.text.trim(),
        businessPhone: _businessPhoneController.text.trim().isEmpty
            ? null
            : (_businessPhoneCountryCode != null
                ? '$_businessPhoneCountryCode${PhoneFormatter.unformatPhoneNumber(_businessPhoneController.text)}'
                : _businessPhoneController.text.trim()),
        businessWebsite: _businessWebsiteController.text.trim().isEmpty
            ? null
            : _businessWebsiteController.text.trim(),
        businessImage: uploadedImageUrl,
      );

      if (!mounted) return;

      if (response['success'] == true) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          authCheckScreenRoute,
          (route) => false,
        );
        return;
      }

      AppToast.show(
        context,
        message: response['error'] as String? ??
            l10n?.failedToSaveUserData ??
            'Failed to register business',
        backgroundColor: Theme.of(context).colorScheme.error,
      );
    } catch (error) {
      if (!mounted) return;

      AppToast.show(
        context,
        message: '${l10n?.errorOccurred ?? 'An error occurred'}: $error',
        backgroundColor: Theme.of(context).colorScheme.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmittingBusiness = false);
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
                color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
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
                      setState(() => _businessCategory = category.title);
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

  Future<void> _pickBusinessImage(ImageSource source) async {
    try {
      final image = await ImageUploadService.pickImage(source: source);
      if (image != null && mounted) {
        setState(() => _selectedBusinessImage = image);
      }
    } catch (_) {
      if (!mounted) return;

      AppToast.show(
        context,
        message: AppLocalizations.of(context)?.failedToPickImage ??
            'Failed to pick image',
        backgroundColor: Theme.of(context).colorScheme.error,
      );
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
                color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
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

    setState(() => _isLoadingAddress = true);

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

    final details =
        await GooglePlacesService.getPlaceDetails(prediction.placeId);
    if (details != null && mounted) {
      setState(
          () => _businessAddressController.text = details.formattedAddress);
    }
  }

  void _updateStatusBarForCarousel(int pageIndex) {
    final isDarkImage = pageIndex <= 2;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDarkImage ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDarkImage ? Brightness.dark : Brightness.light,
    ));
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
    final isDarkImage = _carouselPage <= 2;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            isDarkImage ? Brightness.light : Brightness.dark,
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
                  setState(() => _carouselPage = pageIndex);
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
                      children: [
                        if (_currentStep == 1) ...[
                          Text(
                            l10n?.letsGetStarted ?? "Let's get started!",
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: defaultPadding),
                          Text(
                            ProductContext.isBusinessApp
                                ? 'Create your business account, then finish your business profile so customers can discover and book with you.'
                                : 'Create your account to discover businesses, book tables, and save your favorites.',
                          ),
                          const SizedBox(height: defaultPadding),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: defaultPadding,
                              vertical: defaultPadding * 0.75,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: blackColor20),
                              borderRadius: BorderRadius.circular(
                                defaultBorderRadious * 1.5,
                              ),
                              color: Colors.transparent,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  ProductContext.isBusinessApp
                                      ? Icons.business_outlined
                                      : Icons.person_outline,
                                  color: blackColor80,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  ProductContext.isBusinessApp
                                      ? (l10n?.business ?? 'Business')
                                      : (l10n?.individual ?? 'Individual'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: blackColor80,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: defaultPadding * 1.5),
                          AppTextFormField(
                            controller: _fullNameController,
                            hintText: 'Full name',
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: defaultPadding),
                          AppTextFormField(
                            controller: _emailController,
                            hintText: l10n?.emailAddress ?? 'Email address',
                            keyboardType: TextInputType.emailAddress,
                            enabled:
                                UserService.getCurrentAuthUserProfile() == null,
                          ),
                          const SizedBox(height: defaultPadding),
                          AppTextFormField(
                            controller: _passwordController,
                            hintText: l10n?.password ?? 'Password',
                            obscureText: _obscurePassword,
                            enabled:
                                UserService.getCurrentAuthUserProfile() == null,
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                            ),
                          ),
                          const SizedBox(height: defaultPadding),
                          AppTextFormField(
                            controller: _confirmPasswordController,
                            hintText: 'Confirm password',
                            obscureText: _obscureConfirmPassword,
                            enabled:
                                UserService.getCurrentAuthUserProfile() == null,
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                            ),
                          ),
                          if (UserService.getCurrentAuthUserProfile() != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                  top: defaultPadding / 2),
                              child: Text(
                                'You are already signed in. Finish setting up this account below.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: blackColor60),
                              ),
                            ),
                          const SizedBox(height: defaultPadding * 1.5),
                          SizedBox(
                            width: double.infinity,
                            child: ShadcnPrimaryButton(
                              color: blackColor,
                              onPressed: _isCreatingEmailAccount
                                  ? null
                                  : _handleEmailContinue,
                              loading: _isCreatingEmailAccount,
                              child: Text(
                                ProductContext.isBusinessApp
                                    ? 'Continue to business setup'
                                    : 'Create account',
                              ),
                            ),
                          ),
                          const SizedBox(height: defaultPadding * 1.5),
                          Row(
                            children: [
                              const Expanded(child: Divider()),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: defaultPadding,
                                ),
                                child: Text(
                                  'or',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                              const Expanded(child: Divider()),
                            ],
                          ),
                          const SizedBox(height: defaultPadding * 1.5),
                          SizedBox(
                            width: double.infinity,
                            child: ShadcnPrimaryButton(
                              color: blackColor,
                              onPressed:
                                  _isSigningIn ? null : _handleGoogleContinue,
                              loading: _isSigningIn,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const GoogleMark(onDark: true),
                                  const SizedBox(width: 12),
                                  Text(
                                    ProductContext.isBusinessApp
                                        ? 'Continue with Google'
                                        : 'Sign up with Google',
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: defaultPadding),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                l10n?.haveAccount ?? 'Do you have an account?',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              AppTextButton(
                                onPressed: () {
                                  Navigator.pushNamed(
                                      context, logInScreenRoute);
                                },
                                child: Text(
                                  l10n?.login ?? 'Log in',
                                  style: const TextStyle(
                                    color: blackColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (_currentStep == 2) ...[
                          Row(
                            children: [
                              AppIconButton(
                                onPressed: () {
                                  setState(() => _currentStep = 1);
                                },
                                icon: const Icon(Icons.arrow_back),
                              ),
                              Expanded(
                                child: Text(
                                  l10n?.businessInformation ??
                                      'Business Information',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: defaultPadding),
                          Text(
                            l10n?.businessSetupDescription ??
                                'Complete your business profile to start connecting with customers and growing your business.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: defaultPadding),
                          AppTextFormField(
                            controller: _businessNameController,
                            hintText: l10n?.enterBusinessNameHintSignup ??
                                'Enter your business name',
                            prefixIcon: const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 10,
                              ),
                              child: HugeIcon(
                                icon: HugeIcons.strokeRoundedBriefcase01,
                                size: 20,
                                color: blackColor60,
                              ),
                            ),
                          ),
                          const SizedBox(height: defaultPadding),
                          Text(
                            'Category *',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: defaultPadding / 2),
                          SizedBox(
                            width: 220,
                            child: GestureDetector(
                              onTap: _showCategoryPicker,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: defaultPadding,
                                  vertical: defaultPadding * 0.75,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Theme.of(context)
                                        .dividerColor
                                        .withValues(alpha: 0.3),
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    defaultBorderRadious,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _businessCategory ?? 'Select category',
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_drop_down,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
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
                            hintText: l10n?.describeBusinessHint ??
                                'Describe your business or services',
                          ),
                          const SizedBox(height: defaultPadding),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppTextFormField(
                                controller: _businessAddressController,
                                onChanged: _onAddressChanged,
                                hintText: l10n?.enterAddressHint ??
                                    'Enter your business address',
                                prefixIcon: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 10,
                                  ),
                                  child: Icon(
                                    Icons.location_on_outlined,
                                    size: 20,
                                    color: blackColor60,
                                  ),
                                ),
                                suffixIcon: _isLoadingAddress
                                    ? const Padding(
                                        padding: EdgeInsets.all(12),
                                        child: AppSpinner(size: 5),
                                      )
                                    : const Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 12,
                                        ),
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
                                    color: Theme.of(context)
                                        .scaffoldBackgroundColor,
                                    border: Border.all(
                                      color: Theme.of(context).dividerColor,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      defaultBorderRadious,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.1,
                                        ),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  constraints:
                                      const BoxConstraints(maxHeight: 200),
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: _addressPredictions.length,
                                    itemBuilder: (context, index) {
                                      final prediction =
                                          _addressPredictions[index];
                                      return AppListTile(
                                        leading: const Icon(
                                          Icons.location_on,
                                          size: 20,
                                        ),
                                        title: Text(
                                          prediction.mainText,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium,
                                        ),
                                        subtitle: Text(
                                          prediction.secondaryText,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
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
                            hintText:
                                l10n?.enterPhoneNumber ?? 'Enter phone number',
                            onCountryChanged: (country) {
                              setState(() {
                                _businessPhoneCountryCode = country.dialCode;
                              });

                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (!mounted ||
                                    _businessPhoneController.text.isEmpty) {
                                  return;
                                }

                                final unformatted =
                                    PhoneFormatter.unformatPhoneNumber(
                                  _businessPhoneController.text,
                                );
                                final formatted =
                                    PhoneFormatter.formatPhoneNumber(
                                  unformatted,
                                  country,
                                );
                                if (_businessPhoneController.text !=
                                    formatted) {
                                  _businessPhoneController.value =
                                      TextEditingValue(
                                    text: formatted,
                                    selection: TextSelection.collapsed(
                                      offset: formatted.length,
                                    ),
                                  );
                                }
                              });
                            },
                          ),
                          const SizedBox(height: defaultPadding),
                          AppTextFormField(
                            controller: _businessWebsiteController,
                            keyboardType: TextInputType.url,
                            hintText: 'https://example.com',
                            prefixIcon: const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 10,
                              ),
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
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w500),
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
                                ),
                                borderRadius: BorderRadius.circular(
                                  defaultBorderRadious,
                                ),
                              ),
                              child: _selectedBusinessImage != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        defaultBorderRadious,
                                      ),
                                      child: Image.file(
                                        _selectedBusinessImage!,
                                        fit: BoxFit.cover,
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
                              onPressed: _isSubmittingBusiness
                                  ? null
                                  : _handleBusinessRegistration,
                              loading: _isSubmittingBusiness,
                              child: Text(
                                l10n?.completeRegistration ??
                                    'Complete Registration',
                              ),
                            ),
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
