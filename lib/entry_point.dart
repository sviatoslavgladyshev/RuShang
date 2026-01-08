import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'package:shop/components/logo.dart';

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
  StreamSubscription<User?>? _authStateSubscription;
  StreamSubscription<QuerySnapshot>? _unreadMessagesSubscription;
  List<Widget>? _cachedPages;
  bool? _cachedIsBusiness;
  int _unreadMessagesCount = 0;

  void setCurrentIndex(int index) {
    if (index != _currentIndex && index >= 0 && index < _pages.length) {
      final isBusiness = AccountTypeManager.isBusiness();
      if (isBusiness && index == 2) return;
      setState(() => _currentIndex = index);
    }
  }

  List<Widget> get _individualPages => [
    const HomeScreen(),
    const DiscoverScreen(),
    const ConversationsScreen(),
    const BookingsScreen(),
    const ProfileScreen(),
  ];

  List<Widget> get _businessPages => [
    const HomeScreen(),
    const ConversationsScreen(),
    const SizedBox(),
    const MyOffersScreen(),
    const ProfileScreen(),
  ];

  List<Widget> get _pages => _cachedPages ?? [];

  @override
  void initState() {
    super.initState();
    _cachedIsBusiness = AccountTypeManager.isBusiness();
    _cachedPages = _cachedIsBusiness! ? _businessPages : _individualPages;
    _setupAuthListener();
    _loadLocation();
    _loadAccountType();
    _setupUnreadMessagesListener();
  }

  void _setupUnreadMessagesListener() {
    _unreadMessagesSubscription?.cancel();
    _unreadMessagesSubscription = null;

    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      print('⚠️ Cannot setup unread messages listener: user is null');
      return;
    }

    final isBusiness = AccountTypeManager.isBusiness();
    final field = isBusiness ? 'businessOwnerId' : 'userId';
    final unreadField = isBusiness ? 'unreadByBusiness' : 'unreadByUser';

    print('📬 Setting up unread messages listener for user: $userId (isBusiness: $isBusiness, field: $field, unreadField: $unreadField)');

    _fetchInitialUnreadCount(userId, field, unreadField);

    _unreadMessagesSubscription = FirebaseFirestore.instance
        .collection('chats')
        .where(field, isEqualTo: userId)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .listen((snapshot) {
      int totalUnread = 0;
      print('📬 Snapshot received: ${snapshot.docs.length} chats');
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final unread = data[unreadField] as int? ?? 0;
        print('📬 Chat ${doc.id}: $unreadField = $unread');
        totalUnread += unread;
      }
      
      if (snapshot.docs.isEmpty) {
        totalUnread = _getSampleChatsUnreadCount(isBusiness);
        print('📬 No real chats found, using sample chats unread count: $totalUnread');
      }
      
      print('📬 Total unread messages count: $totalUnread');
      if (mounted) {
        setState(() {
          _unreadMessagesCount = totalUnread;
          print('📬 Updated _unreadMessagesCount to: $_unreadMessagesCount');
        });
      }
    }, onError: (error) {
      print('❌ Error in unread messages listener: $error');
    });
  }

  Future<void> _fetchInitialUnreadCount(String userId, String field, String unreadField) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('chats')
          .where(field, isEqualTo: userId)
          .where('isActive', isEqualTo: true)
          .get();
      
      int totalUnread = 0;
      print('📬 Initial fetch: ${snapshot.docs.length} chats');
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final unread = data[unreadField] as int? ?? 0;
        print('📬 Chat ${doc.id}: $unreadField = $unread');
        totalUnread += unread;
      }
      
      if (snapshot.docs.isEmpty) {
        final isBusiness = AccountTypeManager.isBusiness();
        totalUnread = _getSampleChatsUnreadCount(isBusiness);
        print('📬 No real chats found, using sample chats unread count: $totalUnread');
      }
      
      print('📬 Initial unread count: $totalUnread');
      if (mounted) {
        setState(() {
          _unreadMessagesCount = totalUnread;
          print('📬 Set initial _unreadMessagesCount to: $_unreadMessagesCount');
        });
      }
    } catch (e) {
      print('❌ Error fetching initial unread count: $e');
    }
  }

  int _getSampleChatsUnreadCount(bool isBusiness) {
    final sampleChats = [
      {'unreadByBusiness': isBusiness ? 2 : 0, 'unreadByUser': isBusiness ? 0 : 1},
      {'unreadByBusiness': 0, 'unreadByUser': 0},
      {'unreadByBusiness': isBusiness ? 1 : 0, 'unreadByUser': 0},
      {'unreadByBusiness': 0, 'unreadByUser': 0},
      {'unreadByBusiness': 0, 'unreadByUser': 0},
    ];
    
    final unreadField = isBusiness ? 'unreadByBusiness' : 'unreadByUser';
    int total = 0;
    for (var chat in sampleChats) {
      total += chat[unreadField] as int? ?? 0;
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
    _authStateSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (!mounted) return;
      
      if (user == null) {
        print('⚠️ User authentication state changed - user is null');
        _handleUserDeleted();
      } else {
        _verifyUserExists(user.uid);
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

  Future<void> _handleUserDeleted() async {
    try {
      AccountTypeManager.setAccountType(null);
      
      await FirebaseAuth.instance.signOut();
      
      if (mounted) {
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
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            onbordingScreenRoute,
            (route) => false,
          );
        }
        return;
      }

      final userData = await UserService.getUserData();
      if (userData == null) {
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
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || e.toString().contains('permission-denied') || e.toString().contains('not-found')) {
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBusinessHome = isBusiness && _currentIndex == 0;
    final isMessagesTab = (isBusiness && _currentIndex == 1) || (!isBusiness && _currentIndex == 2);
    final isOffersTab = isBusiness && _currentIndex == 3;
    final isProfileTab = _currentIndex == 4;
    final appBarBackgroundColor = (isBusinessHome || isMessagesTab || isOffersTab || isProfileTab)
        ? (isDark ? backgroundDarkColor : whiteColor)
        : backgroundColor.withOpacity(1.0 - headerOpacity);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: isDark ? Colors.white : Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.dark : Brightness.light,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: isDark ? backgroundDarkColor : Colors.white,
        systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: Container(
          decoration: BoxDecoration(
            color: appBarBackgroundColor,
            border: Border(
              bottom: BorderSide(
                color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                width: 0.5,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: isDark ? Colors.white : Colors.transparent,
              statusBarIconBrightness: isDark ? Brightness.dark : Brightness.light,
              statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
              systemNavigationBarColor: isDark ? backgroundDarkColor : Colors.white,
              systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
            ),
            leading: const SizedBox(),
            leadingWidth: 0,
            centerTitle: false,
            toolbarHeight: 48,
            title: Row(
              children: [
                Expanded(
                child: Logo(),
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
        ),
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
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? whiteColor
                  : backgroundDarkColor,
              border: Border(
                top: BorderSide(
                  color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                  width: 0.5,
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
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                if (isBusiness && index == 2) return;
                if (index != _currentIndex) {
                  setState(() => _currentIndex = index);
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
          if (isBusiness)
            Positioned(
              left: MediaQuery.of(context).size.width / 2 - 20,
              top: defaultPadding / 2 + 4, // Align with tab bar icons
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, businessPublishScreenRoute),
                child: Container(
                  width: 40,
                  height: 40,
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
                  child: const Icon(Icons.add, color: whiteColor, size: 24),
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
        icon: SizedBox(
          width: 24,
          height: 24,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              svgIcon("assets/icons/Chat.svg"),
              if (_unreadMessagesCount > 0)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    padding: _unreadMessagesCount > 9 
                        ? const EdgeInsets.symmetric(horizontal: 4, vertical: 2)
                        : const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Center(
                      child: Text(
                        _unreadMessagesCount > 99 ? '99+' : '$_unreadMessagesCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        activeIcon: SizedBox(
          width: 24,
          height: 24,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              svgIcon("assets/icons/Chat.svg", color: primaryColor),
              if (_unreadMessagesCount > 0)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    padding: _unreadMessagesCount > 9 
                        ? const EdgeInsets.symmetric(horizontal: 4, vertical: 2)
                        : const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Center(
                      child: Text(
                        _unreadMessagesCount > 99 ? '99+' : '$_unreadMessagesCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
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
        icon: SizedBox(
          width: 24,
          height: 24,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              svgIcon("assets/icons/Chat.svg"),
              if (_unreadMessagesCount > 0)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    padding: _unreadMessagesCount > 9 
                        ? const EdgeInsets.symmetric(horizontal: 4, vertical: 2)
                        : const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Center(
                      child: Text(
                        _unreadMessagesCount > 99 ? '99+' : '$_unreadMessagesCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        activeIcon: SizedBox(
          width: 24,
          height: 24,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              svgIcon("assets/icons/Chat.svg", color: primaryColor),
              if (_unreadMessagesCount > 0)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    padding: _unreadMessagesCount > 9 
                        ? const EdgeInsets.symmetric(horizontal: 4, vertical: 2)
                        : const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Center(
                      child: Text(
                        _unreadMessagesCount > 99 ? '99+' : '$_unreadMessagesCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        label: l10n.messages,
      ),
      const BottomNavigationBarItem(
        icon: SizedBox(width: 24, height: 24),
        label: '',
      ),
      BottomNavigationBarItem(
        icon: svgIcon("assets/icons/Discount.svg"),
        activeIcon: svgIcon("assets/icons/Discount.svg", color: primaryColor),
        label: l10n.offers,
      ),
      BottomNavigationBarItem(
        icon: svgIcon("assets/icons/Profile.svg"),
        activeIcon: svgIcon("assets/icons/Profile.svg", color: primaryColor),
        label: l10n.profile,
      ),
    ];
  }
}
