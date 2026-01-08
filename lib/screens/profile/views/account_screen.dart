import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
                    child: Padding(
                      padding: const EdgeInsets.all(defaultPadding),
                      child: Column(
                        children: [
                          // Profile Image
                          Center(
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 60,
                                  backgroundColor: Theme.of(context).dividerColor,
                                  child: profileImageUrl != null && profileImageUrl.isNotEmpty
                                      ? ClipOval(
                                          child: CachedNetworkImage(
                                            imageUrl: profileImageUrl,
                                            fit: BoxFit.cover,
                                            width: 120,
                                            height: 120,
                                            placeholder: (context, url) => Center(
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Theme.of(context).colorScheme.primary,
                                              ),
                                            ),
                                            errorWidget: (context, url, error) => Icon(
                                              Icons.person,
                                              size: 60,
                                              color: Theme.of(context).textTheme.bodySmall?.color,
                                            ),
                                          ),
                                        )
                                      : Icon(
                                          Icons.person,
                                          size: 60,
                                          color: Theme.of(context).textTheme.bodySmall?.color,
                                        ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: CircleAvatar(
                                    radius: 20,
                                    backgroundColor: primaryColor,
                                    child: IconButton(
                                      icon: const Icon(Icons.camera_alt, color: whiteColor, size: 20),
                                      onPressed: () async {
                                        final result = await Navigator.pushNamed(context, userInfoScreenRoute);
                                        if (result == true && mounted) {
                                          clearCache(); // Clear cache when data is updated
                                          _loadUserData(forceRefresh: true);
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: defaultPadding * 2),

                          // Account Information (combined with Business Information for business accounts)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(defaultPadding),
                            decoration: BoxDecoration(
                              color: Theme.of(context).textTheme.bodyLarge!.color!.withOpacity(0.035),
                              borderRadius: BorderRadius.circular(defaultBorderRadious),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isBusiness 
                                      ? (l10n.businessInformation ?? 'Business Information')
                                      : l10n.accountInformation,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: defaultPadding),
                                // Account Information
                                _InfoRow(
                                  icon: Icons.person_outline,
                                  label: isBusiness ? l10n.businessName : l10n.fullName,
                                  value: displayName,
                                ),
                                const SizedBox(height: defaultPadding / 2),
                                _InfoRow(
                                  icon: Icons.email_outlined,
                                  label: l10n.emailAddress,
                                  value: email,
                                ),
                                if (phone.isNotEmpty) ...[
                                  const SizedBox(height: defaultPadding / 2),
                                  _InfoRow(
                                    icon: Icons.phone_outlined,
                                    label: l10n.phoneNumber,
                                    value: phone,
                                  ),
                                ],
                                // Business Information (only for business accounts)
                                if (isBusiness && _businessData != null) ...[
                                  const SizedBox(height: defaultPadding / 2),
                                  if (_businessData?.category != null && _businessData!.category.isNotEmpty) ...[
                                    _InfoRow(
                                      icon: Icons.category_outlined,
                                      label: l10n.category ?? 'Category',
                                      value: _businessData!.category,
                                    ),
                                    const SizedBox(height: defaultPadding / 2),
                                  ],
                                  if (_businessData?.address != null && _businessData!.address!.isNotEmpty) ...[
                                    _InfoRow(
                                      icon: Icons.location_on_outlined,
                                      label: l10n.addressLabel ?? 'Address',
                                      value: _businessData!.address!,
                                    ),
                                    const SizedBox(height: defaultPadding / 2),
                                  ],
                                  if (_businessData?.phone != null && _businessData!.phone!.isNotEmpty) ...[
                                    _InfoRow(
                                      icon: Icons.phone_outlined,
                                      label: l10n.phoneNumber,
                                      value: _businessData!.phone!,
                                    ),
                                    const SizedBox(height: defaultPadding / 2),
                                  ],
                                  if (_businessData?.website != null && _businessData!.website!.isNotEmpty) ...[
                                    _InfoRow(
                                      icon: Icons.language_outlined,
                                      label: l10n.websiteLabel ?? 'Website',
                                      value: _businessData!.website!,
                                    ),
                                    const SizedBox(height: defaultPadding / 2),
                                  ],
                                  if (_businessData?.description != null && _businessData!.description.isNotEmpty) ...[
                                    _InfoRow(
                                      icon: Icons.description_outlined,
                                      label: l10n.description ?? 'Description',
                                      value: _businessData!.description,
                                    ),
                                  ],
                                ],
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: defaultPadding),
                          
                          // Edit Profile Button
                          GestureDetector(
                            onTap: () async {
                              final result = await Navigator.pushNamed(context, userInfoScreenRoute);
                              if (result == true && mounted) {
                                clearCache(); // Clear cache when data is updated
                                _loadUserData(forceRefresh: true);
                              }
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: defaultPadding),
                              decoration: BoxDecoration(
                                color: primaryColor,
                                borderRadius: BorderRadius.circular(defaultBorderRadious),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.edit,
                                    color: whiteColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: defaultPadding / 2),
                                  Text(
                                    l10n.editProfile,
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          color: whiteColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).textTheme.bodySmall?.color),
        const SizedBox(width: defaultPadding / 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _cleanLabel(label),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
