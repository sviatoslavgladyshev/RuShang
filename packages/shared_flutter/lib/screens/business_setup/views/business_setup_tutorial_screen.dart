import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/screens/auth/views/components/custom_phone_input.dart';
import 'package:expandly/models/category_model.dart';
import 'package:expandly/entry_point.dart';
import 'package:expandly/components/custom_text_field.dart';
import 'package:expandly/components/shadcn_dropdown_field.dart';
import 'package:expandly/components/image_uploader_field.dart';
import 'package:expandly/components/text_styles.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/components/shadcn_popover.dart';
import 'package:expandly/components/custom_ui.dart';

class BusinessSetupTutorialScreen extends StatefulWidget {
  const BusinessSetupTutorialScreen({super.key});

  @override
  State<BusinessSetupTutorialScreen> createState() =>
      _BusinessSetupTutorialScreenState();
}

class _BusinessSetupTutorialScreenState
    extends State<BusinessSetupTutorialScreen> {
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _businessDescriptionController =
      TextEditingController();
  final TextEditingController _businessAddressController =
      TextEditingController();
  final TextEditingController _businessPhoneController =
      TextEditingController();
  final TextEditingController _businessWebsiteController =
      TextEditingController();
  final TextEditingController _telegramController = TextEditingController();
  final TextEditingController _wechatController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();
  final TextEditingController _instagramController = TextEditingController();
  final TextEditingController _availabilityController = TextEditingController();

  String? _businessCategory;
  String? _businessImageUrl;
  String? _targetAudience; // 'b2c', 'b2b', 'both'
  final List<String> _companyPhotos = []; // List of photo URLs
  bool _isLoading = false;
  int _currentStep =
      0; // 0: Category, 1: Details, 2: Logo, 3: Audience, 4: Contact (then Availability)
  // Number of steps in the tutorial (0..4 => 5 steps). Availability is the last step.
  final int _totalSteps = 5;
  final ShadPopoverController _audiencePopoverControllerStep2 =
      ShadPopoverController();
  final ShadPopoverController _audiencePopoverControllerStep4 =
      ShadPopoverController();

  // Availability state
  final Map<String, bool> _selectedDays = {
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
      debugPrint('Error precaching tutorial images: $e');
    }
  }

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

  Future<void> _handleComplete() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      // Persist tutorial data so Account screen can display user's selections
      await prefs.setString(
          'tutorial_businessName', _businessNameController.text.trim());
      if (_businessCategory != null) {
        await prefs.setString('tutorial_businessCategory', _businessCategory!);
      }
      await prefs.setString('tutorial_businessDescription',
          _businessDescriptionController.text.trim());
      if (_targetAudience != null) {
        await prefs.setString('tutorial_targetAudience', _targetAudience!);
      }
      await prefs.setString(
          'tutorial_businessWebsite', _businessWebsiteController.text.trim());
      await prefs.setString(
          'tutorial_businessPhone', _businessPhoneController.text.trim());
      await prefs.setString(
          'tutorial_telegram', _telegramController.text.trim());
      await prefs.setString('tutorial_wechat', _wechatController.text.trim());
      await prefs.setString(
          'tutorial_whatsapp', _whatsappController.text.trim());
      await prefs.setString(
          'tutorial_instagram', _instagramController.text.trim());
      await prefs.setString(
          'tutorial_availability', _availabilityController.text.trim());
      if (_businessImageUrl != null) {
        await prefs.setString('tutorial_businessImageUrl', _businessImageUrl!);
      }
      await prefs.setBool('tutorialCompleted', true);
    } catch (e) {
      debugPrint('Could not update tutorialCompleted flag: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.of(context).pushAndRemoveUntil(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const EntryPoint(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              final curved = CurvedAnimation(
                  parent: animation, curve: Curves.easeInOutCubic);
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
    // Use ShadProgress (shadcn-style) inside a constrained box as requested.
    final double progressValue = (_currentStep + 1) / _totalSteps;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.only(
              top: defaultPadding,
              left: defaultPadding,
              right: defaultPadding,
              bottom: 8),
          color: Colors.white,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.9,
              ),
              child: ShadProgress(value: progressValue, color: Colors.black),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(
              left: defaultPadding, right: defaultPadding),
          child: AppDivider(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.25),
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
      CategoryModel(
          title: l10n.restaurants,
          image:
              "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400&q=80"),
      CategoryModel(
          title: l10n.entertainment,
          image:
              "https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=400&q=80"),
      CategoryModel(
          title: l10n.food,
          image:
              "https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400&q=80"),
      CategoryModel(
          title: l10n.business,
          image:
              "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=400&q=80"),
      CategoryModel(
          title: l10n.beauty,
          image:
              "https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=400&q=80"),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Form Description
        Text(
          l10n.chooseCategoryDescription,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.7),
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
          l10n.stepBusinessDetailsDescription,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.7),
                height: 1.5,
              ),
        ),
        const SizedBox(height: defaultPadding),
        CustomTextField(
          controller: _businessNameController,
          label: l10n.businessNameLabel,
          hint: l10n.hintBusinessName,
          icon: Icons.business,
        ),
        const SizedBox(height: defaultPadding * 1.25),
        CustomTextField(
          controller: _businessDescriptionController,
          label: l10n.descriptionLabel,
          hint: l10n.hintBusinessDescription,
          icon: Icons.description,
          maxLines: 3,
        ),
        const SizedBox(height: defaultPadding * 1.25),

        // Target Audience (shadcn-style dropdown)
        ShadcnDropdownField(
          label: l10n.targetAudience,
          hint: l10n.hintTargetAudience,
          value: _targetAudience,
          items: [
            DropdownMenuItem(
                value: 'b2c',
                child: Text(l10n.b2c,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black))),
            DropdownMenuItem(
                value: 'b2b',
                child: Text(l10n.b2b,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black))),
            DropdownMenuItem(
                value: 'both',
                child: Text(l10n.both,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black))),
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
    final double borderWidth = isSelected ? 2.5 : 1.5;
    final double imageCornerRadius = (defaultBorderRadious - borderWidth)
        .clamp(0.0, defaultBorderRadious)
        .toDouble();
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
                ? Border.all(color: Colors.black, width: 2.5)
                : Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.14),
                    width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isSelected ? 0.14 : 0.08),
                blurRadius: isSelected ? 16 : 10,
                offset: Offset(0, isSelected ? 8 : 3),
              ),
            ],
            color: Theme.of(context).colorScheme.surface,
            image: (category.image != null && category.image!.isNotEmpty)
                ? DecorationImage(
                    image: NetworkImage(category.image!),
                    fit: BoxFit.cover,
                    // Apply grayscale filter when NOT selected; keep color for selected item
                    colorFilter: isSelected
                        ? null
                        : const ColorFilter.matrix(<double>[
                            0.2126,
                            0.7152,
                            0.0722,
                            0,
                            0,
                            0.2126,
                            0.7152,
                            0.0722,
                            0,
                            0,
                            0.2126,
                            0.7152,
                            0.0722,
                            0,
                            0,
                            0,
                            0,
                            0,
                            1,
                            0,
                          ]),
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
                      topLeft: Radius.circular(imageCornerRadius),
                      topRight: Radius.circular(imageCornerRadius),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.06),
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
                      bottomLeft: Radius.circular(imageCornerRadius),
                      bottomRight: Radius.circular(imageCornerRadius),
                    ),
                  ),
                  child: Text(
                    category.title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1.0,
                      color: isSelected
                          ? Colors.black
                          : Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.95),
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

  Widget _buildStep3Content(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.stepLogoDescription,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.7),
                height: 1.5,
              ),
        ),
        const SizedBox(height: defaultPadding),

        // Business Logo
        ImageUploaderField(
          label: l10n.businessLogo,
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
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.7),
                height: 1.5,
              ),
        ),
        const SizedBox(height: defaultPadding),

        // Contact: phone and social media
        CustomPhoneInput(
          controller: _businessPhoneController,
          hintText: l10n.phoneNumber,
        ),
        const SizedBox(height: defaultPadding * 1.25),

        CustomTextField(
          controller: _telegramController,
          label: l10n.telegram,
          hint: l10n.hintTelegram,
          icon: Icons.telegram,
        ),
        const SizedBox(height: defaultPadding * 1.25),

        CustomTextField(
          controller: _wechatController,
          label: l10n.wechat,
          hint: l10n.hintWeChat,
          icon: Icons.chat_bubble_outline,
        ),
        const SizedBox(height: defaultPadding * 1.25),

        CustomTextField(
          controller: _whatsappController,
          label: 'WhatsApp',
          hint: l10n.hintWhatsApp,
          icon: Icons.phone,
        ),
        const SizedBox(height: defaultPadding * 1.25),

        CustomTextField(
          controller: _instagramController,
          label: 'Instagram',
          hint: l10n.hintInstagram,
          icon: Icons.camera_alt,
        ),
        const SizedBox(height: defaultPadding * 1.25),

        // Website moved into this contact step per user request
        CustomTextField(
          controller: _businessWebsiteController,
          label: l10n.websiteLabel,
          hint: l10n.hintWebsite,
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
          l10n.stepAvailabilityDescription,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.7),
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
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.black.withValues(alpha: 0.08)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Colors.black
                              : Theme.of(context)
                                  .colorScheme
                                  .outline
                                  .withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        day['label'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.black
                              : Theme.of(context).colorScheme.onSurface,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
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
                            onTap: isSelected
                                ? () => _showCustomTimePicker(true)
                                : null,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(
                            Icons.arrow_forward,
                            size: 16,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.4),
                          ),
                        ),
                        Expanded(
                          child: _buildCompactTimePicker(
                            time: _endTime,
                            enabled: isSelected,
                            onTap: isSelected
                                ? () => _showCustomTimePicker(false)
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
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
                ? Colors.black.withValues(alpha: 0.25)
                : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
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
                  ? Colors.black
                  : Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.3),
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

    _availabilityController.text =
        '$daysString: $startFormatted - $endFormatted';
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

    showAppBottomSheet(
      context,
      child: StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),

                Text(
                  isStartTime ? l10n.startTime : l10n.endTime,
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
                            l10n.hour,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.6),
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
                              controller: FixedExtentScrollController(
                                  initialItem: selectedHour),
                              childDelegate: ListWheelChildBuilderDelegate(
                                builder: (context, index) {
                                  if (index < 0 || index > 23) return null;
                                  final isSelected = index == selectedHour;
                                  return Center(
                                    child: Text(
                                      index.toString().padLeft(2, '0'),
                                      style: TextStyle(
                                        fontSize: isSelected ? 28 : 20,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: isSelected
                                            ? Colors.black
                                            : Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withValues(alpha: 0.5),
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
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.3),
                              ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            l10n.minute,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.6),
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
                              controller: FixedExtentScrollController(
                                  initialItem: selectedMinute ~/ 5),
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
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: isSelected
                                            ? Colors.black
                                            : Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withValues(alpha: 0.5),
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
                  onChanged: (v) =>
                      setModalState(() => applyToAll = v ?? false),
                  label: Text(l10n.applyToAllSelectedDays),
                ),

                const SizedBox(height: 12),

                // Confirm button
                SizedBox(
                  width: double.infinity,
                  child: ShadcnPrimaryButton(
                    color: Colors.black,
                    onPressed: () {
                      setState(() {
                        if (isStartTime) {
                          _startTime = TimeOfDay(
                              hour: selectedHour, minute: selectedMinute);
                        } else {
                          _endTime = TimeOfDay(
                              hour: selectedHour, minute: selectedMinute);
                        }

                        // If applyToAll is checked, keep behavior identical to previous 'apply' action
                        if (applyToAll) {
                          // _startTime/_endTime are global; this applies to all selected days
                        }

                        _updateAvailabilityString();
                      });
                      Navigator.pop(context);
                    },
                    child: Text(l10n.confirm),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _currentStep++;
      });
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  void _onSkipOrBack() {
    if (_currentStep == 0) {
      Navigator.of(context).pushAndRemoveUntil(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const EntryPoint(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
                parent: animation, curve: Curves.easeInOutCubic);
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

  // Right button styling handled inline via AppTextButton parameters

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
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
                    _currentStep == 0 ? l10n.skip : l10n.prev,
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
                child: AppTextButton(
                  foregroundColor: Colors.white,
                  onPressed: _isLoading ? null : _onNextOrDone,
                  child: _isLoading
                      ? const AppSpinner(size: 5)
                      : (_currentStep == _totalSteps - 1
                          ? const Icon(Icons.check, size: 20)
                          : Text(
                              l10n.next,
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
              layoutBuilder:
                  (Widget? currentChild, List<Widget> previousChildren) {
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
                final curved = CurvedAnimation(
                    parent: animation, curve: Curves.easeInOutCubic);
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
