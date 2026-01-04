import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/constants.dart';
import 'package:shop/route/screen_export.dart';
import 'package:shop/screens/messages/views/conversations_screen.dart';
import 'package:shop/screens/offers/views/my_offers_screen.dart';
import 'package:shop/screens/bookings/views/bookings_screen.dart';
import 'package:shop/utils/account_type_manager.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/services/location_service.dart';
import 'package:shop/components/location_picker.dart';
import 'package:shop/utils/translation_service.dart';
import 'package:shop/services/user_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

class EntryPoint extends StatefulWidget {
  const EntryPoint({super.key});

  @override
  State<EntryPoint> createState() => _EntryPointState();
}

class _EntryPointState extends State<EntryPoint> {
  int _currentIndex = 0;
  LocationData? _currentLocation;
  String? _translatedCity;
  String? _translatedCountry;
  bool _isLoadingLocation = true;
  double _scrollOffset = 0.0;
  StreamSubscription<User?>? _authStateSubscription;
  List<Widget>? _cachedPages;
  bool? _cachedIsBusiness;

  // Pages for individual users: Home, Search, Messages, Bookings, Profile
  List<Widget> get _individualPages => [
    const HomeScreen(),
    const DiscoverScreen(),
    const ConversationsScreen(),
    const BookingsScreen(),
    const ProfileScreen(),
  ];

  // Pages for business users: Home, Messages, [placeholder for FAB], Offers, Profile
  List<Widget> get _businessPages => [
    const HomeScreen(),
    const ConversationsScreen(),
    const SizedBox(), // Placeholder for FAB
    const MyOffersScreen(),
    const ProfileScreen(),
  ];

  List<Widget> get _pages => _cachedPages ?? [];

  @override
  void initState() {
    super.initState();
    // Initialize pages cache
    _cachedIsBusiness = AccountTypeManager.isBusiness();
    _cachedPages = _cachedIsBusiness! ? _businessPages : _individualPages;
    _setupAuthListener();
    _loadLocation();
    _loadAccountType();
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }

