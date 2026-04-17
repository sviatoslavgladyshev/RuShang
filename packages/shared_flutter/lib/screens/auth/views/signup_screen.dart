import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shop/app/product_context.dart';
import 'package:shop/components/app_toast.dart';
import 'package:shop/components/custom_country_picker.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/category_model.dart';
import 'package:shop/route/route_constants.dart';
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
  bool _isSigningIn = false;
  bool _isCreatingEmailAccount = false;
  bool _isSubmittingBusiness = false;
  bool _isBlockingScreen = false;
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
  String? _businessFormError;
  String? _businessNameError;
  String? _businessCategoryError;
  String? _businessPhoneError;
  String? _businessWebsiteError;
  List<PlacePrediction> _addressPredictions = [];
  bool _isLoadingAddress = false;
  Timer? _addressDebounce;
  int _carouselPage = 0;

  @override
  void initState() {
    super.initState();
    _isBlockingScreen = ProductContext.isBusinessApp;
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
      setState(() => _isBlockingScreen = false);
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
      setState(() => _isBlockingScreen = false);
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
      setState(() {
        _currentStep = 2;
        _isBlockingScreen = false;
      });
      return;
    }

    if (mounted) {
      setState(() => _isBlockingScreen = false);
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
    _businessCategory ??= (profile['businessCategory'] as String?)?.trim();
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

  void _clearBusinessErrors({
    bool clearFormError = true,
    bool clearName = false,
    bool clearCategory = false,
    bool clearPhone = false,
    bool clearWebsite = false,
  }) {
    setState(() {
      if (clearFormError) _businessFormError = null;
      if (clearName) _businessNameError = null;
      if (clearCategory) _businessCategoryError = null;
      if (clearPhone) _businessPhoneError = null;
      if (clearWebsite) _businessWebsiteError = null;
    });
  }

  String _friendlyBusinessSubmissionError(
    String? rawMessage,
    AppLocalizations? l10n,
  ) {
    final fallback = l10n?.failedToSaveUserData ??
        'We could not finish setting up your business right now. Please try again.';

    if (rawMessage == null || rawMessage.trim().isEmpty) {
      return fallback;
    }

    final normalized = rawMessage.toLowerCase();
    if (normalized.contains('already') && normalized.contains('email')) {
      return 'This email is already in use. Try signing in instead.';
    }
    if (normalized.contains('network') ||
        normalized.contains('timeout') ||
        normalized.contains('socket')) {
      return 'Your connection looks unstable. Please check your internet and try again.';
    }
    if (normalized.contains('permission') ||
        normalized.contains('unauthorized') ||
        normalized.contains('forbidden')) {
      return 'We could not verify this request. Please sign in again and try once more.';
    }
    if (normalized.contains('invalid phone')) {
      return 'Please check the phone number and try again.';
    }
    if (normalized.contains('invalid website') ||
        normalized.contains('invalid url')) {
      return 'Please enter a valid website link.';
    }

    return fallback;
  }

  String _friendlyAuthErrorMessage(Object error) {
    final raw = AuthService.describeAuthError(error).toLowerCase();

    if (raw.contains('email-already-in-use')) {
      return 'This email is already registered. Try logging in instead.';
    }
    if (raw.contains('invalid-email')) {
      return 'Please enter a valid email address.';
    }
    if (raw.contains('weak-password')) {
      return 'Use a stronger password with at least 6 characters.';
    }
    if (raw.contains('network') || raw.contains('timeout')) {
      return 'Your connection looks unstable. Please try again.';
    }

    return 'We could not create your account right now. Please try again.';
  }

  bool _validateBusinessForm(AppLocalizations? l10n) {
    String? nameError;
    String? categoryError;
    String? phoneError;
    String? websiteError;

    if (_businessNameController.text.trim().isEmpty) {
      nameError =
          l10n?.pleaseEnterBusinessNameSignup ?? 'Please enter your business name.';
    }

    if (_businessCategory == null || _businessCategory!.trim().isEmpty) {
      categoryError =
          l10n?.pleaseSelectCategory ?? 'Please choose a category.';
    }

    final phoneDigits =
        PhoneFormatter.unformatPhoneNumber(_businessPhoneController.text.trim());
    if (_businessPhoneController.text.trim().isNotEmpty &&
        phoneDigits.length < 6) {
      phoneError = 'Please enter a valid phone number.';
    }

    final website = _businessWebsiteController.text.trim();
    final parsedWebsite = website.isEmpty ? null : Uri.tryParse(website);
    final hasValidWebsite = parsedWebsite != null &&
        parsedWebsite.hasScheme &&
        (parsedWebsite.host.isNotEmpty || parsedWebsite.path.contains('.'));
    if (website.isNotEmpty && !hasValidWebsite) {
      websiteError = 'Please enter a valid website link.';
    }

    setState(() {
      _businessFormError = null;
      _businessNameError = nameError;
      _businessCategoryError = categoryError;
      _businessPhoneError = phoneError;
      _businessWebsiteError = websiteError;
    });

    return [
      nameError,
      categoryError,
      phoneError,
      websiteError,
    ].every((error) => error == null);
  }

  IconData _categoryIcon(String category, AppLocalizations? l10n) {
    if (category == l10n?.entertainment) {
      return Icons.local_activity_outlined;
    }
    if (category == l10n?.restaurants) {
      return Icons.restaurant_outlined;
    }
    if (category == l10n?.services) {
      return Icons.handyman_outlined;
    }
    if (category == l10n?.shops) {
      return Icons.storefront_outlined;
    }
    if (category == l10n?.businesses) {
      return Icons.business_center_outlined;
    }
    if (category == l10n?.education) {
      return Icons.school_outlined;
    }
    if (category == l10n?.health) {
      return Icons.local_hospital_outlined;
    }
    if (category == l10n?.sports) {
      return Icons.sports_basketball_outlined;
    }
    if (category == l10n?.beauty) {
      return Icons.spa_outlined;
    }
    return Icons.category_outlined;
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
    if (ProductContext.isBusinessApp) {
      setState(() => _isBlockingScreen = true);
    }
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
        setState(() {
          _currentStep = 2;
          _isBlockingScreen = false;
        });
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
      if (ProductContext.isBusinessApp) {
        setState(() => _isBlockingScreen = false);
      }
      AppToast.show(
        context,
        message: _friendlyAuthErrorMessage(error),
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
    if (ProductContext.isBusinessApp) {
      setState(() => _isBlockingScreen = true);
    }

    try {
      final user = await AuthService.signInWithGoogle();
      if (!mounted || user == null) return;

      final session = await AuthService.resolveSession(
        expectedAccountType: ProductContext.expectedAccountType,
      );
      if (!mounted) return;

      if (session.state == AuthResolutionState.ready) {
        if (ProductContext.isBusinessApp) {
          setState(() => _isBlockingScreen = false);
        }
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
        if (ProductContext.isBusinessApp) {
          setState(() => _isBlockingScreen = false);
        }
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
        setState(() {
          _currentStep = 2;
          _isBlockingScreen = false;
        });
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
        if (ProductContext.isBusinessApp) {
          setState(() => _isBlockingScreen = false);
        }
      AppToast.show(
        context,
        message: 'We could not create your account right now. Please try again.',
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
      if (ProductContext.isBusinessApp) {
        setState(() => _isBlockingScreen = false);
      }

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
      if (ProductContext.isBusinessApp) {
        setState(() => _isBlockingScreen = false);
      }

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
      setState(() {
        _currentStep = 1;
        _businessFormError = 'Please sign in again before finishing business setup.';
      });
      return;
    }

    if (!_validateBusinessForm(l10n)) {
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
        message: 'We could not complete registration just yet.',
        backgroundColor: Theme.of(context).colorScheme.error,
      );
      setState(() {
        _businessFormError = _friendlyBusinessSubmissionError(
          response['error'] as String?,
          l10n,
        );
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _businessFormError = _friendlyBusinessSubmissionError(
          error.toString(),
          l10n,
        );
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmittingBusiness = false);
      }
    }
  }

  List<String> _businessCategories() {
    final seen = <String>{};
    final ordered = <String>[];

    for (final category in getDemoCategoriesWithImage(context)) {
      final title = category.title.trim();
      if (title.isEmpty || !seen.add(title)) {
        continue;
      }
      ordered.add(title);
    }

    return ordered;
  }

  Widget _buildBusinessInfoStep(AppLocalizations? l10n) {
    final categories = _businessCategories();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n?.businessInformation ?? 'Business Information',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
                color: blackColor,
              ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n?.businessSetupDescription ??
              'Complete your business profile with a clean, polished presence customers can trust immediately.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: blackColor60,
                height: 1.55,
              ),
        ),
        if (_businessFormError != null) ...[
          const SizedBox(height: defaultPadding),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(defaultPadding),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8ED),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF2D8A7)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.info_outline,
                    size: 18,
                    color: Color(0xFF9A6700),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _businessFormError!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF7C5A14),
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: defaultPadding * 1.5),
        _BusinessInfoSection(
          eyebrow: 'Identity',
          title: 'Make the first impression feel premium.',
          description:
              'Keep the essentials crisp: name, category, and a short description that explains what you do.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BusinessAppleField(
                controller: _businessNameController,
                label: l10n?.businessNameLabel ?? 'Business name',
                hintText: l10n?.enterBusinessNameHintSignup ??
                    'Enter your business name',
                icon: HugeIcons.strokeRoundedBriefcase01,
                errorText: _businessNameError,
                onChanged: (_) => _clearBusinessErrors(
                  clearName: true,
                  clearFormError: true,
                ),
              ),
              const SizedBox(height: defaultPadding),
              Text(
                'Category',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: blackColor80,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.1,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final category in categories)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _businessCategory = category;
                          _businessCategoryError = null;
                          _businessFormError = null;
                        });
                      },
                      child: _BusinessCategoryChip(
                        label: category,
                        icon: _categoryIcon(category, l10n),
                        isSelected: _businessCategory == category,
                      ),
                    ),
                ],
              ),
              if (_businessCategoryError != null) ...[
                const SizedBox(height: 10),
                Text(
                  _businessCategoryError!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: errorColor,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
              const SizedBox(height: defaultPadding),
              _BusinessAppleField(
                controller: _businessDescriptionController,
                label: l10n?.description ?? 'Description',
                hintText: l10n?.describeBusinessHint ??
                    'Describe your business or services',
                icon: HugeIcons.strokeRoundedNotebook,
                maxLines: 4,
              ),
            ],
          ),
        ),
        const SizedBox(height: defaultPadding),
        _BusinessInfoSection(
          eyebrow: 'Presence',
          title: 'Share where people can find you.',
          description:
              'A precise address, reliable phone number, and simple website make the profile feel intentional.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BusinessAppleField(
                controller: _businessAddressController,
                label: 'Address',
                hintText:
                    l10n?.enterAddressHint ?? 'Enter your business address',
                icon: HugeIcons.strokeRoundedLocation01,
                onChanged: _onAddressChanged,
                trailing: _isLoadingAddress
                    ? const Padding(
                        padding: EdgeInsets.only(left: 12),
                        child: AppSpinner(size: 5),
                      )
                    : null,
              ),
              if (_addressPredictions.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: whiteColor,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: blackColor10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      for (var index = 0;
                          index < _addressPredictions.length;
                          index++) ...[
                        GestureDetector(
                          onTap: () => _selectAddress(_addressPredictions[index]),
                          child: _BusinessSuggestionTile(
                            title: _addressPredictions[index].mainText,
                            subtitle: _addressPredictions[index].secondaryText,
                          ),
                        ),
                        if (index != _addressPredictions.length - 1)
                          const Divider(height: 1, color: blackColor10),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: defaultPadding),
              Text(
                l10n?.phoneNumber ?? 'Phone number',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: blackColor80,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.1,
                    ),
              ),
              const SizedBox(height: 12),
              _BusinessPhoneField(
                controller: _businessPhoneController,
                initialCountryCode: 'CN',
                hintText:
                    l10n?.enterPhoneNumber ?? 'Enter phone number',
                errorText: _businessPhoneError,
                onChanged: (_) => _clearBusinessErrors(
                  clearPhone: true,
                  clearFormError: true,
                ),
                onCountryChanged: (country) {
                  setState(() {
                    _businessPhoneCountryCode = country.dialCode;
                    _businessPhoneError = null;
                    _businessFormError = null;
                  });
                },
              ),
              const SizedBox(height: defaultPadding),
              _BusinessAppleField(
                controller: _businessWebsiteController,
                label: l10n?.websiteLabel ?? 'Website',
                hintText: 'https://example.com',
                keyboardType: TextInputType.url,
                icon: HugeIcons.strokeRoundedGlobe,
                errorText: _businessWebsiteError,
                onChanged: (_) => _clearBusinessErrors(
                  clearWebsite: true,
                  clearFormError: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: defaultPadding),
        _BusinessInfoSection(
          eyebrow: 'Brand',
          title: 'Add a logo that feels sharp and familiar.',
          description:
              'A clean mark helps the profile look finished even before you add more content later.',
          child: GestureDetector(
            onTap: _showImageSourceDialog,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(defaultPadding),
              decoration: BoxDecoration(
                color: whiteColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: blackColor10),
              ),
              child: Row(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: whiteColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: blackColor10),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _selectedBusinessImage != null
                        ? Image.file(
                            _selectedBusinessImage!,
                            fit: BoxFit.cover,
                          )
                        : _buildImagePlaceholder(context),
                  ),
                  const SizedBox(width: defaultPadding),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n?.businessLogo ?? 'Business Logo',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: blackColor,
                                  ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _selectedBusinessImage == null
                              ? 'Upload a square logo or wordmark.'
                              : 'Tap to replace the current logo.',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: blackColor60,
                                    height: 1.45,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: blackColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      _selectedBusinessImage == null ? 'Upload' : 'Change',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: whiteColor,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: defaultPadding * 1.75),
        SizedBox(
          width: double.infinity,
          child: ShadcnPrimaryButton(
            color: blackColor,
            onPressed:
                _isSubmittingBusiness ? null : _handleBusinessRegistration,
            loading: _isSubmittingBusiness,
            child: Text(
              l10n?.completeRegistration ?? 'Complete Registration',
            ),
          ),
        ),
      ],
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
          const HugeIcon(
            icon: HugeIcons.strokeRoundedImageAdd01,
            size: 28,
            color: blackColor40,
          ),
          const SizedBox(height: 6),
          Text(
            'Add logo',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: blackColor60,
                  fontWeight: FontWeight.w600,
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
      child: _isBlockingScreen
          ? const AppScaffold(
              body: ColoredBox(
                color: whiteColor,
                child: SafeArea(
                  child: Center(
                    child: AppLoadingOverlay(),
                  ),
                ),
              ),
            )
          : AppScaffold(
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
                            width: double.infinity,
                            padding: const EdgeInsets.all(defaultPadding),
                            decoration: BoxDecoration(
                              color: whiteColor,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: blackColor10),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const GoogleMark(),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Google',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              color: blackColor,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        l10n?.googleAuthDescription ??
                                            'Use your Google account to continue into Boostly.',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: blackColor60,
                                              height: 1.45,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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
                        if (_currentStep == 2) _buildBusinessInfoStep(l10n),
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

class _BusinessInfoSection extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String description;
  final Widget child;

  const _BusinessInfoSection({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(defaultPadding * 1.15),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: blackColor10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: blackColor40,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: blackColor,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: blackColor60,
                  height: 1.5,
                ),
          ),
          const SizedBox(height: defaultPadding),
          child,
        ],
      ),
    );
  }
}

