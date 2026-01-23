import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop/components/list_tile/divider_list_tile.dart';
import 'package:shop/components/network_image_with_loader.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/route/screen_export.dart';
import 'package:shop/utils/account_type_manager.dart';
import 'package:shop/services/user_service.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/screens/bookings/views/bookings_screen.dart';
import 'package:shop/screens/b2b/views/b2b_offers_screen.dart';
import 'package:shop/services/location_service.dart';
import 'package:shop/components/location_picker.dart';
import 'package:shop/utils/translation_service.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/main.dart';
import 'account_screen.dart';

import 'components/profile_card.dart';
import 'components/profile_menu_item_list_tile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  bool _tutorialCompleted = false;
  LocationData? _currentLocation;
  String? _translatedCity;
  String? _translatedCountry;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadLocation();
    _loadTutorialStatus();
  }

  Future<void> _loadTutorialStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _tutorialCompleted = prefs.getBool('tutorialCompleted') ?? false;
      });
    } catch (e) {
      print('Error loading tutorial status: $e');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_currentLocation != null) {
      _translateLocationNames();
    }
  }

  Future<void> _loadLocation() async {
    try {
      final location = await LocationService.getSavedLocation();
      setState(() {
        _currentLocation = location;
        _translatedCity = null;
        _translatedCountry = null;
      });
      if (location != null) {
        _translateLocationNames();
      }
    } catch (_) {}
  }

  void _translateLocationNames() {
    if (_currentLocation == null) return;

    final currentLocale = Localizations.localeOf(context);
    final targetLanguage = currentLocale.languageCode;

    final translatedCity = TranslationService.translateCity(
      _currentLocation!.city,
      targetLanguage,
    );
    final translatedCountry = TranslationService.translateCountry(
      _currentLocation!.country,
      targetLanguage,
    );

    setState(() {
      _translatedCity = translatedCity;
      _translatedCountry = translatedCountry;
    });
  }

  Future<void> _openLocationPicker() async {
    final result = await Navigator.push<LocationData>(
      context,
      MaterialPageRoute(
        builder: (context) => LocationPicker(
          initialLocation: _currentLocation,
          onLocationSelected: (LocationData location) {
            setState(() {
              _currentLocation = location;
              _translatedCity = null;
              _translatedCountry = null;
            });
            LocationService.saveLocation(location);
            _translateLocationNames();
          },
          showAutoLocateButton: true,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _currentLocation = result;
        _translatedCity = null;
        _translatedCountry = null;
      });
      await LocationService.saveLocation(result);
      _translateLocationNames();
    }
  }

  String _getLocationDisplayName() {
    if (_currentLocation == null) {
      return 'Select';
    }
    final city = _translatedCity ?? _currentLocation!.city;
    final country = _translatedCountry ?? _currentLocation!.country;
    return '$city, $country';
  }

  String _getCurrentLanguageName(BuildContext context) {
    final currentLocale = Localizations.localeOf(context);
    switch (currentLocale.languageCode) {
      case 'en':
        return 'English';
      case 'ru':
        return 'Русский';
      case 'zh':
        return '中文';
      default:
        return 'English';
    }
  }

  Widget _buildThemeToggleTile(BuildContext context) {
    final themeMode = MyApp.of(context)?.themeMode ?? ThemeMode.light;
    final isDark = themeMode == ThemeMode.dark;
    
    return Column(
      children: [
        ListTile(
          onTap: _toggleTheme,
          minLeadingWidth: 24,
          leading: Icon(
            isDark ? Icons.dark_mode : Icons.light_mode,
            size: 24,
            color: Theme.of(context).iconTheme.color,
          ),
          title: const Text(
            'Dark Theme',
            style: TextStyle(fontSize: 14, height: 1),
          ),
          trailing: Switch(
            value: isDark,
            onChanged: (value) {
              _toggleTheme();
            },
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  void _toggleTheme() {
    final myAppState = MyApp.of(context);
    if (myAppState != null) {
      final currentTheme = myAppState.themeMode;
      final newTheme = currentTheme == ThemeMode.dark 
          ? ThemeMode.light 
          : ThemeMode.dark;
      myAppState.setThemeMode(newTheme);
    }
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await UserService.getUserData();
      final user = FirebaseAuth.instance.currentUser;
      final isBusiness = userData?['accountType'] == 'business' || AccountTypeManager.isBusiness();
      
      // For business accounts, fetch the business logo
      String? businessLogoUrl;
      if (isBusiness) {
        final businessId = userData?['businessId'] as String?;
        if (businessId != null) {
          try {
            final business = await BusinessService.getBusinessById(businessId);
            businessLogoUrl = business?.image;
          } catch (e) {
            print('Error fetching business logo: $e');
          }
        }
      }
      
      setState(() {
        _userData = userData;
        // For business accounts, use business logo if available, otherwise use profileImageUrl
        if (isBusiness && businessLogoUrl != null && businessLogoUrl!.isNotEmpty) {
          _userData?['profileImageUrl'] = businessLogoUrl;
        }
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading user data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshUserData() async {
    await _loadUserData();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = FirebaseAuth.instance.currentUser;
    final isBusiness = _userData?['accountType'] == 'business' || AccountTypeManager.isBusiness();
    // For business accounts, use businessName; for individual, use firstName
    final displayName = isBusiness 
        ? (_userData?['businessName'] as String? ?? l10n.businessAccount)
        : (_userData?['firstName'] as String? ?? 'User');
    final email = _userData?['email'] as String? ?? user?.email ?? 'user@example.com';
    final profileImageUrl = _userData?['profileImageUrl'] as String? ?? '';
    
    return Scaffold(
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Add space between header and content
                  SizedBox(height: defaultPadding),
                  // Profile content
                  Expanded(
                    child: ListView(
                      children: [
                        ProfileCard(
                  name: displayName,
                  email: email,
                  imageSrc: profileImageUrl,
                  proLableText: isBusiness ? l10n.business : "",
                  isPro: isBusiness,
                  isShowHi: false,
                  press: () async {
                    final result = await Navigator.pushNamed(context, userInfoScreenRoute);
                    // Refresh user data after returning from user info screen
                    if (result == true) {
                      _refreshUserData();
                    }
                  },
                ),
          // Starter plan banner - commented out
          // Padding(
          //   padding: const EdgeInsets.symmetric(
          //       horizontal: defaultPadding, vertical: defaultPadding * 1.5),
          //   child: GestureDetector(
          //     onTap: () {},
          //     child: const AspectRatio(
          //       aspectRatio: 1.8,
          //       child:
          //           NetworkImageWithLoader("https://i.imgur.com/dz0BBom.png"),
          //     ),
          //   ),
          // ),

          const SizedBox(height: defaultPadding * 1.5),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
            child: Text(
              l10n.account,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(height: defaultPadding / 2),
          ProfileMenuListTile(
            text: l10n.account,
            svgSrc: "assets/icons/Profile.svg",
            press: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => const AccountScreen(),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                  },
                  transitionDuration: const Duration(milliseconds: 200),
                  reverseTransitionDuration: const Duration(milliseconds: 200),
                ),
              );
            },
          ),
          // Show "Complete Business Setup" button if tutorial is not completed
          if (AccountTypeManager.isBusiness() && !_tutorialCompleted) ...[
            const SizedBox(height: defaultPadding / 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final result = await Navigator.pushNamed(context, businessSetupTutorialScreenRoute);
                    // Refresh tutorial status after returning from tutorial
                    if (mounted) {
                      _refreshUserData();
                      _loadTutorialStatus();
                    }
                  },
                  icon: const Icon(Icons.business_center),
                  label: Text(l10n.completeBusinessSetup),
                ),
              ),
            ),
            const SizedBox(height: defaultPadding / 2),
          ],
          if (AccountTypeManager.isBusiness()) ...[
            ProfileMenuListTile(
              text: l10n.myOffers,
              svgSrc: "assets/icons/Discount.svg",
              press: () {
                Navigator.pushNamed(context, myOffersScreenRoute);
              },
            ),
            ProfileMenuListTile(
              text: l10n.b2bOffers,
              svgSrc: "assets/icons/Discount.svg",
              press: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const B2BOffersScreen(),
                  ),
                );
              },
            ),
          ],
          ProfileMenuListTile(
            text: AccountTypeManager.isBusiness() ? l10n.visits : l10n.myPlaces,
            svgSrc: "assets/icons/Order.svg",
            press: () {
              Navigator.pushNamed(context, ordersScreenRoute);
            },
          ),
          ProfileMenuListTile(
            text: l10n.myBookings,
            svgSrc: "assets/icons/Order.svg",
            press: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BookingsScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: defaultPadding),
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: defaultPadding, vertical: defaultPadding / 2),
            child: Text(
              l10n.personalization,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          DividerListTileWithTrilingText(
            svgSrc: "assets/icons/Notification.svg",
            title: l10n.notifications,
            trilingText: l10n.off,
            press: () {
              Navigator.pushNamed(context, enableNotificationScreenRoute);
            },
          ),
          DividerListTileWithTrilingText(
            svgSrc: "assets/icons/Language.svg",
            title: l10n.language,
            trilingText: _getCurrentLanguageName(context),
            press: () {
              Navigator.pushNamed(context, selectLanguageScreenRoute).then((_) {
                // Refresh to update language display and location translation if language changed
                setState(() {
                  _translatedCity = null;
                  _translatedCountry = null;
                });
                _translateLocationNames();
              });
            },
          ),
          DividerListTileWithTrilingText(
            svgSrc: "assets/icons/Location.svg",
            title: l10n.location,
            trilingText: _getLocationDisplayName(),
            press: _openLocationPicker,
          ),
          _buildThemeToggleTile(context),
          DividerListTileWithTrilingText(
            svgSrc: "assets/icons/Help.svg",
            title: l10n.profilePrivacyPolicy,
            trilingText: '',
            press: () {
              Navigator.pushNamed(context, termsOfServicesScreenRoute);
            },
          ),
          DividerListTileWithTrilingText(
            svgSrc: "assets/icons/FAQ.svg",
            title: l10n.profileTermsOfService,
            trilingText: '',
            press: () {
              Navigator.pushNamed(context, termsOfServicesScreenRoute);
            },
          ),
          const SizedBox(height: defaultPadding),
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: defaultPadding, vertical: defaultPadding / 2),
            child: Text(
              l10n.helpSupport,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          ProfileMenuListTile(
            text: l10n.getHelp,
            svgSrc: "assets/icons/Help.svg",
            press: () {
              Navigator.pushNamed(context, getHelpScreenRoute);
            },
          ),
          ProfileMenuListTile(
            text: l10n.faq,
            svgSrc: "assets/icons/FAQ.svg",
            press: () {},
            isShowDivider: false,
          ),
          const SizedBox(height: defaultPadding),

          // Log Out
          ListTile(
            onTap: () {},
            minLeadingWidth: 24,
            leading: SvgPicture.asset(
              "assets/icons/Logout.svg",
              height: 24,
              width: 24,
              colorFilter: const ColorFilter.mode(
                errorColor,
                BlendMode.srcIn,
              ),
            ),
            title: Text(
              l10n.logOut,
              style: const TextStyle(color: errorColor, fontSize: 14, height: 1),
            ),
          )
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
