import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shop/components/dot_indicators.dart';
import 'package:shop/constants.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/main.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/core/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop/models/onbord_model.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'components/onbording_content.dart';

class AppOnboardingScreen extends StatefulWidget {
  const AppOnboardingScreen({super.key});

  @override
  State<AppOnboardingScreen> createState() => _AppOnboardingScreenState();
}

class _AppOnboardingScreenState extends State<AppOnboardingScreen> {
  int _pageIndex = 0;

  List<Onbord> _getOnbordData(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return [
      Onbord(
        image: "assets/Illustration/Illustration-0.png",
        imageDarkTheme: "assets/Illustration/Illustration_darkTheme_0.png",
        title: localizations.onboardingTitle0,
        description: localizations.onboardingDescription0,
      ),
      Onbord(
        image: "assets/Illustration/Illustration-1.png",
        imageDarkTheme: "assets/Illustration/Illustration_darkTheme_1.png",
        title: localizations.onboardingTitle1,
        description: localizations.onboardingDescription1,
      ),
      Onbord(
        image: "assets/Illustration/Illustration-2.png",
        imageDarkTheme: "assets/Illustration/Illustration_darkTheme_2.png",
        title: localizations.onboardingTitle2,
        description: localizations.onboardingDescription2,
      ),
      Onbord(
        image: "assets/Illustration/Illustration-3.png",
        imageDarkTheme: "assets/Illustration/Illustration_darkTheme_3.png",
        title: localizations.onboardingTitle3,
        description: localizations.onboardingDescription3,
      ),
      Onbord(
        image: "assets/Illustration/Illustration-4.png",
        imageDarkTheme: "assets/Illustration/Illustration_darkTheme_4.png",
        title: localizations.onboardingTitle4,
        description: localizations.onboardingDescription4,
      ),
    ];
  }

  Widget _buildOnboardingPage(BuildContext context) {
    final onbordData = _getOnbordData(context);
    return OnbordingContent(
      key: ValueKey<int>(_pageIndex),
      title: onbordData[_pageIndex].title,
      image: (Theme.of(context).brightness == Brightness.dark &&
              onbordData[_pageIndex].imageDarkTheme != null)
          ? onbordData[_pageIndex].imageDarkTheme!
          : onbordData[_pageIndex].image,
      isTextOnTop: _pageIndex.isOdd,
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final currentLocale = Localizations.localeOf(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(defaultBorderRadious * 2),
            topRight: Radius.circular(defaultBorderRadious * 2),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.only(top: defaultPadding / 2),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: blackColor20,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(defaultPadding * 1.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.language,
                    style: Theme.of(context).textTheme.titleLarge,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                  ),
                  SizedBox(height: defaultPadding * 1.5),
                  _LanguageOption(
                    flag: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(defaultPadding / 2),
                        border: Border.all(color: blackColor20, width: 0.5),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(defaultPadding / 2),
                        child: SvgPicture.asset(
                          'assets/flags/England.svg',
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    title: 'English',
                    subtitle: 'English',
                    isSelected: currentLocale.languageCode == 'en',
                    onTap: () {
                      MyApp.of(context)?.setLocale(const Locale('en'));
                      Navigator.pop(context);
                      setState(() {});
                    },
                  ),
                  SizedBox(height: defaultPadding),
                  _LanguageOption(
                    flag: _RussianFlag(width: 40, height: 40),
                    title: 'Русский',
                    subtitle: 'Russian',
                    isSelected: currentLocale.languageCode == 'ru',
                    onTap: () {
                      MyApp.of(context)?.setLocale(const Locale('ru'));
                      Navigator.pop(context);
                      setState(() {});
                    },
                  ),
                  SizedBox(height: defaultPadding),
                  _LanguageOption(
                    flag: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(defaultPadding / 2),
                        border: Border.all(color: blackColor20, width: 0.5),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(defaultPadding / 2),
                        child: SvgPicture.asset(
                          'assets/flags/China.svg',
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    title: '中文',
                    subtitle: 'Chinese',
                    isSelected: currentLocale.languageCode == 'zh',
                    onTap: () {
                      MyApp.of(context)?.setLocale(const Locale('zh'));
                      Navigator.pop(context);
                      setState(() {});
                    },
                  ),
                  SizedBox(height: MediaQuery.of(context).padding.bottom),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: defaultPadding),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => _showLanguageDialog(context),
                    icon: SvgPicture.asset(
                      "assets/icons/Language.svg",
                      height: 24,
                      width: 24,
                      colorFilter: ColorFilter.mode(
                        Theme.of(context).textTheme.bodyLarge!.color!,
                        BlendMode.srcIn,
                      ),
                    ),
                    tooltip: AppLocalizations.of(context)!.language,
                  ),
                  GestureDetector(
                    onTap: () async {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool('app_onboarding_completed', true);
                      Future.microtask(() {
                        if (mounted) {
                          Navigator.pushNamed(context, authCheckScreenRoute);
                        }
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      child: Text(
                        AppLocalizations.of(context)!.skip,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: blackColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: defaultDuration * 1.5,
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOut,
                          ),
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: _buildOnboardingPage(context),
                ),
              ),
              Row(
                children: [
                  ...List.generate(
                    _getOnbordData(context).length,
                    (index) => Padding(
                      padding: EdgeInsets.only(right: defaultPadding / 4),
                      child: DotIndicator(isActive: index == _pageIndex),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () async {
                      final onbordData = _getOnbordData(context);
                      if (_pageIndex < onbordData.length - 1) {
                        setState(() {
                          _pageIndex++;
                        });
                      } else {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setBool('app_onboarding_completed', true);
                        Future.microtask(() {
                          if (mounted) {
                            Navigator.pushNamed(context, authCheckScreenRoute);
                          }
                        });
                      }
                    },
                    child: Container(
                      height: 44,
                      width: 44,
                      decoration: const BoxDecoration(
                        color: blackColor,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: SvgPicture.asset(
                          "assets/icons/Arrow - Right.svg",
                          colorFilter: const ColorFilter.mode(whiteColor, BlendMode.srcIn),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: defaultPadding),
            ],
          ),
        ),
      ),
    );
  }
}

class _RussianFlag extends StatelessWidget {
  final double width;
  final double height;

  const _RussianFlag({
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(defaultPadding / 2),
        border: Border.all(color: blackColor20, width: 0.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(defaultPadding / 2),
        child: Column(
          children: [
            Expanded(
              flex: 1,
              child: Container(
                width: double.infinity,
                color: whiteColor,
              ),
            ),
            Expanded(
              flex: 1,
              child: Container(
                width: double.infinity,
                color: AppColors.russianBlue,
              ),
            ),
            Expanded(
              flex: 1,
              child: Container(
                width: double.infinity,
                color: AppColors.russianRed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final Widget flag;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.flag,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(defaultBorderRadious),
        child: Container(
          padding: EdgeInsets.all(defaultPadding),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? blackColor : blackColor20,
              width: isSelected ? 2.5 : 1,
            ),
            borderRadius: BorderRadius.circular(defaultBorderRadious),
            color: Colors.transparent,
          ),
          child: Row(
            children: [
              flag,
              SizedBox(width: defaultPadding),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? blackColor : null,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: blackColor60,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: blackColor,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }
}