class _BusinessCategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;

  const _BusinessCategoryChip({
    required this.label,
    required this.icon,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 180),
      scale: isSelected ? 1.03 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: whiteColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? blackColor : blackColor10,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isSelected ? 0.1 : 0.03),
              blurRadius: isSelected ? 22 : 10,
              offset: Offset(0, isSelected ? 10 : 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? blackColor : blackColor60,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isSelected ? blackColor : blackColor80,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 10),
              Container(
                width: 18,
                height: 18,
                decoration: const BoxDecoration(
                  color: blackColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 12,
                  color: whiteColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BusinessSuggestionTile extends StatelessWidget {
  final String title;
  final String subtitle;

  const _BusinessSuggestionTile({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: defaultPadding,
        vertical: 14,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: Color(0xFFF4F4F5),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedLocation01,
                size: 18,
                color: blackColor60,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: blackColor,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                if (subtitle.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: blackColor60,
                          height: 1.35,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BusinessAppleField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hintText;
  final List<List<dynamic>> icon;
  final String? errorText;
  final int maxLines;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final Widget? trailing;

  const _BusinessAppleField({
    required this.controller,
    required this.label,
    required this.hintText,
    required this.icon,
    this.errorText,
    this.maxLines = 1,
    this.keyboardType,
    this.onChanged,
    this.trailing,
  });

  @override
  State<_BusinessAppleField> createState() => _BusinessAppleFieldState();
}

class _BusinessAppleFieldState extends State<_BusinessAppleField> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFocused = _focusNode.hasFocus;
    final hasError =
        widget.errorText != null && widget.errorText!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: hasError ? errorColor : blackColor80,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
              ),
        ),
        const SizedBox(height: 10),
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.fromLTRB(
            16,
            widget.maxLines > 1 ? 16 : 12,
            16,
            widget.maxLines > 1 ? 16 : 12,
          ),
          decoration: BoxDecoration(
            color: whiteColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: hasError
                  ? errorColor.withValues(alpha: 0.6)
                  : (isFocused ? blackColor40 : blackColor10),
              width: isFocused ? 1.4 : 1,
            ),
            boxShadow: isFocused
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : null,
          ),
          child: Row(
            crossAxisAlignment: widget.maxLines > 1
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(top: widget.maxLines > 1 ? 2 : 0),
                child: HugeIcon(
                  icon: widget.icon,
                  size: 20,
                  color: isFocused ? blackColor : blackColor40,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ColoredBox(
                  color: whiteColor,
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      inputDecorationTheme: const InputDecorationTheme(
                        filled: false,
                        fillColor: Colors.transparent,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        isCollapsed: true,
                      ),
                    ),
                    child: TextField(
                      focusNode: _focusNode,
                      controller: widget.controller,
                      keyboardType: widget.keyboardType,
                      maxLines: widget.maxLines,
                      cursorColor: blackColor,
                      onChanged: widget.onChanged,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: blackColor,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          ),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        filled: false,
                        fillColor: Colors.transparent,
                        contentPadding: EdgeInsets.zero,
                        hintText: widget.hintText,
                        hintStyle:
                            Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: blackColor40,
                                  height: 1.4,
                                ),
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.trailing != null) ...[
                const SizedBox(width: 12),
                widget.trailing!,
              ],
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 8),
          Text(
            widget.errorText!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: errorColor,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                ),
          ),
        ],
      ],
    );
  }
}

