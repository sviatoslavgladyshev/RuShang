import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/user_service.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/components/network_image_with_loader.dart';
import 'package:shop/route/screen_export.dart';
import 'package:shop/utils/account_type_manager.dart';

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

  Future<void> _loadUserData({bool forceRefresh = false, bool silent = false}) async {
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
      final isBusiness = userData?['accountType'] == 'business' || AccountTypeManager.isBusiness();
      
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
            final description = prefs.getString('tutorial_businessDescription') ?? '';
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
              final business = await BusinessService.getBusinessById(businessId);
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
      final newUserData = userData != null ? Map<String, dynamic>.from(userData) : null;
      if (isBusiness && businessLogoUrl != null && businessLogoUrl!.isNotEmpty) {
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
          _userData = _cachedUserData != null ? Map<String, dynamic>.from(_cachedUserData!) : null;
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
        return l10n.b2c ?? 'Business to Consumer (B2C)';
      case 'b2b':
        return l10n.b2b ?? 'Business to Business (B2B)';
      case 'both':
        return l10n.both ?? 'Both (B2C and B2B)';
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
    final user = FirebaseAuth.instance.currentUser;
    final accountType = _userData?['accountType'] as String? ?? 'individual';
    final isBusiness = accountType == 'business' || AccountTypeManager.isBusiness();
    // For business accounts, use businessName; for individual, use firstName/lastName
    final displayName = isBusiness
        ? (_userData?['businessName'] as String? ?? 'Business')
        : '${_userData?['firstName'] as String? ?? 'User'} ${_userData?['lastName'] as String? ?? ''}'.trim();
    final email = _userData?['email'] as String? ?? user?.email ?? '';
    final phone = _userData?['phone'] as String? ?? '';
    final profileImageUrl = _userData?['profileImageUrl'] as String?;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: _isLoading
          ? Center(
              child: Container(
                width: 50,
                height: 50,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            )
          : Column(
              children: [
                // Custom Header
                Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + defaultPadding / 2,
                    bottom: defaultPadding,
                    left: defaultPadding,
                    right: defaultPadding,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Theme.of(context).dividerColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(defaultBorderRadious),
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new,
                            size: 18,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                      ),
                      const SizedBox(width: defaultPadding),
                      Text(
                        l10n.account,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Profile Header Card
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.all(defaultPadding),
                          padding: const EdgeInsets.all(defaultPadding * 1.5),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                primaryColor,
                                primaryColor.withOpacity(0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // Profile Image
                              Stack(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: whiteColor,
                                        width: 4,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 10,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: CircleAvatar(
                                      radius: 50,
                                      backgroundColor: whiteColor.withOpacity(0.3),
                                      child: profileImageUrl != null && profileImageUrl.isNotEmpty
                                          ? ClipOval(
                                              child: CachedNetworkImage(
                                                imageUrl: profileImageUrl,
                                                fit: BoxFit.cover,
                                                width: 100,
                                                height: 100,
                                                placeholder: (context, url) => Center(
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    color: whiteColor,
                                                  ),
                                                ),
                                                errorWidget: (context, url, error) => Icon(
                                                  Icons.person,
                                                  size: 50,
                                                  color: whiteColor,
                                                ),
                                              ),
                                            )
                                          : Icon(
                                              Icons.person,
                                              size: 50,
                                              color: whiteColor,
                                            ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: () async {
                                        final result = await Navigator.pushNamed(context, userInfoScreenRoute);
                                        if (result == true && mounted) {
                                          clearCache();
                                          _loadUserData(forceRefresh: true);
                                        }
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: whiteColor,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.2),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          Icons.camera_alt,
                                          color: primaryColor,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: defaultPadding),
                              // Name
                              Text(
                                displayName,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: whiteColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 24,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              // Email
                              Text(
                                email,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: whiteColor.withOpacity(0.9),
                                      fontSize: 14,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                              if (phone.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.phone,
                                      size: 14,
                                      color: whiteColor.withOpacity(0.9),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      phone,
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            color: whiteColor.withOpacity(0.9),
                                            fontSize: 14,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),

                        // Business Information Section (for business accounts)
                        if (isBusiness && _businessData != null) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.businessInformation ?? 'Business Information',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                ),
                                const SizedBox(height: defaultPadding),
                                
                                // Business Details Grid
                                if (_businessData?.category != null && _businessData!.category.isNotEmpty)
                                  _InfoCard(
                                    icon: Icons.category_outlined,
                                    label: l10n.category ?? 'Category',
                                    value: _businessData!.category,
                                  ),
                                if (_businessData?.address != null && _businessData!.address!.isNotEmpty)
                                  _InfoCard(
                                    icon: Icons.location_on_outlined,
                                    label: l10n.addressLabel ?? 'Address',
                                    value: _businessData!.address!,
                                  ),
                                if (_businessData?.website != null && _businessData!.website!.isNotEmpty)
                                  _InfoCard(
                                    icon: Icons.language_outlined,
                                    label: l10n.websiteLabel ?? 'Website',
                                    value: _businessData!.website!,
                                    isLink: true,
                                  ),
                                if (_businessData?.description != null && _businessData!.description.isNotEmpty)
                                  _InfoCard(
                                    icon: Icons.description_outlined,
                                    label: l10n.description ?? 'Description',
                                    value: _businessData!.description,
                                    isMultiline: true,
                                  ),
                                if (_businessData?.targetAudience != null && _businessData!.targetAudience!.isNotEmpty)
                                  _InfoCard(
                                    icon: Icons.people_outline,
                                    label: l10n.targetAudience ?? 'Target Audience',
                                    value: _getTargetAudienceText(_businessData!.targetAudience!, l10n),
                                  ),
                                
                                // Contact Information Section
                                if (_businessData?.telegram != null && _businessData!.telegram!.isNotEmpty ||
                                    _businessData?.wechat != null && _businessData!.wechat!.isNotEmpty ||
                                    _businessData?.whatsapp != null && _businessData!.whatsapp!.isNotEmpty ||
                                    _businessData?.instagram != null && _businessData!.instagram!.isNotEmpty) ...[
                                  const SizedBox(height: defaultPadding),
                                  Text(
                                    l10n.contactInformation ?? 'Contact Information',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                  ),
                                  const SizedBox(height: defaultPadding),
                                  
                                  Row(
                                    children: [
                                      if (_businessData?.telegram != null && _businessData!.telegram!.isNotEmpty)
                                        Expanded(
                                          child: _SocialCard(
                                            icon: Icons.telegram,
                                            label: 'Telegram',
                                            value: _businessData!.telegram!,
                                          ),
                                        ),
                                      if (_businessData?.telegram != null && _businessData!.telegram!.isNotEmpty &&
                                          _businessData?.wechat != null && _businessData!.wechat!.isNotEmpty)
                                        const SizedBox(width: defaultPadding / 2),
                                      if (_businessData?.wechat != null && _businessData!.wechat!.isNotEmpty)
                                        Expanded(
                                          child: _SocialCard(
                                            icon: Icons.chat_bubble_outline,
                                            label: 'WeChat',
                                            value: _businessData!.wechat!,
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (_businessData?.whatsapp != null && _businessData!.whatsapp!.isNotEmpty ||
                                      _businessData?.instagram != null && _businessData!.instagram!.isNotEmpty)
                                    const SizedBox(height: defaultPadding / 2),
                                  Row(
                                    children: [
                                      if (_businessData?.whatsapp != null && _businessData!.whatsapp!.isNotEmpty)
                                        Expanded(
                                          child: _SocialCard(
                                            icon: Icons.phone,
                                            label: 'WhatsApp',
                                            value: _businessData!.whatsapp!,
                                          ),
                                        ),
                                      if (_businessData?.whatsapp != null && _businessData!.whatsapp!.isNotEmpty &&
                                          _businessData?.instagram != null && _businessData!.instagram!.isNotEmpty)
                                        const SizedBox(width: defaultPadding / 2),
                                      if (_businessData?.instagram != null && _businessData!.instagram!.isNotEmpty)
                                        Expanded(
                                          child: _SocialCard(
                                            icon: Icons.camera_alt,
                                            label: 'Instagram',
                                            value: _businessData!.instagram!,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                                
                                // Availability
                                if (_businessData?.availability != null && _businessData!.availability!.isNotEmpty) ...[
                                  const SizedBox(height: defaultPadding),
                                  _InfoCard(
                                    icon: Icons.access_time,
                                    label: l10n.availability ?? 'Availability',
                                    value: _businessData!.availability!,
                                    isMultiline: true,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        
                        const SizedBox(height: defaultPadding),
                        
                        // Edit Profile Button
                        Padding(
                          padding: const EdgeInsets.all(defaultPadding),
                          child: GestureDetector(
                            onTap: () async {
                              // For business accounts, navigate to tutorial screen for editing
                              final route = isBusiness ? businessSetupTutorialScreenRoute : userInfoScreenRoute;
                              final result = await Navigator.pushNamed(context, route);
                              if (result == true && mounted) {
                                clearCache(); // Clear cache when data is updated
                                _loadUserData(forceRefresh: true);
                              }
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: defaultPadding * 1.25),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [primaryColor, primaryColor.withOpacity(0.8)],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: primaryColor.withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.edit_outlined,
                                    color: whiteColor,
                                    size: 22,
                                  ),
                                  const SizedBox(width: defaultPadding / 2),
                                  Text(
                                    l10n.editProfile,
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          color: whiteColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                  ),
                                ],
                              ),
                            ),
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

// Info Card Widget for business details
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLink;
  final bool isMultiline;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    this.isLink = false,
    this.isMultiline = false,
  });

  String _cleanLabel(String label) {
    return label.replaceAll(' *', '').replaceAll(RegExp(r'\s*\(optional\)', caseSensitive: false), '').trim();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(defaultPadding * 1.25),
      margin: const EdgeInsets.only(bottom: defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  primaryColor.withOpacity(0.15),
                  primaryColor.withOpacity(0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              size: 24,
              color: primaryColor,
            ),
          ),
          const SizedBox(width: defaultPadding),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _cleanLabel(label),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.5),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: isLink ? primaryColor : null,
                        decoration: isLink ? TextDecoration.underline : null,
                      ),
                  maxLines: isMultiline ? null : 2,
                  overflow: isMultiline ? null : TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Social Card Widget for social media
class _SocialCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SocialCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  primaryColor.withOpacity(0.15),
                  primaryColor.withOpacity(0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 22,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.5),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            value.length > 12 ? '${value.substring(0, 12)}...' : value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  /// Remove asterisks and "(optional)" from labels since this is a read-only display screen
  String _cleanLabel(String label) {
    return label.replaceAll(' *', '').replaceAll(RegExp(r'\s*\(optional\)', caseSensitive: false), '').trim();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(defaultPadding),
      margin: const EdgeInsets.only(bottom: defaultPadding / 2),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 20,
              color: primaryColor,
            ),
          ),
          const SizedBox(width: defaultPadding),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _cleanLabel(label),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.6),
                        fontSize: 12,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        fontSize: 15,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
