import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/user_service.dart';
import 'package:shop/services/auth_api_service.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/services/google_places_service.dart';
import 'package:shop/screens/auth/views/components/custom_phone_input.dart';
import 'package:shop/components/custom_country_picker.dart';
import 'package:shop/utils/phone_formatter.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/models/category_model.dart';
import 'package:shop/entry_point.dart';
import 'package:shop/components/custom_text_field.dart';
import 'package:shop/components/custom_address_field.dart';
import 'package:shop/components/custom_select_field.dart';
import 'package:shop/components/shadcn_dropdown_field.dart';
import 'package:shop/components/image_uploader_field.dart';
import 'package:shop/components/text_styles.dart';
import 'package:shop/components/shadcn_separator.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:shop/components/shadcn_popover.dart';
import 'package:shop/components/complete_button.dart';

class BusinessSetupTutorialScreen extends StatefulWidget {
  const BusinessSetupTutorialScreen({super.key});

  @override
  State<BusinessSetupTutorialScreen> createState() => _BusinessSetupTutorialScreenState();
}

class _BusinessSetupTutorialScreenState extends State<BusinessSetupTutorialScreen> {
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _businessDescriptionController = TextEditingController();
  final TextEditingController _businessAddressController = TextEditingController();
  final TextEditingController _businessPhoneController = TextEditingController();
  final TextEditingController _businessWebsiteController = TextEditingController();
  final TextEditingController _telegramController = TextEditingController();
  final TextEditingController _wechatController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();
  final TextEditingController _instagramController = TextEditingController();
  final TextEditingController _availabilityController = TextEditingController();
  
  String? _businessCategory;
  String? _businessImageUrl;
  String? _targetAudience; // 'b2c', 'b2b', 'both'
  List<String> _companyPhotos = []; // List of photo URLs
  Country? _businessPhoneCountry;
  String? _businessPhoneCountryCode;
  bool _isLoading = false;
  int _currentStep = 0; // 0: Category, 1: Details, 2: Logo, 3: Audience, 4: Contact (then Availability)
  bool _isMovingForward = true; // Track animation direction
  // Number of steps in the tutorial (0..4 => 5 steps). Availability is the last step.
  final int _totalSteps = 5;
  final ShadPopoverController _audiencePopoverControllerStep2 = ShadPopoverController();
  final ShadPopoverController _audiencePopoverControllerStep4 = ShadPopoverController();
  