class _BusinessPhoneField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final String initialCountryCode;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<Country>? onCountryChanged;

  const _BusinessPhoneField({
    required this.controller,
    required this.hintText,
    required this.initialCountryCode,
    this.errorText,
    this.onChanged,
    this.onCountryChanged,
  });

  @override
  State<_BusinessPhoneField> createState() => _BusinessPhoneFieldState();
}

class _BusinessPhoneFieldState extends State<_BusinessPhoneField> {
  late final FocusNode _focusNode;
  late String _selectedCountryCode;

  List<TextInputFormatter> get _inputFormatters => [
        FilteringTextInputFormatter.digitsOnly,
        PhoneInputFormatter(countryCode: _selectedCountryCode),
      ];

  @override
  void initState() {
    super.initState();
    _selectedCountryCode = widget.initialCountryCode;
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleCountryChanged(Country country) {
    setState(() {
      _selectedCountryCode = country.code;
    });

    if (widget.controller.text.isNotEmpty) {
      final unformatted = PhoneFormatter.unformatPhoneNumber(
        widget.controller.text,
      );
      final formatted = PhoneFormatter.formatPhoneNumber(unformatted, country);
      widget.controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }

    widget.onCountryChanged?.call(country);
  }

  @override
  Widget build(BuildContext context) {
    final isFocused = _focusNode.hasFocus;
    final hasError =
        widget.errorText != null && widget.errorText!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: whiteColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: hasError
                  ? errorColor.withValues(alpha: 0.6)
                  : (isFocused ? blackColor40 : blackColor10),
              width: isFocused ? 1.4 : 1,
            ),
            boxShadow: isFocused
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              HugeIcon(
                icon: HugeIcons.strokeRoundedCall02,
                size: 20,
                color: isFocused ? blackColor : blackColor40,
              ),
              const SizedBox(width: 12),
              CustomCountryPicker(
                initialCountryCode: widget.initialCountryCode,
                onCountrySelected: _handleCountryChanged,
                backgroundColor: Colors.transparent,
                borderColor: Colors.transparent,
                borderWidth: 0,
                borderRadius: 0,
                padding: EdgeInsets.zero,
              ),
              const SizedBox(width: 12),
              Container(
                width: 1,
                height: 22,
                color: blackColor10,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ColoredBox(
                  color: whiteColor,
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      inputDecorationTheme: const InputDecorationTheme(
                        filled: false,
                        fillColor: Colors.transparent,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        isCollapsed: true,
                      ),
                    ),
                    child: TextField(
                      focusNode: _focusNode,
                      controller: widget.controller,
                      keyboardType: TextInputType.phone,
                      inputFormatters: _inputFormatters,
                      cursorColor: blackColor,
                      onChanged: widget.onChanged,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: blackColor,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          ),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        filled: false,
                        fillColor: Colors.transparent,
                        contentPadding: EdgeInsets.zero,
                        hintText: widget.hintText,
                        hintStyle:
                            Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: blackColor40,
                                  height: 1.4,
                                ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 8),
          Text(
            widget.errorText!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: errorColor,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                ),
          ),
        ],
      ],
    );
  }
}
