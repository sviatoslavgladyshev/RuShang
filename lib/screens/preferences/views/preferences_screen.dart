import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/main.dart';

import 'components/prederence_list_tile.dart';

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentLocale = Localizations.localeOf(context);
    
    // Get current language name
    String currentLanguageName = 'English';
    if (currentLocale.languageCode == 'ru') {
      currentLanguageName = 'Русский';
    } else if (currentLocale.languageCode == 'zh') {
      currentLanguageName = '中文';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.preferences ?? 'Preferences'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Language Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
              child: Text(
                l10n?.language ?? 'Language',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(height: defaultPadding),
            InkWell(
              onTap: () {
                Navigator.pushNamed(context, selectLanguageScreenRoute);
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: defaultPadding),
                padding: const EdgeInsets.all(defaultPadding),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                  border: Border.all(
                    color: Theme.of(context).dividerColor.withOpacity(0.1),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SvgPicture.asset(
                        "assets/icons/Language.svg",
                        height: 24,
                        width: 24,
                        colorFilter: ColorFilter.mode(
                          primaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    const SizedBox(width: defaultPadding),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n?.language ?? 'Language',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            currentLanguageName,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.6),
                                ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: Theme.of(context).iconTheme.color?.withOpacity(0.3),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: defaultPadding * 2),
            // Cookie Preferences Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
              child: Text(
                l10n?.cookiePreferences ?? 'Cookie Preferences',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(height: defaultPadding),
            PreferencesListTile(
              titleText: l10n?.analytics ?? "Analytics",
              subtitleTxt: l10n?.analyticsDescription ?? 
                  "Analytics cookies help us improve our application by collecting and reporting info on how you use it. They collect information in a way that does not directly identify anyone.",
              isActive: true,
              press: () {},
            ),
            const Divider(height: defaultPadding * 2),
            PreferencesListTile(
              titleText: l10n?.personalization ?? "Personalization",
              subtitleTxt: l10n?.personalizationDescription ?? 
                  "Personalisation cookies collect information about your use of this app in order to display content and experience that are relevant to you.",
              isActive: false,
              press: () {},
            ),
            const Divider(height: defaultPadding * 2),
            PreferencesListTile(
              titleText: l10n?.marketing ?? "Marketing",
              subtitleTxt: l10n?.marketingDescription ?? 
                  "Marketing cookies collect information about your use of this and other apps to enable display ads and other marketing that is more relevant to you.",
              isActive: false,
              press: () {},
            ),
            const Divider(height: defaultPadding * 2),
            PreferencesListTile(
              titleText: l10n?.socialMediaCookies ?? "Social media cookies",
              subtitleTxt: l10n?.socialMediaCookiesDescription ?? 
                  "These cookies are set by a range of social media services that we have added to the site to enable you to share our content with your friends and networks.",
              isActive: false,
              press: () {},
            ),
          ],
        ),
      ),
    );
  }
}
