import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/main.dart';
import 'package:shop/core/colors.dart';

class SelectLanguageScreen extends StatefulWidget {
  const SelectLanguageScreen({super.key});

  @override
  State<SelectLanguageScreen> createState() => _SelectLanguageScreenState();
}

class _SelectLanguageScreenState extends State<SelectLanguageScreen> {
  @override
  Widget build(BuildContext context) {
    final currentLocale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.language ?? 'Language'),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(defaultPadding * 1.5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n?.selectLanguage ?? 'Select Language',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              SizedBox(height: defaultPadding * 2),
              _LanguageOption(
                flag: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(defaultPadding / 2),
                    border: Border.all(color: blackColor20, width: 0.5),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(defaultPadding / 2),
                    child: SvgPicture.asset(
                      'assets/flags/England.svg',
                      width: 48,
                      height: 48,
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
                },
              ),
              SizedBox(height: defaultPadding),
              _LanguageOption(
                flag: _RussianFlag(width: 48, height: 48),
                title: 'Русский',
                subtitle: 'Russian',
                isSelected: currentLocale.languageCode == 'ru',
                onTap: () {
                  MyApp.of(context)?.setLocale(const Locale('ru'));
                  Navigator.pop(context);
                },
              ),
              SizedBox(height: defaultPadding),
              _LanguageOption(
                flag: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(defaultPadding / 2),
                    border: Border.all(color: blackColor20, width: 0.5),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(defaultPadding / 2),
                    child: SvgPicture.asset(
                      'assets/flags/China.svg',
                      width: 48,
                      height: 48,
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
                },
              ),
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
              color: isSelected
                  ? primaryColor
                  : Theme.of(context).dividerColor.withOpacity(0.3),
              width: isSelected ? 2 : 1.5,
            ),
            borderRadius: BorderRadius.circular(defaultBorderRadious),
            color: isSelected
                ? primaryColor.withOpacity(0.08)
                : Colors.transparent,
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
                            color: isSelected ? primaryColor : null,
                          ),
                    ),
                    SizedBox(height: defaultPadding / 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.color
                                ?.withOpacity(0.6),
                          ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: primaryColor,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
