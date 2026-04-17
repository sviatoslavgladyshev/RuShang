import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:expandly/components/list_tile/divider_list_tile.dart';
import 'package:expandly/components/network_image_with_loader.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/route/screen_export.dart';
import 'package:expandly/utils/account_type_manager.dart';
import 'package:expandly/services/user_service.dart';
import 'package:expandly/services/business_service.dart';
import 'package:expandly/screens/bookings/views/bookings_screen.dart';
import 'package:expandly/screens/b2b/views/b2b_offers_screen.dart';
import 'package:expandly/services/location_service.dart';
import 'package:expandly/components/location_picker.dart';
import 'package:expandly/utils/translation_service.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/main.dart';
import 'package:expandly/services/auth_service.dart';
import 'account_screen.dart';
import 'package:expandly/components/shadcn_separator.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/route/custom_page_route.dart';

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
  LocationData? _currentLocation;
  String? _translatedCity;
  String? _translatedCountry;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadLocation();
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
      createCustomPageRoute(
        child: LocationPicker(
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
        AppListTile(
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
          trailing: AppSwitch(
            value: isDark,
            onChanged: (value) {
              _toggleTheme();
            },
          ),
        ),
        // ShadSeparator.horizontal(
        //   thickness: 1,
        //   margin: const EdgeInsets.symmetric(horizontal: defaultPadding),
        // ),
      ],
    );
  }

  void _toggleTheme() {
    final myAppState = MyApp.of(context);
    if (myAppState != null) {
      final currentTheme = myAppState.themeMode;
      final newTheme =
          currentTheme == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
      myAppState.setThemeMode(newTheme);
    }
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await UserService.getUserData();
      final isBusiness = userData?['accountType'] == 'business' ||
          AccountTypeManager.isBusiness();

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
        if (isBusiness &&
            businessLogoUrl != null &&
            businessLogoUrl.isNotEmpty) {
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

  Future<void> _handleLogout() async {
    await AuthService.signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      logInScreenRoute,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isBusiness = _userData?['accountType'] == 'business' ||
        AccountTypeManager.isBusiness();
    // For business accounts, use businessName; for individual, use firstName
    final displayName = isBusiness
        ? (_userData?['businessName'] as String? ?? l10n.businessAccount)
        : (_userData?['firstName'] as String? ?? 'User');
    final email = _userData?['email'] as String? ?? 'user@example.com';
    final profileImageUrl = _userData?['profileImageUrl'] as String? ?? '';

    return AppScaffold(
      useSafeArea: false,
      body: _isLoading
          ? const Center(child: AppSpinner())
          : Column(
              children: [
                // Add space between header and content
                const SizedBox(height: tabHeaderContentGap),
                // Profile content
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        ProfileCard(
                          name: displayName,
                          email: email,
                          imageSrc: profileImageUrl,
                          proLableText: isBusiness ? l10n.business : "",
                          isPro: isBusiness,
                          isShowHi: false,
                          press: () async {
                            if (isBusiness) {
                              final result = await Navigator.push(
                                context,
                                createCustomPageRoute(
                                    child: const AccountScreen()),
                              );
                              if (result == true) {
                                _refreshUserData();
                              }
                            } else {
                              final result = await Navigator.pushNamed(
                                  context, userInfoScreenRoute);
                              // Refresh user data after returning from user info screen
                              if (result == true) {
                                _refreshUserData();
                              }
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

                        const SizedBox(height: defaultPadding),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: defaultPadding,
                              vertical: defaultPadding / 2),
                          child: Text(
                            l10n.settings,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        DividerListTileWithTrilingText(
                          svgSrc: "assets/icons/Notification.svg",
                          title: l10n.notifications,
                          trilingText: l10n.off,
                          press: () {
                            Navigator.pushNamed(
                                context, enableNotificationScreenRoute);
                          },
                          isShowArrow: false,
                        ),
                        DividerListTileWithTrilingText(
                          svgSrc: "assets/icons/Language.svg",
                          title: l10n.language,
                          trilingText: _getCurrentLanguageName(context),
                          press: () {
                            Navigator.pushNamed(
                                    context, selectLanguageScreenRoute)
                                .then((_) {
                              // Refresh to update language display and location translation if language changed
                              setState(() {
                                _translatedCity = null;
                                _translatedCountry = null;
                              });
                              _translateLocationNames();
                            });
                          },
                          isShowArrow: false,
                        ),
                        DividerListTileWithTrilingText(
                          svgSrc: "assets/icons/Location.svg",
                          title: l10n.location,
                          trilingText: _getLocationDisplayName(),
                          press: _openLocationPicker,
                          isShowArrow: false,
                        ),
                        _buildThemeToggleTile(context),
                        DividerListTileWithTrilingText(
                          svgSrc: "assets/icons/Help.svg",
                          title: l10n.profilePrivacyPolicy,
                          trilingText: '',
                          press: () {
                            Navigator.pushNamed(
                                context, termsOfServicesScreenRoute);
                          },
                          isShowArrow: false,
                        ),
                        DividerListTileWithTrilingText(
                          svgSrc: "assets/icons/FAQ.svg",
                          title: l10n.profileTermsOfService,
                          trilingText: '',
                          press: () {
                            Navigator.pushNamed(
                                context, termsOfServicesScreenRoute);
                          },
                          isShowArrow: false,
                        ),
                        const SizedBox(height: defaultPadding),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: defaultPadding,
                              vertical: defaultPadding / 2),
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
                          isShowDivider: false,
                        ),
                        ProfileMenuListTile(
                          text: l10n.faq,
                          svgSrc: "assets/icons/FAQ.svg",
                          press: () {
                            Navigator.pushNamed(context, getHelpScreenRoute);
                          },
                          isShowDivider: false,
                        ),
                        ProfileMenuListTile(
                          text: l10n.logOut,
                          svgSrc: "assets/icons/Logout.svg",
                          press: _handleLogout,
                          isShowDivider: false,
                        ),
                        const SizedBox(height: defaultPadding),

                        // (Log out moved into Account screen for business users)
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