  void _setupAuthListener() {
    // Listen for auth state changes (including user deletion)
    _authStateSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (!mounted) return;
      
      if (user == null) {
        // User was deleted or signed out
        print('⚠️ User authentication state changed - user is null');
        _handleUserDeleted();
      } else {
        // Verify user still exists in Firestore
        _verifyUserExists(user.uid);
      }
    });
  }

  Future<void> _verifyUserExists(String userId) async {
    try {
      // First check: Verify user is authenticated in Firebase Auth
      final authUser = FirebaseAuth.instance.currentUser;
      if (authUser == null || authUser.uid != userId) {
        // User is not authenticated in Firebase Auth - sign them out
        print('⚠️ User $userId not authenticated in Firebase Auth - signing out');
        await _handleUserDeleted();
        return;
      }
      
      // Second check: Verify user exists in Firestore
      final userData = await UserService.getUserData();
      if (userData == null) {
        // User doesn't exist in Firestore - sign them out
        print('⚠️ User $userId not found in Firestore - signing out');
        await _handleUserDeleted();
      }
    } catch (e) {
      print('Error verifying user exists: $e');
      // If we can't verify, sign out to be safe
      await _handleUserDeleted();
    }
  }

  Future<void> _handleUserDeleted() async {
    try {
      // Clear local state
      AccountTypeManager.setAccountType(null);
      
      // Sign out from Firebase Auth
      await FirebaseAuth.instance.signOut();
      
      if (mounted) {
        // Navigate to onboarding
        Navigator.pushNamedAndRemoveUntil(
          context,
          onbordingScreenRoute,
          (route) => false,
        );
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
  }

  Future<void> _loadAccountType() async {
    try {
      // First check: Verify user is authenticated in Firebase Auth
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        // User is not authenticated in Firebase Auth - navigate to login
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            onbordingScreenRoute,
            (route) => false,
          );
        }
        return;
      }

      // Second check: Verify user exists in Firestore
      final userData = await UserService.getUserData();
      if (userData == null) {
        // User doesn't exist in Firestore - sign out
        print('⚠️ User ${user.uid} not found in Firestore - signing out');
        await FirebaseAuth.instance.signOut();
        AccountTypeManager.setAccountType(null);
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            onbordingScreenRoute,
            (route) => false,
          );
        }
        return;
      }

      final accountType = userData['accountType'] as String?;
      if (accountType != null) {
        AccountTypeManager.setAccountType(accountType);
        
        // Check if business account needs to complete setup tutorial
        if (accountType == 'business') {
          final tutorialCompleted = userData['tutorialCompleted'] as bool? ?? false;
          // If business account hasn't completed tutorial, redirect to tutorial
          if (!tutorialCompleted) {
            if (mounted) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                businessSetupTutorialScreenRoute,
                (route) => false,
              );
              return;
            }
          }
        }
        
        final wasBusiness = AccountTypeManager.isBusiness();
        final isNowBusiness = AccountTypeManager.isBusiness();
        // Only rebuild if account type actually changed
        if (wasBusiness != isNowBusiness) {
          _cachedPages = null; // Clear cache to force recreation
          if (mounted) {
            setState(() {});
          }
        }
      }
    } catch (e) {
      print('Error loading account type: $e');
      // If error, verify user still exists
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || e.toString().contains('permission-denied') || e.toString().contains('not-found')) {
        // User was deleted or doesn't have permission
        await FirebaseAuth.instance.signOut();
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
      // Try to get saved location first, then initialize if not available
      final savedLocation = await LocationService.getSavedLocation();
      final location = savedLocation ?? await LocationService.initializeLocation();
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
      MaterialPageRoute(
        builder: (context) => LocationPicker(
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

    SvgPicture svgIcon(String src, {Color? color}) {
      return SvgPicture.asset(
        src,
        height: 24,
        colorFilter: ColorFilter.mode(
          color ??
              Theme.of(context).iconTheme.color!.withOpacity(
                  Theme.of(context).brightness == Brightness.dark ? 0.3 : 1),
          BlendMode.srcIn,
        ),
      );
    }

    final headerOpacity = (_scrollOffset / 100).clamp(0.0, 0.9);
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: backgroundColor.withOpacity(1.0 - headerOpacity),
        leading: const SizedBox(),
        leadingWidth: 0,
        centerTitle: false,
        toolbarHeight: 48,
        title: Row(
          children: [
            Expanded(
              child: isBusiness
                  ? Text(
                      l10n.myBusiness,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.6),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: defaultPadding),
                        Text(
                          l10n.appName,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
        actions: [
          InkWell(
            onTap: _openLocationPicker,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: defaultPadding / 2,
                vertical: defaultPadding / 4,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on, size: 20, color: primaryColor),
                  const SizedBox(width: defaultPadding / 4),
                  if (_isLoadingLocation)
                    const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Text(
                      _translatedCity != null && _translatedCountry != null
                          ? '$_translatedCity, $_translatedCountry'
                          : _currentLocation?.displayName ?? 'Select',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(width: defaultPadding / 8),
                  Icon(
                    Icons.arrow_drop_down,
                    size: 16,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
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
            padding: const EdgeInsets.only(top: defaultPadding / 2),
            color: Theme.of(context).brightness == Brightness.light
                ? whiteColor
                : backgroundDarkColor,
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                // For business users, index 2 is the FAB placeholder - skip it
                if (isBusiness && index == 2) return;
                if (index != _currentIndex) {
                  final wasOnProfile = _currentIndex == 4;
                  final goingToProfile = index == 4;
                  setState(() => _currentIndex = index);
                  // Reload location when switching to/from profile tab to reflect any changes
                  if (goingToProfile || (wasOnProfile && index != 4)) {
                    _loadLocation();
                  }
                }
              },
              backgroundColor: Theme.of(context).brightness == Brightness.light
                  ? whiteColor
                  : backgroundDarkColor,
              type: BottomNavigationBarType.fixed,
              selectedFontSize: 12,
              selectedItemColor: primaryColor,
              unselectedItemColor: Colors.transparent,
              items: isBusiness
                  ? _buildBusinessNavItems(l10n, svgIcon)
                  : _buildIndividualNavItems(l10n, svgIcon),
            ),
          ),
          // FAB for business users
          if (isBusiness)
            Positioned(
              left: MediaQuery.of(context).size.width / 2 - 28,
              top: 0,
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, businessPublishScreenRoute),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.3),
                        blurRadius: defaultBorderRadious,
                        offset: const Offset(0, defaultPadding / 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.add, color: whiteColor, size: 32),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Navigation items for individual users
  List<BottomNavigationBarItem> _buildIndividualNavItems(
    AppLocalizations l10n,
    SvgPicture Function(String, {Color? color}) svgIcon,
  ) {
    return [
      BottomNavigationBarItem(
        icon: Icon(
          Icons.home_outlined,
          color: Theme.of(context).iconTheme.color?.withOpacity(
              Theme.of(context).brightness == Brightness.dark ? 0.3 : 1),
        ),
        activeIcon: const Icon(Icons.home, color: primaryColor),
        label: l10n.home,
      ),
      BottomNavigationBarItem(
        icon: svgIcon("assets/icons/Search.svg"),
        activeIcon: svgIcon("assets/icons/Search.svg", color: primaryColor),
        label: l10n.search,
      ),
      BottomNavigationBarItem(
        icon: svgIcon("assets/icons/Chat.svg"),
        activeIcon: svgIcon("assets/icons/Chat.svg", color: primaryColor),
        label: l10n.messages,
      ),
      BottomNavigationBarItem(
        icon: Icon(
          Icons.calendar_today_outlined,
          color: Theme.of(context).iconTheme.color?.withOpacity(
              Theme.of(context).brightness == Brightness.dark ? 0.3 : 1),
        ),
        activeIcon: const Icon(Icons.calendar_today_outlined, color: primaryColor),
        label: l10n.myBookings,
      ),
      BottomNavigationBarItem(
        icon: svgIcon("assets/icons/Profile.svg"),
        activeIcon: svgIcon("assets/icons/Profile.svg", color: primaryColor),
        label: l10n.profile,
      ),
    ];
  }

  /// Navigation items for business users
  List<BottomNavigationBarItem> _buildBusinessNavItems(
    AppLocalizations l10n,
    SvgPicture Function(String, {Color? color}) svgIcon,
  ) {
    return [
      BottomNavigationBarItem(
        icon: Icon(
          Icons.home_outlined,
          color: Theme.of(context).iconTheme.color?.withOpacity(
              Theme.of(context).brightness == Brightness.dark ? 0.3 : 1),
        ),
        activeIcon: const Icon(Icons.home, color: primaryColor),
        label: l10n.home,
      ),
      BottomNavigationBarItem(
        icon: svgIcon("assets/icons/Chat.svg"),
        activeIcon: svgIcon("assets/icons/Chat.svg", color: primaryColor),
        label: l10n.messages,
      ),
      // Empty item for the FAB placeholder
      const BottomNavigationBarItem(
        icon: SizedBox(width: 24, height: 24),
        label: '',
      ),
      BottomNavigationBarItem(
        icon: svgIcon("assets/icons/Product.svg"),
        activeIcon: svgIcon("assets/icons/Product.svg", color: primaryColor),
        label: l10n.services,
      ),
      BottomNavigationBarItem(
        icon: svgIcon("assets/icons/Profile.svg"),
        activeIcon: svgIcon("assets/icons/Profile.svg", color: primaryColor),
        label: l10n.profile,
      ),
    ];
  }
}
