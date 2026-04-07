import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/user_service.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/services/auth_service.dart';
import 'package:shop/services/presence_service.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/route/screen_export.dart';
import 'package:shop/utils/account_type_manager.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/icons/category_icons.dart';

// Shadcn-style helper widgets for Account screen
class ShadcnCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const ShadcnCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

class ShadcnSectionTitle extends StatelessWidget {
  final String text;
  const ShadcnSectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class ShadcnInfoRow extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String value;
  final bool isMultiline;
  final bool bordered;

  const ShadcnInfoRow(
      {super.key,
      this.icon,
      required this.label,
      required this.value,
      this.isMultiline = false,
      this.bordered = true});

  @override
  Widget build(BuildContext context) {
    final child = Row(
      crossAxisAlignment:
          isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: Colors.grey),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );

    if (!bordered) {
      return Padding(
        padding: const EdgeInsets.symmetric(
            vertical: 8.0, horizontal: defaultPadding),
        child: child,
      );
    }

    return ShadcnCard(child: child);
  }
}

class ShadcnSocialCard extends StatelessWidget {
  final Widget icon;
  final String label;
  final String value;
  final bool bordered;

  const ShadcnSocialCard(
      {super.key,
      required this.icon,
      required this.label,
      required this.value,
      this.bordered = true});

  @override
  Widget build(BuildContext context) {
    final child = Row(
      children: [
        SizedBox(width: 24, height: 24, child: icon),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    if (!bordered) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: child,
      );
    }

    return ShadcnCard(
      padding: const EdgeInsets.all(12),
      child: child,
    );
  }
}

// Toggle this to show hardcoded demo data for faster UI iteration
const bool kDevAccountPreview = true;

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();

  /// Get cached user image URL (for use by other screens)
  static String? getCachedUserImageUrl() {
    if (_AccountScreenState._cachedUserData == null) return null;
    final isBusiness = AccountTypeManager.isBusiness();
    if (isBusiness && _AccountScreenState._cachedBusinessData != null) {
      return _AccountScreenState._cachedBusinessData!.image;
    }
    return _AccountScreenState._cachedUserData!['profileImageUrl'] as String?;
  }
}

class _AccountScreenState extends State<AccountScreen> {
  Map<String, dynamic>? _userData;
  BusinessModel? _businessData;
  bool _isLoading = true;

  // Static cache for account data
  static Map<String, dynamic>? _cachedUserData;
  static BusinessModel? _cachedBusinessData;
  static DateTime? _cacheTimestamp;
  static const Duration _cacheExpiry = Duration(minutes: 5);

  @override
  void initState() {
    super.initState();
    // Check cache first before showing loading
    if (_cachedUserData != null && _cacheTimestamp != null) {
      final cacheAge = DateTime.now().difference(_cacheTimestamp!);
      if (cacheAge < _cacheExpiry) {
        // Use cached data immediately without loading state
        _userData = Map<String, dynamic>.from(_cachedUserData!);
        _businessData = _cachedBusinessData;
        _isLoading = false;
        // Load fresh data silently in background
        _loadUserData(forceRefresh: true, silent: true);
        return;
      }
    }
    // No cache or expired, load fresh data
    _loadUserData();
  }

  /// Clear the cache (call this when data is updated)
  static void clearCache() {
    _cachedUserData = null;
    _cachedBusinessData = null;
    _cacheTimestamp = null;
  }