  // Availability state
  Map<String, bool> _selectedDays = {
    'monday': false,
    'tuesday': false,
    'wednesday': false,
    'thursday': false,
    'friday': false,
    'saturday': false,
    'sunday': false,
  };
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 18, minute: 0);
  
  static const double _appBarButtonHeight = 36;
  static const TextStyle _appBarButtonTextStyle = TextStyle(
    fontSize: 14,
    height: 1.0,
   );

  @override
  void initState() {
    super.initState();
    // Do not load saved tutorial data here to ensure a fresh, empty tutorial
    // experience for users visiting the tutorial screen.
    // Precache tutorial images after first frame to avoid first-step image load delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _precacheTutorialImages();
    });
  }

  @override
  void dispose() {
    _audiencePopoverControllerStep2.dispose();
    _audiencePopoverControllerStep4.dispose();
    _businessNameController.dispose();
    _businessDescriptionController.dispose();
    _businessAddressController.dispose();
    _businessPhoneController.dispose();
    _businessWebsiteController.dispose();
    _telegramController.dispose();
    _wechatController.dispose();
    _whatsappController.dispose();
    _instagramController.dispose();
    _availabilityController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedData() async {
    // Intentionally do not load saved tutorial fields from SharedPreferences.
    // The tutorial should always start with empty fields for a first-time
    // (and repeatable) experience.
    return;
  }

  // Tutorial category images to precache for instant display on step 1
  final List<String> _tutorialCategoryImages = [
    "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400&q=80",
    "https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=400&q=80",
    "https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400&q=80",
    "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=400&q=80",
    "https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=400&q=80",
  ];

  void _precacheTutorialImages() {
    try {
      for (final url in _tutorialCategoryImages) {
        if (url.isEmpty) continue;
        precacheImage(NetworkImage(url), context);
      }
    } catch (e) {
      // Ignore precache errors; do not block the UI
      debugPrint('Error precaching tutorial images: $e');
    }
  }

  

  void _onAddressChanged(String query) {
    // Address input changed - CustomAddressField handles autocomplete internally
  }

  void _selectAddress(PlacePrediction prediction) {
    // Address selected from autocomplete - CustomAddressField handles the UI updates
    // Any additional business logic can go here if needed
  }




  Future<void> _handleComplete() async {
    if (_isLoading) return;

    final l10n = AppLocalizations.of(context);

    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final userData = await UserService.getUserData();
        final businessName = userData?['businessName'] as String? ?? '';
        final email = userData?['email'] as String? ?? user.email ?? '';
        final phone = userData?['phone'] as String?;
        final uploadedImageUrl = _businessImageUrl;
        final businessId = userData?['businessId'] as String?;

        Map<String, dynamic> response;

        if (businessId != null && businessId.isNotEmpty) {
          response = await BusinessService.updateBusiness(
            businessId: businessId,
            category: _businessCategory ?? '',
            description: null,
            address: _businessAddressController.text.isNotEmpty ? _businessAddressController.text : null,
            phone: _businessPhoneController.text.isNotEmpty
                ? (_businessPhoneCountryCode != null ? '$_businessPhoneCountryCode${PhoneFormatter.unformatPhoneNumber(_businessPhoneController.text)}' : _businessPhoneController.text)
                : null,
            website: _businessWebsiteController.text.isNotEmpty ? _businessWebsiteController.text : null,
            image: uploadedImageUrl,
            targetAudience: _targetAudience,
            telegram: _telegramController.text.isNotEmpty ? _telegramController.text : null,
            wechat: _wechatController.text.isNotEmpty ? _wechatController.text : null,
            whatsapp: _whatsappController.text.isNotEmpty ? _whatsappController.text : null,
            instagram: _instagramController.text.isNotEmpty ? _instagramController.text : null,
            companyPhotos: _companyPhotos.isNotEmpty ? _companyPhotos : null,
            availability: _availabilityController.text.isNotEmpty ? _availabilityController.text : null,
          );
        } else if (businessName.isNotEmpty) {
          response = await AuthApiService.registerBusiness(
            email: email,
            firstName: businessName,
            lastName: null,
            phone: phone,
            businessName: businessName,
            businessCategory: _businessCategory ?? '',
            businessDescription: null,
            businessAddress: _businessAddressController.text.isNotEmpty ? _businessAddressController.text : null,
            businessPhone: _businessPhoneController.text.isNotEmpty
                ? (_businessPhoneCountryCode != null ? '$_businessPhoneCountryCode${PhoneFormatter.unformatPhoneNumber(_businessPhoneController.text)}' : _businessPhoneController.text)
                : null,
            businessWebsite: _businessWebsiteController.text.isNotEmpty ? _businessWebsiteController.text : null,
            businessImage: uploadedImageUrl,
            targetAudience: _targetAudience,
            telegram: _telegramController.text.isNotEmpty ? _telegramController.text : null,
            wechat: _wechatController.text.isNotEmpty ? _wechatController.text : null,
            whatsapp: _whatsappController.text.isNotEmpty ? _whatsappController.text : null,
            instagram: _instagramController.text.isNotEmpty ? _instagramController.text : null,
            companyPhotos: _companyPhotos.isNotEmpty ? _companyPhotos : null,
            availability: _availabilityController.text.isNotEmpty ? _availabilityController.text : null,
          );
        }
      }

      // Always mark tutorial as completed locally before navigating away
      if (mounted) {
        try {
          final prefs = await SharedPreferences.getInstance();
          // Keep the completed flag but do NOT save personal/business fields.
          await prefs.setBool('tutorialCompleted', true);

          // Remove any previously stored tutorial data to avoid pre-filling
          // tutorial fields on subsequent visits.
          await prefs.remove('tutorial_businessName');
          await prefs.remove('tutorial_businessCategory');
          await prefs.remove('tutorial_businessDescription');
          await prefs.remove('tutorial_targetAudience');
          await prefs.remove('tutorial_businessWebsite');
          await prefs.remove('tutorial_businessPhone');
          await prefs.remove('tutorial_telegram');
          await prefs.remove('tutorial_wechat');
          await prefs.remove('tutorial_whatsapp');
          await prefs.remove('tutorial_instagram');
          await prefs.remove('tutorial_availability');
          await prefs.remove('tutorial_businessImageUrl');
        } catch (e) {
          print('Could not update tutorial completion flag: $e');
        }
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        // Go directly to app like skip does — use a pure fade transition.
        Navigator.of(context).pushAndRemoveUntil(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const EntryPoint(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              final curved = CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic);
              return FadeTransition(opacity: curved, child: child);
            },
            transitionDuration: const Duration(milliseconds: 450),
            reverseTransitionDuration: const Duration(milliseconds: 300),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        // Try to mark as completed locally, but proceed regardless
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('tutorialCompleted', true);
        } catch (saveError) {
          print('Could not save tutorialCompleted: $saveError');
        }
        
        // Still go to app even if there's an error — fade-only transition.
        Navigator.of(context).pushAndRemoveUntil(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const EntryPoint(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              final curved = CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic);
              return FadeTransition(opacity: curved, child: child);
            },
            transitionDuration: const Duration(milliseconds: 450),
            reverseTransitionDuration: const Duration(milliseconds: 300),
          ),
          (route) => false,
        );
      }
    }
  }

  Widget _buildStepIndicator(AppLocalizations l10n) {
    // Define icons for each step
    final stepIcons = [
      Icons.category,        // Step 0: Category
      Icons.info,            // Step 1: Business Info
      Icons.image,           // Step 2: Logo
      Icons.phone,           // Step 3: Contact
      Icons.calendar_today,  // Step 4: Availability
    ];

    // Use ShadProgress (shadcn-style) inside a constrained box as requested.
    final double progressValue = (_currentStep + 1) / _totalSteps;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.only(top: defaultPadding, left: defaultPadding, right: defaultPadding, bottom: 8),
          color: Colors.white,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.9,
              ),
              child: ShadProgress(value: progressValue),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: defaultPadding, right: defaultPadding),
          child: Divider(
            color: Theme.of(context).dividerColor.withOpacity(0.25),
            thickness: 1,
            height: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildStep1Content(AppLocalizations l10n) {
    // Define the specific categories requested
    final categories = [
      CategoryModel(title: l10n.restaurants, image: "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400&q=80"),
      CategoryModel(title: l10n.entertainment, image: "https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=400&q=80"),
      CategoryModel(title: l10n.food, image: "https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400&q=80"),
      CategoryModel(title: l10n.business, image: "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=400&q=80"),
      CategoryModel(title: l10n.beauty, image: "https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=400&q=80"),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Form Description
        Text(
          l10n.chooseCategoryDescription,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                height: 1.5,
              ),
        ),
        const SizedBox(height: defaultPadding),

        // Category Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: defaultPadding,
            mainAxisSpacing: defaultPadding,
            childAspectRatio: 1.25,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            final isSelected = _businessCategory == category.title;

            return _buildCategoryCard(category, isSelected);
          },
          ),
        ],
      );
  }

  Widget _buildStep2Content(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.stepBusinessDetailsDescription ?? 'Tell us about your business and who you serve',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            height: 1.5,
          ),
        ),
        const SizedBox(height: defaultPadding),
        CustomTextField(
          controller: _businessNameController,
          label: l10n.businessNameLabel ?? 'Business Name',
          hint: l10n.hintBusinessName ?? 'Enter your business name',
          icon: Icons.business,
        ),
        const SizedBox(height: defaultPadding * 1.25),
        CustomTextField(
          controller: _businessDescriptionController,
          label: l10n.descriptionLabel ?? 'Description',
          hint: l10n.hintBusinessDescription ?? 'Describe your business',
          icon: Icons.description,
          maxLines: 3,
        ),
        const SizedBox(height: defaultPadding * 1.25),
        
            // Target Audience (shadcn-style dropdown)
            ShadcnDropdownField(
              label: l10n.targetAudience ?? 'Target Audience',
              hint: l10n.hintTargetAudience ?? 'Select your target audience',
              value: _targetAudience,
              items: [
                DropdownMenuItem(value: 'b2c', child: Text(l10n.b2c ?? 'Business to Consumer (B2C)', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black))),
                DropdownMenuItem(value: 'b2b', child: Text(l10n.b2b ?? 'Business to Business (B2B)', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black))),
                DropdownMenuItem(value: 'both', child: Text(l10n.both ?? 'Both (B2C and B2B)', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black))),
              ],
              onChanged: (v) {
                setState(() {
                  _targetAudience = v;
                });
              },
            ),
      ],
    );
  }

  Widget _buildCurrentStepContent(AppLocalizations l10n) {
    switch (_currentStep) {
      case 0:
        return _buildStep1Content(l10n);
      case 1:
        return _buildStep2Content(l10n);
      case 2:
        return _buildStep3Content(l10n);
      case 3:
        return _buildStep4Content(l10n);
      case 4:
        // Immediately show availability after contact
        return _buildStep5Content(l10n);
      default:
        return _buildStep1Content(l10n);
    }
  }

  

  Widget _buildCategoryCard(CategoryModel category, bool isSelected) {
    // Adjust image corner radius to account for the card border width.
    // Subtract the full border stroke so the image corner aligns with the inner edge of the border.
    final double _borderWidth = isSelected ? 2.5 : 1.5;
    final double _imageCornerRadius = (defaultBorderRadious - _borderWidth).clamp(0.0, defaultBorderRadious).toDouble();
    return GestureDetector(
      onTap: () {
        setState(() {
          _businessCategory = category.title;
        });
      },
      child: AnimatedScale(
        scale: isSelected ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(defaultBorderRadious),
            border: isSelected
                ? Border.all(color: Theme.of(context).colorScheme.secondary, width: 2.5)
                : Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.14), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isSelected ? 0.14 : 0.08),
                blurRadius: isSelected ? 16 : 10,
                offset: Offset(0, isSelected ? 8 : 3),
              ),
            ],
            color: Theme.of(context).colorScheme.surface,
            image: (category.image != null && category.image!.isNotEmpty)
                ? DecorationImage(
                    image: NetworkImage(category.image!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image area is the container background; use an Expanded overlay for gradient
              Expanded(
                flex: 4,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(_imageCornerRadius),
                      topRight: Radius.circular(_imageCornerRadius),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Theme.of(context).colorScheme.onSurface.withOpacity(0.06),
                      ],
                    ),
                  ),
                ),
              ),

              // Title below the image as a visible card area with fixed height
                SizedBox(
                height: 24,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(_imageCornerRadius),
                      bottomRight: Radius.circular(_imageCornerRadius),
                    ),
                  ),
                  child: Text(
                    category.title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1.0,
                      color: isSelected
                          ? Theme.of(context).colorScheme.secondary
                          : Theme.of(context).colorScheme.onSurface.withOpacity(0.95),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPopoverOption(BuildContext ctx, String value, String label, {bool isLast = false}) {
    final selected = _targetAudience == value;
    final TextStyle optionStyle = Theme.of(ctx).textTheme.bodyMedium?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ) ?? const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black);

    return GestureDetector(
      onTap: () {
        setState(() => _targetAudience = value);
        // close both controllers in case one is open
        _audiencePopoverControllerStep2.close();
        _audiencePopoverControllerStep4.close();
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: optionStyle,
              ),
            ),
            if (selected)
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: Theme.of(ctx).colorScheme.secondary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '✓',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3Content(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.stepLogoDescription ?? 'Add visual identity with your logo and photos',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                height: 1.5,
              ),
        ),
        const SizedBox(height: defaultPadding),

        // Business Logo
        ImageUploaderField(
          label: l10n.businessLogo ?? 'Business Logo',
          value: _businessImageUrl,
          onChanged: (url) {
            setState(() {
              _businessImageUrl = url;
            });
          },
          storagePathPrefix: 'business_logos',
          icon: Icons.cloud_upload_outlined,
        ),
        const SizedBox(height: defaultPadding * 1.25),

        // Company Photos
        Text(
          l10n.companyPhotos,
          style: AppTextStyles.fieldLabel(context),
        ),
        const SizedBox(height: 4),
        ImageUploaderField(
          label: '',
          value: _companyPhotos.isNotEmpty ? _companyPhotos.first : null,
          onChanged: (url) {
            setState(() {
              if (url != null) {
                if (_companyPhotos.isEmpty) {
                  _companyPhotos.add(url);
                } else {
                  _companyPhotos[0] = url;
                }
              } else {
                if (_companyPhotos.isNotEmpty) {
                  _companyPhotos.removeAt(0);
                }
              }
            });
          },
          storagePathPrefix: 'company_photos',
          icon: Icons.cloud_upload_outlined,
        ),
      ],
    );
  }

  Widget _buildStep4Content(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.tellUsAboutCustomers,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                height: 1.5,
              ),
        ),
        const SizedBox(height: defaultPadding),

        // Contact: phone and social media
        CustomPhoneInput(
          controller: _businessPhoneController,
          hintText: l10n.phoneNumber,
          onCountryChanged: (country) {
            setState(() {
              _businessPhoneCountry = country;
              _businessPhoneCountryCode = country.dialCode;
            });
          },
        ),
        const SizedBox(height: defaultPadding * 1.25),

        CustomTextField(
          controller: _telegramController,
          label: l10n.telegram ?? 'Telegram',
          hint: l10n.hintTelegram ?? '@username or https://t.me/username',
          icon: Icons.telegram,
        ),
        const SizedBox(height: defaultPadding * 1.25),

        CustomTextField(
          controller: _wechatController,
          label: l10n.wechat ?? 'WeChat',
          hint: l10n.hintWeChat ?? 'WeChat ID or phone number',
          icon: Icons.chat_bubble_outline,
        ),
        const SizedBox(height: defaultPadding * 1.25),

        CustomTextField(
          controller: _whatsappController,
          label: 'WhatsApp',
          hint: l10n.hintWhatsApp ?? '+1234567890',
          icon: Icons.phone,
        ),
        const SizedBox(height: defaultPadding * 1.25),

        CustomTextField(
          controller: _instagramController,
          label: 'Instagram',
          hint: l10n.hintInstagram ?? '@username or profile URL',
          icon: Icons.camera_alt,
        ),
        const SizedBox(height: defaultPadding * 1.25),

        // Website moved into this contact step per user request
        CustomTextField(
          controller: _businessWebsiteController,
          label: l10n.websiteLabel ?? 'Website',
          hint: l10n.hintWebsite ?? 'https://example.com',
          icon: Icons.language,
        ),
      ],
    );
  }

  Widget _buildStep5Content(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.stepAvailabilityDescription ?? 'Set your business hours and availability',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                height: 1.5,
              ),
        ),
        const SizedBox(height: defaultPadding),

        // Availability Times
        _buildAvailabilityInput(l10n),
      ],
    );
  }

  Widget _buildStep6Content(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.stepAvailabilityDescription ?? 'Set your business hours and availability',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                height: 1.5,
              ),
        ),
        const SizedBox(height: defaultPadding),

        // Availability Times
        _buildAvailabilityInput(l10n),
      ],
    );
  }

  Widget _buildAvailabilityInput(AppLocalizations l10n) {
    final daysOfWeek = [
      {'key': 'monday', 'label': l10n.mondayShort},
      {'key': 'tuesday', 'label': l10n.tuesdayShort},
      {'key': 'wednesday', 'label': l10n.wednesdayShort},
      {'key': 'thursday', 'label': l10n.thursdayShort},
      {'key': 'friday', 'label': l10n.fridayShort},
      {'key': 'saturday', 'label': l10n.saturdayShort},
      {'key': 'sunday', 'label': l10n.sundayShort},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Days with time pickers
        ...daysOfWeek.map((day) {
            final dayKey = day['key'] as String;
            final isSelected = _selectedDays[dayKey] ?? false;
            
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  // Day selector (compact)
                  SizedBox(
                    width: 64,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedDays[dayKey] = !isSelected;
                          _updateAvailabilityString();
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context).colorScheme.secondary.withOpacity(0.08)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).colorScheme.secondary
                                : Theme.of(context).colorScheme.outline.withOpacity(0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          day['label'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isSelected
                              ? Theme.of(context).colorScheme.secondary
                              : Theme.of(context).colorScheme.onSurface,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Time range
                  Expanded(
                    flex: 3,
                    child: Opacity(
                      opacity: isSelected ? 1.0 : 0.4,
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildCompactTimePicker(
                              time: _startTime,
                              enabled: isSelected,
                              onTap: isSelected ? () => _showCustomTimePicker(true) : null,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(
                              Icons.arrow_forward,
                              size: 16,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                            ),
                          ),
                          Expanded(
                            child: _buildCompactTimePicker(
                              time: _endTime,
                              enabled: isSelected,
                              onTap: isSelected ? () => _showCustomTimePicker(false) : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
        }).toList(),
      ],
    );
  }

  Widget _buildCompactTimePicker({
    required TimeOfDay time,
    required bool enabled,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: enabled
                ? Theme.of(context).colorScheme.secondary.withOpacity(0.25)
                : Theme.of(context).colorScheme.outline.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.access_time,
              size: 14,
              color: enabled
                  ? Theme.of(context).colorScheme.secondary
                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                _formatTime24(time),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateAvailabilityString() {
    final selectedDaysList = _selectedDays.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();
    
    if (selectedDaysList.isEmpty) {
      _availabilityController.text = '';
      return;
    }
    
    final Map<String, String> shortMap = {
      'monday': AppLocalizations.of(context)!.mondayShort,
      'tuesday': AppLocalizations.of(context)!.tuesdayShort,
      'wednesday': AppLocalizations.of(context)!.wednesdayShort,
      'thursday': AppLocalizations.of(context)!.thursdayShort,
      'friday': AppLocalizations.of(context)!.fridayShort,
      'saturday': AppLocalizations.of(context)!.saturdayShort,
      'sunday': AppLocalizations.of(context)!.sundayShort,
    };

    final daysString = selectedDaysList.map((k) => shortMap[k] ?? k).join(', ');
    final startFormatted = _formatTime24(_startTime);
    final endFormatted = _formatTime24(_endTime);
    
    _availabilityController.text = '$daysString: $startFormatted - $endFormatted';
  }

  String _formatTime24(TimeOfDay t) {
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  void _showCustomTimePicker(bool isStartTime) {
    final l10n = AppLocalizations.of(context)!;
    final currentTime = isStartTime ? _startTime : _endTime;
    int selectedHour = currentTime.hour;
    int selectedMinute = currentTime.minute;

    bool applyToAll = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Handle bar
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      Text(
                        isStartTime ? (l10n.startTime ?? 'Start Time') : (l10n.endTime ?? 'End Time'),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 24),
                      
                      // (Time display removed — only carousels shown)
                      
                      // Hour and Minute selectors
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  l10n.hour ?? 'Hour',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                      ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 200,
                                  child: ListWheelScrollView.useDelegate(
                                    itemExtent: 50,
                                    diameterRatio: 1.5,
                                    physics: const FixedExtentScrollPhysics(),
                                    onSelectedItemChanged: (index) {
                                      setModalState(() {
                                        selectedHour = index;
                                      });
                                    },
                                    controller: FixedExtentScrollController(initialItem: selectedHour),
                                    childDelegate: ListWheelChildBuilderDelegate(
                                      builder: (context, index) {
                                        if (index < 0 || index > 23) return null;
                                        final isSelected = index == selectedHour;
                                        return Center(
                                          child: Text(
                                            index.toString().padLeft(2, '0'),
                                            style: TextStyle(
                                              fontSize: isSelected ? 28 : 20,
                                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                                color: isSelected
                                                  ? Theme.of(context).colorScheme.secondary
                                                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                                            ),
                                          ),
                                        );
                                      },
                                      childCount: 24,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            ':',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                                ),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  l10n.minute ?? 'Minute',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                      ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 200,
                                  child: ListWheelScrollView.useDelegate(
                                    itemExtent: 50,
                                    diameterRatio: 1.5,
                                    physics: const FixedExtentScrollPhysics(),
                                    onSelectedItemChanged: (index) {
                                      setModalState(() {
                                        selectedMinute = index * 5;
                                      });
                                    },
                                    controller: FixedExtentScrollController(initialItem: selectedMinute ~/ 5),
                                    childDelegate: ListWheelChildBuilderDelegate(
                                      builder: (context, index) {
                                        if (index < 0 || index > 11) return null;
                                        final minute = index * 5;
                                        final isSelected = minute == selectedMinute;
                                        return Center(
                                          child: Text(
                                            minute.toString().padLeft(2, '0'),
                                            style: TextStyle(
                                              fontSize: isSelected ? 28 : 20,
                                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                                color: isSelected
                                                  ? Theme.of(context).colorScheme.secondary
                                                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                                            ),
                                          ),
                                        );
                                      },
                                      childCount: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Apply to all selected days (checkbox)
                      ShadCheckbox(
                        value: applyToAll,
                        onChanged: (v) => setModalState(() => applyToAll = v ?? false),
                        label: Text(l10n.applyToAllSelectedDays ?? 'Apply to all selected days'),
                      ),

                      const SizedBox(height: 12),

                      // Confirm button
                      SizedBox(
                        width: double.infinity,
                        child: ShadcnPrimaryButton(
                          onPressed: () {
                            setState(() {
                              if (isStartTime) {
                                _startTime = TimeOfDay(hour: selectedHour, minute: selectedMinute);
                              } else {
                                _endTime = TimeOfDay(hour: selectedHour, minute: selectedMinute);
                              }

                              // If applyToAll is checked, keep behavior identical to previous 'apply' action
                              if (applyToAll) {
                                // _startTime/_endTime are global; this applies to all selected days
                              }

                              _updateAvailabilityString();
                            });
                            Navigator.pop(context);
                          },
                          child: Text(l10n.confirm ?? 'Confirm'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildNavigationButtons(AppLocalizations l10n) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: defaultPadding * 2, vertical: defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Left button: Skip (first step) or Back (other steps)
          Expanded(
            child: ShadcnGhostButton(
              onPressed: _isLoading
                  ? null
                  : () {
                      if (_currentStep == 0) {
                        Navigator.of(context).pushAndRemoveUntil(
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) => const EntryPoint(),
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              final curved = CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic);
                              return FadeTransition(opacity: curved, child: child);
                            },
                            transitionDuration: const Duration(milliseconds: 450),
                            reverseTransitionDuration: const Duration(milliseconds: 300),
                          ),
                          (route) => false,
                        );
                      } else {
                        _previousStep();
                      }
                    },
              child: Text(_currentStep == 0 ? (l10n.skip ?? 'Skip') : (l10n.prev ?? l10n.previous ?? 'Prev')),
            ),
          ),
          const SizedBox(width: 12),

          // Right button: Next or Complete
          Expanded(
            child: _currentStep == _totalSteps - 1
                ? Center(
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : CompleteButton(
                            onPressed: _isLoading ? null : _handleComplete,
                            size: 52.0,
                            semanticLabel: l10n.next ?? 'Complete',
                          ),
                  )
                : ShadcnPrimaryButton(
                    onPressed: _isLoading ? null : _nextStep,
                    loading: _isLoading,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.next ?? 'Next'),
                  ),
          ),
        ],
      ),
    );
  }

  String? _getTargetAudienceDisplayText(AppLocalizations l10n) {
    if (_targetAudience == null) return null;
    switch (_targetAudience) {
      case 'b2c':
        return l10n.b2c ?? 'Business to Consumer (B2C)';
      case 'b2b':
        return l10n.b2b ?? 'Business to Business (B2B)';
      case 'both':
        return l10n.both ?? 'Both (B2C and B2B)';
      default:
        return null;
    }
  }

  void _showTargetAudiencePicker(AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.only(top: 12),
          child: Container(
            padding: const EdgeInsets.all(defaultPadding),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(defaultBorderRadious * 1.6)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: Offset(0, -4))],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.targetAudience ?? 'Target Audience',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: defaultPadding / 1.5),

                  // Option: B2C
                  GestureDetector(
                    onTap: () {
                      setState(() => _targetAudience = 'b2c');
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: _targetAudience == 'b2c'
                            ? Theme.of(context).colorScheme.secondary.withOpacity(0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.b2c ?? 'Business to Consumer (B2C)',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                            ),
                          ),
                          if (_targetAudience == 'b2c')
                            Icon(Icons.check, color: Theme.of(context).colorScheme.secondary)
                        ],
                      ),
                    ),
                  ),

                  // Option: B2B
                  GestureDetector(
                    onTap: () {
                      setState(() => _targetAudience = 'b2b');
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: _targetAudience == 'b2b'
                            ? Theme.of(context).colorScheme.secondary.withOpacity(0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.b2b ?? 'Business to Business (B2B)',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                            ),
                          ),
                          if (_targetAudience == 'b2b')
                            Icon(Icons.check, color: Theme.of(context).colorScheme.secondary)
                        ],
                      ),
                    ),
                  ),

                  // Option: Both
                  GestureDetector(
                    onTap: () {
                      setState(() => _targetAudience = 'both');
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        color: _targetAudience == 'both'
                            ? Theme.of(context).colorScheme.secondary.withOpacity(0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.both ?? 'Both (B2C and B2B)',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                            ),
                          ),
                          if (_targetAudience == 'both')
                            Icon(Icons.check, color: Theme.of(context).colorScheme.secondary)
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _isMovingForward = true;
        _currentStep++;
      });
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _isMovingForward = false;
        _currentStep--;
      });
    }
  }

  void _onSkipOrBack() {
    if (_currentStep == 0) {
      Navigator.of(context).pushAndRemoveUntil(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const EntryPoint(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic);
            return FadeTransition(opacity: curved, child: child);
          },
          transitionDuration: const Duration(milliseconds: 450),
          reverseTransitionDuration: const Duration(milliseconds: 300),
        ),
        (route) => false,
      );
    } else {
      _previousStep();
    }
  }

  void _onNextOrDone() {
    if (_currentStep == _totalSteps - 1) {
      _handleComplete();
    } else {
      _nextStep();
    }
  }

  ButtonStyle _leftButtonStyle(BuildContext context) {
    return TextButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: Theme.of(context).colorScheme.secondary,
      overlayColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      minimumSize: const Size(0, _appBarButtonHeight),
      maximumSize: const Size(double.infinity, _appBarButtonHeight),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: Theme.of(context).colorScheme.secondary,
          width: 1.5,
        ),
      ),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      alignment: Alignment.center,
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.15),
    );
  }

  ButtonStyle _rightButtonStyle(BuildContext context) {
    return TextButton.styleFrom(
      backgroundColor: Theme.of(context).colorScheme.secondary,
      foregroundColor: Colors.white,
      overlayColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      minimumSize: const Size(0, _appBarButtonHeight),
      maximumSize: const Size(double.infinity, _appBarButtonHeight),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      alignment: Alignment.center,
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.15),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        titleSpacing: 0,

        title: SizedBox(
          height: _appBarButtonHeight,
          child: Row(
            children: [
              const SizedBox(width: 16),

              // LEFT — Skip / Back (shadcn ghost)
              SizedBox(
                height: _appBarButtonHeight,
                child: ShadcnGhostButton(
                  onPressed: _isLoading ? null : _onSkipOrBack,
                  child: Text(
                    _currentStep == 0
                        ? (l10n.skip ?? 'Skip')
                        : (l10n.prev ?? l10n.previous ?? 'Prev'),
                    maxLines: 1,
                    softWrap: false,
                    style: _appBarButtonTextStyle.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    strutStyle: const StrutStyle(
                      fontSize: 14,
                      height: 1.0,
                      forceStrutHeight: true,
                    ),
                  ),
                ),
              ),

              // CENTER TITLE
              Expanded(
                child: Center(
                  child: Text(
                    l10n.completeBusinessSetup,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),

              // RIGHT — Next / Done (compact TextButton to avoid extra vertical padding)
              SizedBox(
                height: _appBarButtonHeight,
                child: TextButton(
                  style: _rightButtonStyle(context),
                  onPressed: _isLoading ? null : _onNextOrDone,
                  child: _isLoading
                      ? SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.onSecondary),
                          ),
                        )
                      : (_currentStep == _totalSteps - 1
                          ? const Icon(Icons.check, size: 20)
                          : Text(
                              l10n.next ?? 'Next',
                              maxLines: 1,
                              softWrap: false,
                              style: _appBarButtonTextStyle.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              strutStyle: const StrutStyle(
                                fontSize: 14,
                                height: 1.0,
                                forceStrutHeight: true,
                              ),
                            )),
                ),
              ),

              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step Indicator
          _buildStepIndicator(l10n),
          // Form Content
          Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  switchInCurve: Curves.easeInOut,
                  switchOutCurve: Curves.easeInOut,
                  // Keep previous children stacked to avoid layout shifts when content sizes differ
                  layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
                    return Stack(
                      alignment: Alignment.topCenter,
                      children: <Widget>[
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    );
                  },
                  // Smooth fade-only transition between steps.
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    final curved = CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic);
                    return FadeTransition(opacity: curved, child: child);
                  },
                child: SingleChildScrollView(
                  key: ValueKey<int>(_currentStep),
                  padding: const EdgeInsets.only(
                    left: defaultPadding,
                    right: defaultPadding,
                    top: defaultPadding,
                    bottom: defaultPadding * 4,
                  ),
                  child: _buildCurrentStepContent(l10n),
                ),
              ),
          ),
          // bottom nav removed; controls are in AppBar
        ],
      ),
    );
  }
}

