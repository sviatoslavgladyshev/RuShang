import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:expandly/l10n/app_localizations.dart';

import 'package:expandly/constants.dart';
import 'package:expandly/route/screen_export.dart';
import 'package:expandly/screens/messages/views/conversations_screen.dart';
import 'package:expandly/screens/offers/views/my_offers_screen.dart';
import 'package:expandly/screens/bookings/views/bookings_screen.dart';
import 'package:expandly/utils/account_type_manager.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/services/location_service.dart';
import 'package:expandly/components/location_picker.dart';
import 'package:expandly/utils/translation_service.dart';
import 'package:expandly/services/user_service.dart';
import 'dart:async';
import 'package:expandly/components/logo.dart';
import 'package:expandly/route/custom_page_route.dart';
import 'package:expandly/services/auth_service.dart';
import 'package:expandly/services/chat_service.dart';
import 'package:expandly/services/user_service.dart';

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
  double _scrollOffset = 0.0;
  StreamSubscription<bool>? _authStateSubscription;
  StreamSubscription<int>? _unreadMessagesSubscription;
  List<Widget>? _cachedPages;
  bool? _cachedIsBusiness;
  int _unreadMessagesCount = 0;

  void setCurrentIndex(int index) {
    if (index != _currentIndex && index >= 0 && index < _pages.length) {
      setState(() => _currentIndex = index);
    }
  }

  List<Widget> get _individualPages => [
    const HomeScreen(),
    const DiscoverScreen(),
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

  @override
  void initState() {
    super.initState();
    // TODO: Remove after development - force business mode for testing
    AccountTypeManager.setAccountType('business');
    _cachedIsBusiness = true;
    _cachedPages = _businessPages;
    // TODO: Re-enable auth after development
    // _setupAuthListener();
    // Load device/location info so the home screen doesn't stay in loading state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadLocation();
    });
  }

  Future<void> _fetchInitialUnreadCount(
    String userId,
    String field,
    String unreadField,
  ) async {
    try {
      final isBusiness = AccountTypeManager.isBusiness();
      final count = await ChatService.getUnreadCount(
        type: isBusiness ? 'business' : 'user',
      );
      int totalUnread = count;

      if (totalUnread == 0) {
        totalUnread = _getSampleChatsUnreadCount(isBusiness);
      }

      if (mounted) {
        setState(() {
          _unreadMessagesCount = totalUnread;
        });
      }
    } catch (e) {
      print('❌ Error fetching initial unread count: $e');
    }
  }

  int _getSampleChatsUnreadCount(bool isBusiness) {
    final sampleChats = [
      {
        'unreadByBusiness': isBusiness ? 2 : 0,
        'unreadByUser': isBusiness ? 0 : 1,
      },
      {'unreadByBusiness': 0, 'unreadByUser': 0},
      {'unreadByBusiness': isBusiness ? 1 : 0, 'unreadByUser': 0},
      {'unreadByBusiness': 0, 'unreadByUser': 0},
      {'unreadByBusiness': 0, 'unreadByUser': 0},
    ];

    final unreadField = isBusiness ? 'unreadByBusiness' : 'unreadByUser';
    int total = 0;
    for (var chat in sampleChats) {
      total += chat[unreadField] ?? 0;
    }
    return total;
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    _unreadMessagesSubscription?.cancel();
    super.dispose();
  }

  void _setupAuthListener() {
    // Poll local AuthService for token presence (JWT-based auth)
    _authStateSubscription = Stream.periodic(const Duration(seconds: 5))
        .asyncMap((_) => AuthService.isLoggedIn())
        .listen((loggedIn) async {
          if (!mounted) return;
          if (!loggedIn) {
            print('⚠️ User authentication state changed - not logged in');
            await _handleUserDeleted();
          } else {
            final userId = await AuthService.currentUserId();
            if (userId != null) {
              await _verifyUserExists(userId);
            }
          }
        });
  }

  Future<void> _verifyUserExists(String userId) async {
    try {
      final userData = await UserService.getUserData();
      if (userData == null) {
        print('⚠️ User $userId not found in Firestore - signing out');
        await _handleUserDeleted();
      } else {
        _setupUnreadMessagesListener();
      }
    } catch (e) {
      print('Error verifying user exists: $e');
      await _handleUserDeleted();
    }
  }

  void _setupUnreadMessagesListener() {
    _unreadMessagesSubscription?.cancel();

    final isBusiness = AccountTypeManager.isBusiness();
    _unreadMessagesSubscription = Stream.periodic(const Duration(seconds: 5))
        .asyncMap(
          (_) => ChatService.getUnreadCount(
            type: isBusiness ? 'business' : 'user',
          ),
        )
        .listen(
          (totalUnread) {
            if (mounted) setState(() => _unreadMessagesCount = totalUnread);
          },
          onError: (error) {
            print('❌ Error in unread messages listener: $error');
          },
        );
  }

  Future<void> _handleUserDeleted() async {
    // TODO: Re-enable after development
    print('🔧 [DEV] _handleUserDeleted called but disabled for development');
    return;
    /*
    try {
      AccountTypeManager.setAccountType(null);
      
      await AuthService.signOut();
      
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.pushNamedAndRemoveUntil(
            context,
            onbordingScreenRoute,
            (route) => false,
          );
        });
      }
    } catch (e) {
      print('Error handling user deletion: $e');
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          onbordingScreenRoute,
          (route) => false,
        );
      }
    }
    */
  }

  Future<void> _loadAccountType() async {
    try {
      final userId = await AuthService.currentUserId();
      if (userId == null) {
        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Navigator.pushNamedAndRemoveUntil(
              context,
              onbordingScreenRoute,
              (route) => false,
            );
          });
        }
        return;
      }

      final userData = await UserService.getUserData();
      if (userData == null) {
        print('⚠️ User $userId not found on backend - signing out');
        AccountTypeManager.setAccountType(null);
        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Navigator.pushNamedAndRemoveUntil(
              context,
              onbordingScreenRoute,
              (route) => false,
            );
          });
        }
        return;
      }

      final accountType = userData['accountType'] as String?;
      if (accountType != null) {
        final wasBusiness = AccountTypeManager.isBusiness();
        AccountTypeManager.setAccountType(accountType);
        final isNowBusiness = AccountTypeManager.isBusiness();
        _setupUnreadMessagesListener();
        if (wasBusiness != isNowBusiness) {
          _cachedPages = null; // Clear cache to force recreation
          if (mounted) {
            setState(() {});
          }
        }
      }
    } catch (e) {
      print('Error loading account type: $e');
      final userId = await AuthService.currentUserId();
      if (userId == null ||
          e.toString().contains('permission-denied') ||
          e.toString().contains('not-found')) {
        AccountTypeManager.setAccountType(null);
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            onbordingScreenRoute,
            (route) => false,
          );
        }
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
    final isBusiness = AccountTypeManager.isBusiness();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color inactiveIconColor = isDark
        ? Colors.grey.shade400
        : Colors.grey.shade600;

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
    final isMessagesTab =
        (isBusiness && _currentIndex == 1) ||
        (!isBusiness && _currentIndex == 2);
    final isOffersTab = isBusiness && _currentIndex == 2;
    final isProfileTab = _currentIndex == 4;
    final appBarBackgroundColor =
        (isBusinessHome || isMessagesTab || isOffersTab || isProfileTab)
        ? (isDark ? backgroundDarkColor : whiteColor)
        : backgroundColor.withOpacity(1.0 - headerOpacity);
    final screenWidth = MediaQuery.of(context).size.width;
    final topBarHeight = (screenWidth * 0.13).clamp(46.0, 56.0);
    final locationIconSize = (screenWidth * 0.055).clamp(18.0, 22.0);
    final addIconSize = (screenWidth * 0.072).clamp(24.0, 30.0);
    final locationTextSize = (screenWidth * 0.032).clamp(11.0, 13.0);
    final dropdownIconSize = (screenWidth * 0.042).clamp(14.0, 18.0);
    final actionVerticalPadding = (screenWidth * 0.01).clamp(3.0, 6.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: isDark ? Colors.white : Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.dark : Brightness.light,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: isDark ? backgroundDarkColor : Colors.white,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: AppScaffold(
        appBar: AppTopBar(
          height: topBarHeight,
          backgroundColor: appBarBackgroundColor,
          title: Row(children: [Expanded(child: Logo())]),
          actions: [
            if (isOffersTab)
              GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, createOfferScreenRoute).then((
                      _,
                    ) {
                      final offerState = context
                          .findAncestorStateOfType<_EntryPointState>();
                    }),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: defaultPadding / 2,
                    vertical: actionVerticalPadding,
                  ),
                  child: Icon(
                    Icons.add_circle,
                    size: addIconSize,
                    color: Colors.black,
                  ),
                ),
              )
            else
              GestureDetector(
                onTap: _openLocationPicker,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: defaultPadding / 2,
                    vertical: actionVerticalPadding,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on,
                        size: locationIconSize,
                        color: Colors.black,
                      ),
                      const SizedBox(width: defaultPadding / 4),
                      if (_isLoadingLocation)
                        const AppSpinner(size: 5)
                      else
                        Text(
                          _translatedCity != null && _translatedCountry != null
                              ? '$_translatedCity, $_translatedCountry'
                              : _currentLocation?.displayName ?? 'Select',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: locationTextSize,
                                fontWeight: FontWeight.w500,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(width: defaultPadding / 8),
                      Icon(
                        Icons.arrow_drop_down,
                        size: dropdownIconSize,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        body: IndexedStack(index: _currentIndex, children: _pages),
        bottomNavigationBar: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.only(top: defaultPadding / 2),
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
                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 2.0,
                    horizontal: 8.0,
                  ),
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
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedHome04,
            size: 22,
            color: Colors.white,
          ),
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
                : Colors.grey.shade600,
          ),
        ),
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedNotebook,
            size: 20,
            color: Colors.white,
          ),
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
                : Colors.grey.shade600,
          ),
        ),
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedUserCircle,
            size: 20,
            color: Colors.white,
          ),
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
                ? Colors.grey.shade400.withOpacity(0.3)
                : Colors.grey.shade600.withOpacity(1),
          ),
        ),
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedHome04,
            size: 22,
            color: Colors.white,
          ),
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
                ? Colors.grey.shade400.withOpacity(0.3)
                : Colors.grey.shade600.withOpacity(1),
          ),
        ),
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedNotebook,
            size: 22,
            color: Colors.white,
          ),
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
                : Colors.grey.shade600,
          ),
        ),
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedBriefcase01,
            size: 22,
            color: Colors.white,
          ),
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
                ? Colors.grey.shade400.withOpacity(0.3)
                : Colors.grey.shade600.withOpacity(1),
          ),
        ),
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedUserCircle,
            size: 22,
            color: Colors.white,
          ),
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
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedHome04,
            size: 22,
            color: Colors.white,
          ),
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
                : Colors.grey.shade600,
          ),
        ),
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedNotebook,
            size: 20,
            color: Colors.white,
          ),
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
                : Colors.grey.shade600,
          ),
        ),
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedUserCircle,
            size: 20,
            color: Colors.white,
          ),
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
                : Colors.grey.shade600,
          ),
        ),
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedHome04,
            size: 20,
            color: Colors.white,
          ),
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
                : Colors.grey.shade600,
          ),
        ),
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedNotebook,
            size: 20,
            color: Colors.white,
          ),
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
                : Colors.grey.shade600,
          ),
        ),
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedBriefcase01,
            size: 20,
            color: Colors.white,
          ),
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
                : Colors.grey.shade600,
          ),
        ),
        activeIcon: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedUserCircle,
            size: 20,
            color: Colors.white,
          ),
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
    final isDarkLocal = Theme.of(context).brightness == Brightness.dark;
    final grayInactive = isDarkLocal
        ? Colors.grey.shade400
        : Colors.grey.shade600;
    final textColor = active ? Colors.black : grayInactive;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (index != _currentIndex) setState(() => _currentIndex = index);
        },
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
    );
  }
}
