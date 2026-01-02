import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/constants.dart';
import 'package:shop/route/screen_export.dart';
import 'package:shop/screens/messages/views/conversations_screen.dart';
import 'package:shop/screens/offers/views/my_offers_screen.dart';
import 'package:shop/utils/account_type_manager.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/services/location_service.dart';
import 'package:shop/components/location_picker.dart';
import 'package:shop/utils/translation_service.dart';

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

  // Pages for individual users: Home, Search, Messages, Favorites, Profile
  List<Widget> get _individualPages => [
    const HomeScreen(),
    const DiscoverScreen(),
    const ConversationsScreen(),
    const BookmarkScreen(),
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

  List<Widget> get _pages => AccountTypeManager.isBusiness() ? _businessPages : _individualPages;

  @override
  void initState() {
    super.initState();
    _loadLocation();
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
      body: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification notification) {
          if (notification is ScrollUpdateNotification) {
            setState(() {
              _scrollOffset = notification.metrics.pixels;
            });
          }
          return false;
        },
        child: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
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
          // FAB for business users
          if (isBusiness)
            Positioned(
              left: MediaQuery.of(context).size.width / 2 - 28,
              top: -28,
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
        icon: svgIcon("assets/icons/Bookmark.svg"),
        activeIcon: svgIcon("assets/icons/Bookmark.svg", color: primaryColor),
        label: l10n.favorites,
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