  Future<void> _loadUserData(
      {bool forceRefresh = false, bool silent = false}) async {
    // Check cache first if not forcing refresh
    if (!forceRefresh && _cachedUserData != null && _cacheTimestamp != null) {
      final cacheAge = DateTime.now().difference(_cacheTimestamp!);
      if (cacheAge < _cacheExpiry) {
        // Use cached data immediately
        if (!silent && mounted) {
          setState(() {
            _userData = Map<String, dynamic>.from(_cachedUserData!);
            _businessData = _cachedBusinessData;
            _isLoading = false;
          });
        }
        // Don't refresh in background - cache is still valid
        return;
      }
    }

    // Load fresh data
    try {
      final userData = await UserService.getUserData();
      final isBusiness = userData?['accountType'] == 'business' ||
          AccountTypeManager.isBusiness();

      // For business accounts, fetch the full business information
      BusinessModel? businessData;
      String? businessLogoUrl;
      if (isBusiness) {
        // First try to load from SharedPreferences (for testing without auth)
        try {
          final prefs = await SharedPreferences.getInstance();
          final tutorialCompleted = prefs.getBool('tutorialCompleted') ?? false;

          if (tutorialCompleted) {
            // Load tutorial data from local storage
            final businessName = prefs.getString('tutorial_businessName') ?? '';
            final category = prefs.getString('tutorial_businessCategory') ?? '';
            final description =
                prefs.getString('tutorial_businessDescription') ?? '';
            final targetAudience = prefs.getString('tutorial_targetAudience');
            final website = prefs.getString('tutorial_businessWebsite');
            final phone = prefs.getString('tutorial_businessPhone');
            final telegram = prefs.getString('tutorial_telegram');
            final wechat = prefs.getString('tutorial_wechat');
            final whatsapp = prefs.getString('tutorial_whatsapp');
            final instagram = prefs.getString('tutorial_instagram');
            final availability = prefs.getString('tutorial_availability');
            final imageUrl = prefs.getString('tutorial_businessImageUrl');

            // Create BusinessModel from local data
            if (businessName.isNotEmpty || category.isNotEmpty) {
              businessData = BusinessModel(
                id: 'local',
                image: imageUrl ?? '',
                category: category,
                title: businessName,
                description: description,
                website: website,
                phone: phone,
                targetAudience: targetAudience,
                telegram: telegram,
                wechat: wechat,
                whatsapp: whatsapp,
                instagram: instagram,
                availability: availability,
              );
              businessLogoUrl = imageUrl;
            }
          }
        } catch (e) {
          print('Error loading tutorial data from SharedPreferences: $e');
        }

        // If no local data, try Firebase
        if (businessData == null) {
          final businessId = userData?['businessId'] as String?;
          if (businessId != null) {
            try {
              final business =
                  await BusinessService.getBusinessById(businessId);
              if (business != null) {
                businessData = business;
                businessLogoUrl = business.image;
              }
            } catch (e) {
              print('Error fetching business data: $e');
            }
          }
        }
      }

      // Check if data actually changed
      final newUserData =
          userData != null ? Map<String, dynamic>.from(userData) : null;
      if (isBusiness && businessLogoUrl != null && businessLogoUrl.isNotEmpty) {
        newUserData?['profileImageUrl'] = businessLogoUrl;
      }

      final dataChanged = !_isDataEqual(_cachedUserData, newUserData) ||
          !_isBusinessDataEqual(_cachedBusinessData, businessData);

      // Update cache
      _cachedUserData = newUserData;
      _cachedBusinessData = businessData;
      _cacheTimestamp = DateTime.now();

      // Only update UI if data changed or not silent
      if (mounted && (!silent || dataChanged)) {
        setState(() {
          _userData = _cachedUserData != null
              ? Map<String, dynamic>.from(_cachedUserData!)
              : null;
          _businessData = _cachedBusinessData;
          _isLoading = false;
        });
      } else if (mounted && silent && !dataChanged) {
        // Data didn't change, just update loading state if needed
        if (_isLoading) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('Error loading user data: $e');
      if (mounted && !silent) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getTargetAudienceText(String value, AppLocalizations l10n) {
    switch (value) {
      case 'b2c':
        return l10n.b2c;
      case 'b2b':
        return l10n.b2b;
      case 'both':
        return l10n.both;
      default:
        return value;
    }
  }

  bool _isDataEqual(Map<String, dynamic>? a, Map<String, dynamic>? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (a[key] != b[key]) return false;
    }
    return true;
  }

  bool _isBusinessDataEqual(BusinessModel? a, BusinessModel? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;
    return a.id == b.id &&
        a.title == b.title &&
        a.category == b.category &&
        a.address == b.address &&
        a.phone == b.phone &&
        a.website == b.website &&
        a.description == b.description &&
        a.image == b.image;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accountType = _userData?['accountType'] as String? ?? 'individual';

    // Use a local businessData reference so we don't mutate state during dev preview
    BusinessModel? businessDataLocal = _businessData;
    bool isBusiness = accountType == 'business' ||
        AccountTypeManager.isBusiness() ||
        businessDataLocal != null;

    // DEV: override with hardcoded demo data for UI iteration
    if (kDevAccountPreview) {
      final demoBusiness = BusinessModel(
        id: 'demo',
        image:
            'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80',
        category: 'Cafes',
        title: 'Demo Café',
        description: 'A cozy demo café showcasing the refreshed account UI.',
        phone: '+1 555 123 4567',
        website: 'https://demo.example',
        targetAudience: 'b2c',
        telegram: '@democafe',
        wechat: 'democafe',
        whatsapp: '+15551234567',
        instagram: '@democafe',
        availability: 'Mon–Fri 9:00–18:00',
      );
      businessDataLocal = demoBusiness;
      isBusiness = true;
    }

    // For business accounts, prefer onboarding/business data; otherwise use user fields
    String displayName = isBusiness
        ? (businessDataLocal?.title ??
            _userData?['businessName'] as String? ??
            'Business')
        : '${_userData?['firstName'] as String? ?? 'User'} ${_userData?['lastName'] as String? ?? ''}'
            .trim();
    String email = isBusiness
        ? (businessDataLocal?.website ?? _userData?['email'] as String? ?? '')
        : (_userData?['email'] as String? ?? '');
    String profileImageUrl = businessDataLocal?.image ??
        _userData?['profileImageUrl'] as String? ??
        '';

    // DEV: override with hardcoded demo data for UI iteration
    if (kDevAccountPreview) {
      isBusiness = true;
      final demoBusiness = BusinessModel(
        id: 'dev',
        image:
            'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=800&q=80',
        category: 'Cafe',
        title: 'Demo Coffee Co.',
        description: 'Warm coffee, friendly faces — demo content for UI work.',
        address: '123 Demo Street, City',
        phone: '+1 (555) 123-4567',
        website: 'https://demo.coffee',
        targetAudience: 'b2c',
        telegram: '@democoffee',
        wechat: 'democoffee_wechat',
        whatsapp: '+15551234567',
        instagram: '@democoffee',
        availability: 'Mon–Fri 8:00–20:00',
      );

      // Override display fields
      displayName = demoBusiness.title;
      email = demoBusiness.website ?? 'hello@demo.coffee';
      profileImageUrl = demoBusiness.image;
      _businessData = demoBusiness;
    }

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        centerTitle: true,
        title: Text(
          l10n.account,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        actions: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
            child: AppIconButton(
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.edit, color: Colors.white, size: 18),
              onPressed: () async {
                final route = isBusiness
                    ? businessSetupTutorialScreenRoute
                    : userInfoScreenRoute;
                final result = await Navigator.pushNamed(context, route);
                if (result == true && mounted) {
                  clearCache();
                  _loadUserData(forceRefresh: true);
                }
              },
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: AppSpinner())
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Profile (logo + title) — plain, no card border per request
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12.0, horizontal: 16.0),
                          child: Column(
                            children: [
                              Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 48,
                                    backgroundColor: Theme.of(context)
                                        .dividerColor
                                        .withValues(alpha: 0.08),
                                    backgroundImage: profileImageUrl.isNotEmpty
                                        ? CachedNetworkImageProvider(
                                            profileImageUrl) as ImageProvider
                                        : null,
                                    child: profileImageUrl.isEmpty
                                        ? const Icon(Icons.person, size: 42)
                                        : null,
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: ShadcnGhostButton(
                                      onPressed: () async {
                                        final result =
                                            await Navigator.pushNamed(
                                                context, userInfoScreenRoute);
                                        if (result == true && mounted) {
                                          clearCache();
                                          _loadUserData(forceRefresh: true);
                                        }
                                      },
                                      backgroundColor: Colors.grey.shade200,
                                      padding: const EdgeInsets.all(8),
                                      child: const Icon(Icons.edit,
                                          size: 16, color: Colors.black54),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                displayName,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w600),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              if (!isBusiness)
                                Text(
                                  email,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: Colors.grey),
                                  textAlign: TextAlign.center,
                                ),
                            ],
                          ),
                        ),

