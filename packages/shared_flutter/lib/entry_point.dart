import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:expandly/app/product_context.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:expandly/l10n/app_localizations.dart';

import 'package:expandly/constants.dart';
import 'package:expandly/route/screen_export.dart';
import 'package:expandly/screens/offers/views/my_offers_screen.dart';
import 'package:expandly/utils/account_type_manager.dart';
import 'package:expandly/services/location_service.dart';
import 'package:expandly/components/location_picker.dart';
import 'package:expandly/utils/translation_service.dart';
import 'package:expandly/services/user_service.dart';
import 'package:expandly/services/presence_service.dart';
import 'dart:async';
import 'package:expandly/components/logo.dart';
import 'package:expandly/route/custom_page_route.dart';
import 'package:expandly/services/auth_service.dart';

class EntryPoint extends StatefulWidget {
  const EntryPoint({super.key});

  @override
  State<EntryPoint> createState() => _EntryPointState();

  static _EntryPointState? of(BuildContext context) =>
      context.findAncestorStateOfType<_EntryPointState>();
}

class _EntryPointState extends State<EntryPoint> {
  int _currentIndex = 0;
  LocationData? _currentLocation;
  String? _translatedCity;
  String? _translatedCountry;
  bool _isLoadingLocation = true;
  bool _isHandlingSignedOutState = false;
  final double _scrollOffset = 0.0;
  StreamSubscription<User?>? _authStateSubscription;
  List<Widget>? _cachedPages;

  void setCurrentIndex(int index) {
    if (index != _currentIndex && index >= 0 && index < _pages.length) {
      setState(() => _currentIndex = index);
    }
  }

  List<Widget> get _individualPages => [
        const HomeScreen(),
        const DiscoverScreen(embeddedInShell: true),
        const BookingsScreen(),
        const ProfileScreen(),
      ];

  List<Widget> get _businessPages => [
        const HomeScreen(),
        const BookingsScreen(),
        const MyOffersScreen(),
        const ProfileScreen(),
      ];

  List<Widget> get _pages => _cachedPages ?? [];

  void _configurePages() {
    final isBusiness = ProductContext.isBusinessApp;
    _cachedPages = isBusiness ? _businessPages : _individualPages;
    if (_currentIndex >= _cachedPages!.length) {
      _currentIndex = 0;
    }
  }

