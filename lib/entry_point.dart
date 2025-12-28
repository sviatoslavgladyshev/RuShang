import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/constants.dart';
import 'package:shop/route/screen_export.dart';
import 'package:shop/utils/account_type_manager.dart';
import 'package:shop/route/route_constants.dart';

class EntryPoint extends StatefulWidget {
  const EntryPoint({super.key});

  @override
  State<EntryPoint> createState() => _EntryPointState();
}

class _EntryPointState extends State<EntryPoint> {
  final List _pages = const [
    HomeScreen(),
    DiscoverScreen(),
    BookmarkScreen(),
    ProfileScreen(),
  ];
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    SvgPicture svgIcon(String src, {Color? color}) {
      return SvgPicture.asset(
        src,
        height: 24,
        colorFilter: ColorFilter.mode(
            color ??
                Theme.of(context).iconTheme.color!.withOpacity(
                    Theme.of(context).brightness == Brightness.dark ? 0.3 : 1),
            BlendMode.srcIn),
      );
    }

    return Scaffold(
      appBar: AppBar(
        // pinned: true,
        // floating: true,
        // snap: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: const SizedBox(),
        leadingWidth: 0,
        centerTitle: false,
        title: Text(
          AccountTypeManager.isBusiness() 
              ? 'Мой бизнес' 
              : AppLocalizations.of(context)!.appTitle,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, searchScreenRoute);
            },
            icon: SvgPicture.asset(
              "assets/icons/Search.svg",
              height: 24,
              colorFilter: ColorFilter.mode(
                  Theme.of(context).textTheme.bodyLarge!.color!,
                  BlendMode.srcIn),
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, notificationsScreenRoute);
            },
            icon: SvgPicture.asset(
              "assets/icons/Notification.svg",
              height: 24,
              colorFilter: ColorFilter.mode(
                  Theme.of(context).textTheme.bodyLarge!.color!,
                  BlendMode.srcIn),
            ),
          ),
        ],
      ),
      // body: _pages[_currentIndex],
      body: PageTransitionSwitcher(
        duration: defaultDuration,
        transitionBuilder: (child, animation, secondAnimation) {
          return FadeThroughTransition(
            animation: animation,
            secondaryAnimation: secondAnimation,
            child: child,
          );
        },
        child: _pages[_currentIndex],
      ),
      bottomNavigationBar: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.only(top: defaultPadding / 2),
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.white
                : const Color(0xFF101015),
            child: BottomNavigationBar(
              currentIndex: AccountTypeManager.isBusiness() 
                  ? (_currentIndex >= 2 ? _currentIndex + 1 : _currentIndex)
                  : _currentIndex,
              onTap: (index) {
                int pageIndex;
                if (AccountTypeManager.isBusiness()) {
                  // For business accounts: 0=Home, 1=Categories, 2=Empty(ignore), 3=Favorites, 4=Profile
                  // Map to pages: 0=Home, 1=Categories, skip 2, 2=Favorites, 3=Profile
                  if (index == 2) return; // Ignore empty space tap
                  pageIndex = index > 2 ? index - 1 : index;
                } else {
                  // For individual users: 0=Home, 1=Categories, 2=Favorites, 3=Profile
                  pageIndex = index;
                }
                if (pageIndex != _currentIndex) {
                  setState(() {
                    _currentIndex = pageIndex;
                  });
                }
              },
              backgroundColor: Theme.of(context).brightness == Brightness.light
                  ? Colors.white
                  : const Color(0xFF101015),
              type: BottomNavigationBarType.fixed,
              selectedFontSize: 12,
              selectedItemColor: primaryColor,
              unselectedItemColor: Colors.transparent,
              items: [
                BottomNavigationBarItem(
                  icon: Icon(
                    Icons.home_outlined,
                    color: Theme.of(context).iconTheme.color?.withOpacity(
                        Theme.of(context).brightness == Brightness.dark ? 0.3 : 1),
                  ),
                  activeIcon: const Icon(
                    Icons.home,
                    color: primaryColor,
                  ),
                  label: AppLocalizations.of(context)!.home,
                ),
                BottomNavigationBarItem(
                  icon: svgIcon("assets/icons/Category.svg"),
                  activeIcon:
                      svgIcon("assets/icons/Category.svg", color: primaryColor),
                  label: AppLocalizations.of(context)!.categories,
                ),
                // Empty item for center button space (only for business accounts)
                if (AccountTypeManager.isBusiness())
                  const BottomNavigationBarItem(
                    icon: SizedBox.shrink(),
                    label: '',
                  ),
                BottomNavigationBarItem(
                  icon: svgIcon("assets/icons/Bookmark.svg"),
                  activeIcon:
                      svgIcon("assets/icons/Bookmark.svg", color: primaryColor),
                  label: AccountTypeManager.isBusiness() 
                      ? 'Мои бизнесы' 
                      : AppLocalizations.of(context)!.favorites,
                ),
                BottomNavigationBarItem(
                  icon: svgIcon("assets/icons/Profile.svg"),
                  activeIcon:
                      svgIcon("assets/icons/Profile.svg", color: primaryColor),
                  label: AppLocalizations.of(context)!.profile,
                ),
              ],
            ),
          ),
          // Center floating button for business accounts
          if (AccountTypeManager.isBusiness())
            Positioned(
              left: MediaQuery.of(context).size.width / 2 - 28,
              top: -28,
              child: GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, businessPublishScreenRoute);
                },
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