                        // Business Information Section (for business accounts)
                        if (isBusiness && _businessData != null) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: defaultPadding),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Business Details Grid
                                if (_businessData!.category.isNotEmpty) ...[
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0),
                                    child: Builder(builder: (context) {
                                      final categoryText =
                                          _businessData!.category;
                                      return ShadcnCard(
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    l10n.category.toUpperCase(),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .labelSmall
                                                        ?.copyWith(
                                                            color: Colors.grey),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    categoryText,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodyLarge
                                                        ?.copyWith(
                                                            fontWeight:
                                                                FontWeight
                                                                    .w500),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ),
                                ],
                                if (_businessData?.address != null &&
                                    _businessData!.address!.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: ShadcnCard(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  l10n.addressLabel
                                                      .toUpperCase(),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                          color: Colors.grey),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  _businessData!.address!,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyLarge
                                                      ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w500),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          // Mock map preview on the right
                                          Container(
                                            width: 100,
                                            height: 64,
                                            decoration: BoxDecoration(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface
                                                  .withValues(alpha: 0.04),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Center(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.map,
                                                      size: 26,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .primary),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    'Preview',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall
                                                        ?.copyWith(
                                                            color: Colors.grey,
                                                            fontSize: 11),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                if (_businessData?.website != null &&
                                    _businessData!.website!.isNotEmpty)
                                  ShadcnInfoRow(
                                    label: l10n.websiteLabel,
                                    value: _businessData!.website!,
                                    bordered: false,
                                  ),

                                if (_businessData?.description != null &&
                                    _businessData!.description.isNotEmpty)
                                  ShadcnInfoRow(
                                    label: l10n.description,
                                    value: _businessData!.description,
                                    isMultiline: true,
                                  ),
                                if (_businessData?.targetAudience != null &&
                                    _businessData!.targetAudience!.isNotEmpty)
                                  ShadcnInfoRow(
                                    label: l10n.targetAudience,
                                    value: _getTargetAudienceText(
                                        _businessData!.targetAudience!, l10n),
                                  ),

                                // Contact Information Section
                                if (_businessData?.telegram != null &&
                                        _businessData!.telegram!.isNotEmpty ||
                                    _businessData?.wechat != null &&
                                        _businessData!.wechat!.isNotEmpty ||
                                    _businessData?.whatsapp != null &&
                                        _businessData!.whatsapp!.isNotEmpty ||
                                    _businessData?.instagram != null &&
                                        _businessData!.instagram!.isNotEmpty ||
                                    _businessData?.phone != null &&
                                        _businessData!.phone!.isNotEmpty) ...[
                                  const SizedBox(height: defaultPadding),
                                  Text(
                                    l10n.contactInformation,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                  ),
                                  const SizedBox(height: defaultPadding),
                                  Row(
                                    children: [
                                      if (_businessData?.telegram != null &&
                                          _businessData!.telegram!.isNotEmpty)
                                        Expanded(
                                          child: ShadcnCard(
                                            padding: const EdgeInsets.all(12),
                                            child: Row(
                                              children: [
                                                CategoryIcons.telegram(
                                                    size: 24),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    _businessData!.telegram!,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodyMedium,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      if ((_businessData?.telegram != null &&
                                              _businessData!
                                                  .telegram!.isNotEmpty) &&
                                          _businessData?.wechat != null &&
                                          _businessData!.wechat!.isNotEmpty)
                                        const SizedBox(
                                            width: defaultPadding / 2),
                                      if (_businessData?.wechat != null &&
                                          _businessData!.wechat!.isNotEmpty)
                                        Expanded(
                                          child: ShadcnCard(
                                            padding: const EdgeInsets.all(12),
                                            child: Row(
                                              children: [
                                                CategoryIcons.weChat(size: 24),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    _businessData!.wechat!,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodyMedium,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (_businessData?.whatsapp != null &&
                                          _businessData!.whatsapp!.isNotEmpty ||
                                      _businessData?.instagram != null &&
                                          _businessData!.instagram!.isNotEmpty)
                                    const SizedBox(height: defaultPadding / 2),
                                  Row(
                                    children: [
                                      if (_businessData?.whatsapp != null &&
                                          _businessData!.whatsapp!.isNotEmpty)
                                        Expanded(
                                          child: ShadcnSocialCard(
                                            icon: CategoryIcons.phone(size: 18),
                                            label: 'WhatsApp',
                                            value: _businessData!.whatsapp!,
                                          ),
                                        ),
                                      if (_businessData?.whatsapp != null &&
                                          _businessData!.whatsapp!.isNotEmpty &&
                                          _businessData?.instagram != null &&
                                          _businessData!.instagram!.isNotEmpty)
                                        const SizedBox(
                                            width: defaultPadding / 2),
                                      if (_businessData?.instagram != null &&
                                          _businessData!.instagram!.isNotEmpty)
                                        Expanded(
                                          child: ShadcnCard(
                                            padding: const EdgeInsets.all(12),
                                            child: Row(
                                              children: [
                                                CategoryIcons.instagram(
                                                    size: 24),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    _businessData!.instagram!,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodyMedium,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],

                                // Availability
                                if (_businessData?.availability != null &&
                                    _businessData!
                                        .availability!.isNotEmpty) ...[
                                  const SizedBox(height: defaultPadding),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.availability,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18,
                                              ),
                                        ),
                                        const SizedBox(height: defaultPadding),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: defaultPadding),
                                          child: Text(
                                            _businessData!.availability!,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyLarge
                                                ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.w500),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: defaultPadding),

                        // Logout and Delete Account actions. Add bottom spacing so the home nav isn't flush against the buttons.
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: defaultPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ShadcnGhostButton(
                                onPressed: () async {
                                  final navigator = Navigator.of(context);
                                  AccountTypeManager.setAccountType(null);
                                  PresenceService.dispose();
                                  clearCache();
                                  await AuthService.signOut();
                                  if (!mounted) return;
                                  navigator.pushNamedAndRemoveUntil(
                                    logInScreenRoute,
                                    (r) => false,
                                  );
                                },
                                textColor: errorColor,
                                child: Text(l10n.logOut),
                              ),
                              const SizedBox(height: 12),
                              ShadcnGhostButton(
                                onPressed: () async {
                                  final navigator = Navigator.of(context);
                                  final confirm = await showAppDialog<bool>(
                                    context: context,
                                    title: 'Delete account',
                                    content:
                                        'This will permanently delete your account. This action cannot be undone.',
                                    actions: [
                                      AppDialogAction(
                                          label: 'Cancel',
                                          onPressed: () =>
                                              Navigator.of(context).pop(false)),
                                      AppDialogAction(
                                          label: 'Delete',
                                          onPressed: () =>
                                              Navigator.of(context).pop(true),
                                          isDestructive: true),
                                    ],
                                  );
                                  if (confirm != true) return;
                                  if (!mounted) return;

                                  showAppLoading(navigator.context);

                                  final success =
                                      await AuthService.deleteAccount();

                                  if (!mounted) return;
                                  navigator.pop();

                                  if (success) {
                                    AccountTypeManager.setAccountType(null);
                                    PresenceService.dispose();
                                    clearCache();
                                    navigator.pushNamedAndRemoveUntil(
                                      logInScreenRoute,
                                      (r) => false,
                                    );
                                  } else {
                                    await showAppDialog<void>(
                                      context: navigator.context,
                                      title: 'Error',
                                      content:
                                          'Failed to delete account. Please try again.',
                                      actions: [
                                        AppDialogAction(
                                            label: 'OK',
                                            onPressed: () =>
                                                Navigator.of(context).pop(),
                                            isPrimary: true),
                                      ],
                                    );
                                  }
                                },
                                textColor: errorColor,
                                child: const Text('Delete account'),
                              ),

                              // Extra bottom spacing so the bottom nav / home button isn't flush against these actions when scrolled.
                              const SizedBox(height: 80),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