  @override
  void initState() {
    super.initState();
    _configurePages();
    _setupAuthListener();
    unawaited(_loadAccountType());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadLocation();
    });
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }

  void _setupAuthListener() {
    _authStateSubscription =
        AuthService.authStateChanges().listen((user) async {
      if (!mounted) return;
      if (user == null) {
        if (_isHandlingSignedOutState) return;
        debugPrint('User authentication state changed - not logged in');
        await _handleUserDeleted();
      } else {
        await _verifyUserExists(user.uid);
      }
    });
  }

  Future<void> _verifyUserExists(String userId) async {
    try {
      final userData = await UserService.getUserData();
      if (userData == null) {
        debugPrint('User $userId not found in Firestore - signing out');
        await _handleUserDeleted();
      }
    } catch (e) {
      debugPrint('Error verifying user exists: $e');
      await _handleUserDeleted();
    }
  }

  Future<void> _handleUserDeleted() async {
    if (_isHandlingSignedOutState) return;
    _isHandlingSignedOutState = true;

    try {
      AccountTypeManager.setAccountType(null);
      PresenceService.dispose();

      if (await AuthService.isLoggedIn()) {
        await AuthService.signOut();
      }

      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.pushNamedAndRemoveUntil(
            context,
            logInScreenRoute,
            (route) => false,
          );
        });
      }
    } catch (e) {
      debugPrint('Error handling user deletion: $e');
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          logInScreenRoute,
          (route) => false,
        );
      }
    } finally {
      _isHandlingSignedOutState = false;
    }
  }

  Future<void> _loadAccountType() async {
    try {
      final session = await AuthService.resolveSession(
        expectedAccountType: ProductContext.expectedAccountType,
      );
      if (!session.isReady) {
        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Navigator.pushNamedAndRemoveUntil(
              context,
              authCheckScreenRoute,
              (route) => false,
            );
          });
        }
        return;
      }

      AccountTypeManager.setAccountType(session.accountType);
      _configurePages();
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint('Error loading account type: $e');
      AccountTypeManager.setAccountType(null);
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          authCheckScreenRoute,
          (route) => false,
        );
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_currentLocation != null) {
      _translatedCity = null;
      _translatedCountry = null;
      _translateLocationNames();
    }
  }

  Future<void> _loadLocation() async {
    setState(() => _isLoadingLocation = true);

    try {
      final location = await LocationService.initializeLocation();
      setState(() {
        _currentLocation = location;
        _translatedCity = null;
        _translatedCountry = null;
      });
      _translateLocationNames();
    } catch (_) {
    } finally {
      setState(() => _isLoadingLocation = false);
    }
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
            setState(() => _currentLocation = location);
            _translateLocationNames();
          },
          showAutoLocateButton: true,
        ),
      ),
    );

    if (result != null) {
      setState(() => _currentLocation = result);
      _translateLocationNames();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isBusiness = ProductContext.isBusinessApp;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color inactiveIconColor =
        isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    SvgPicture svgIcon(String src, {Color? color}) {
      return SvgPicture.asset(
        src,
        height: 24,
        colorFilter: ColorFilter.mode(
          color ?? inactiveIconColor,
          BlendMode.srcIn,
        ),
      );
    }

    final headerOpacity = (_scrollOffset / 100).clamp(0.0, 0.9);
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final isBusinessHome = isBusiness && _currentIndex == 0;
    final isMessagesTab = (isBusiness && _currentIndex == 1) ||
        (!isBusiness && _currentIndex == 2);
    final isOffersTab = isBusiness && _currentIndex == 2;
    final isProfileTab = _currentIndex == 4;
    final appBarBackgroundColor =
        (isBusinessHome || isMessagesTab || isOffersTab || isProfileTab)
            ? (isDark ? backgroundDarkColor : whiteColor)
            : backgroundColor.withValues(alpha: 1.0 - headerOpacity);
    final statusBarDarkIcons =
        ThemeData.estimateBrightnessForColor(appBarBackgroundColor) ==
            Brightness.light;
    final topBarForegroundColor = statusBarDarkIcons
        ? Colors.black.withValues(alpha: 0.88)
        : Colors.white.withValues(alpha: 0.92);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            statusBarDarkIcons ? Brightness.dark : Brightness.light,
        statusBarBrightness:
            statusBarDarkIcons ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: isDark ? backgroundDarkColor : Colors.white,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
      child: AppScaffold(
        appBar: AppTopBar(
          height: 48,
          backgroundColor: appBarBackgroundColor,
          title: const Row(
            children: [
              Expanded(
                child: Logo(),
              ),
            ],
          ),
          actions: [
            if (isOffersTab)
              GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, createOfferScreenRoute)
                        .then((_) {
                  final offerState =
                      context.findAncestorStateOfType<_EntryPointState>();
                }),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: defaultPadding / 2,
                    vertical: defaultPadding / 4,
                  ),
                  child: Icon(
                    Icons.add_circle,
                    size: 28,
                    color: topBarForegroundColor,
                  ),
                ),
              )
            else
              GestureDetector(
                onTap: _openLocationPicker,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: defaultPadding / 2,
                    vertical: defaultPadding / 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 20,
                        color: topBarForegroundColor,
                      ),
                      const SizedBox(width: defaultPadding / 4),
                      if (_isLoadingLocation)
                        const AppSpinner(size: 5)
                      else
                        Text(
                          _translatedCity != null && _translatedCountry != null
                              ? '$_translatedCity, $_translatedCountry'
                              : _currentLocation?.displayName ?? 'Select',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: topBarForegroundColor,
                                  ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(width: defaultPadding / 8),
                      Icon(
                        Icons.arrow_drop_down,
                        size: 16,
                        color: topBarForegroundColor,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.only(top: defaultPadding * 0.375),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? whiteColor
                    : backgroundDarkColor,
                border: Border(
                  top: BorderSide(
                    color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                    width: 1.0,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 2.0, horizontal: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: isBusiness
                        ? _buildBusinessShadcnItems(l10n, svgIcon)
                        : _buildIndividualShadcnItems(l10n, svgIcon),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<BottomNavigationBarItem> _buildIndividualNavItems(
    AppLocalizations l10n,
    SvgPicture Function(String, {Color? color}) svgIcon,
  ) {
    return [
      BottomNavigationBarItem(
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedHome04,
            size: 22,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.grey.shade400
                : Colors.grey.shade600,
          ),
        ),
        activeIcon: const Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedHome04,
              size: 22,
              color: Colors.white),
        ),
        label: l10n.home,
      ),
      BottomNavigationBarItem(
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: svgIcon("assets/icons/Search.svg"),
        ),
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: svgIcon("assets/icons/Search.svg", color: Colors.white),
        ),
        label: l10n.search,
      ),
      BottomNavigationBarItem(
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedNotebook,
              size: 20,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade400
                  : Colors.grey.shade600),
        ),
        activeIcon: const Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedNotebook,
              size: 20,
              color: Colors.white),
        ),
        label: l10n.myBookings,
      ),
      BottomNavigationBarItem(
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedUserCircle,
              size: 20,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade400
                  : Colors.grey.shade600),
        ),
        activeIcon: const Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedUserCircle,
              size: 20,
              color: Colors.white),
        ),
        label: l10n.profile,
      ),
    ];
  }

  List<BottomNavigationBarItem> _buildBusinessNavItems(
    AppLocalizations l10n,
    SvgPicture Function(String, {Color? color}) svgIcon,
  ) {
    return [
      BottomNavigationBarItem(
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedHome04,
              size: 22,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade400.withValues(alpha: 0.3)
                  : Colors.grey.shade600.withValues(alpha: 1)),
        ),
        activeIcon: const Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedHome04,
              size: 22,
              color: Colors.white),
        ),
        label: l10n.home,
      ),
      BottomNavigationBarItem(
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedNotebook,
              size: 22,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade400.withValues(alpha: 0.3)
                  : Colors.grey.shade600.withValues(alpha: 1)),
        ),
        activeIcon: const Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedNotebook,
              size: 22,
              color: Colors.white),
        ),
        label: l10n.myBookings,
      ),
      BottomNavigationBarItem(
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedBriefcase01,
              size: 22,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade400
                  : Colors.grey.shade600),
        ),
        activeIcon: const Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedBriefcase01,
              size: 22,
              color: Colors.white),
        ),
        label: l10n.business,
      ),
      BottomNavigationBarItem(
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedUserCircle,
              size: 22,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade400.withValues(alpha: 0.3)
                  : Colors.grey.shade600.withValues(alpha: 1)),
        ),
        activeIcon: const Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedUserCircle,
              size: 22,
              color: Colors.white),
        ),
        label: l10n.profile,
      ),
    ];
  }

  List<Widget> _buildIndividualShadcnItems(
    AppLocalizations l10n,
    SvgPicture Function(String, {Color? color}) svgIcon,
  ) {
    return [
      _shadcnNavItem(
        index: 0,
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedHome04,
            size: 22,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.grey.shade400
                : Colors.grey.shade600,
          ),
        ),
        activeIcon: const Padding(
          padding: EdgeInsets.only(bottom: 2),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedHome04,
              size: 22,
              color: Colors.white),
        ),
        label: l10n.home,
      ),
      _shadcnNavItem(
        index: 1,
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: svgIcon("assets/icons/Search.svg"),
        ),
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: svgIcon("assets/icons/Search.svg", color: Colors.white),
        ),
        label: l10n.search,
      ),
      _shadcnNavItem(
        index: 2,
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedNotebook,
              size: 20,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade400
                  : Colors.grey.shade600),
        ),
        activeIcon: const Padding(
          padding: EdgeInsets.only(bottom: 2),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedNotebook,
              size: 20,
              color: Colors.white),
        ),
        label: l10n.myBookings,
      ),
      _shadcnNavItem(
        index: 3,
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedUserCircle,
              size: 20,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade400
                  : Colors.grey.shade600),
        ),
        activeIcon: const Padding(
          padding: EdgeInsets.only(bottom: 2),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedUserCircle,
              size: 20,
              color: Colors.white),
        ),
        label: l10n.profile,
      ),
    ];
  }

  List<Widget> _buildBusinessShadcnItems(
    AppLocalizations l10n,
    SvgPicture Function(String, {Color? color}) svgIcon,
  ) {
    return [
      _shadcnNavItem(
        index: 0,
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedHome04,
              size: 20,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade400
                  : Colors.grey.shade600),
        ),
        activeIcon: const Padding(
          padding: EdgeInsets.only(bottom: 2),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedHome04,
              size: 20,
              color: Colors.white),
        ),
        label: l10n.home,
      ),
      _shadcnNavItem(
        index: 1,
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedNotebook,
              size: 20,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade400
                  : Colors.grey.shade600),
        ),
        activeIcon: const Padding(
          padding: EdgeInsets.only(bottom: 2),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedNotebook,
              size: 20,
              color: Colors.white),
        ),
        label: l10n.myBookings,
      ),
      _shadcnNavItem(
        index: 2,
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedBriefcase01,
              size: 20,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade400
                  : Colors.grey.shade600),
        ),
        activeIcon: const Padding(
          padding: EdgeInsets.only(bottom: 2),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedBriefcase01,
              size: 20,
              color: Colors.white),
        ),
        label: l10n.business,
      ),
      _shadcnNavItem(
        index: 3,
        icon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedUserCircle,
              size: 20,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade400
                  : Colors.grey.shade600),
        ),
        activeIcon: const Padding(
          padding: EdgeInsets.only(bottom: 2),
          child: HugeIcon(
              icon: HugeIcons.strokeRoundedUserCircle,
              size: 20,
              color: Colors.white),
        ),
        label: l10n.profile,
      ),
    ];
  }

  Widget _shadcnNavItem({
    required int index,
    required Widget icon,
    required Widget activeIcon,
    required String label,
  }) {
    final bool active = _currentIndex == index;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (index != _currentIndex) setState(() => _currentIndex = index);
        },
        child: SizedBox(
          height: 54,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 2),
                active
                    ? Container(
                        height: 36,
                        width: 36,
                        decoration: const BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 0),
                          child: IconTheme(
                            data: const IconThemeData(color: Colors.white),
                            child: activeIcon,
                          ),
                        ),
                      )
                    : icon,
                const SizedBox(height: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
