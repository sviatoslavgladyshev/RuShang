import 'package:flutter/material.dart';
import 'package:expandly/route/custom_page_route.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/services/location_service.dart';
import 'package:expandly/components/location_picker.dart';
import 'package:expandly/utils/translation_service.dart';
import 'components/preference_list_tile.dart';
import 'package:expandly/components/custom_ui.dart';

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  LocationData? _currentLocation;
  String? _translatedCity;
  String? _translatedCountry;
  bool _isLoadingLocation = true;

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentLocale = Localizations.localeOf(context);

    String currentLanguageName = 'English';
    if (currentLocale.languageCode == 'ru') {
      currentLanguageName = 'Русский';
    } else if (currentLocale.languageCode == 'zh') {
      currentLanguageName = '中文';
    }

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(l10n?.preferences ?? 'Preferences'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            Container(
              margin: const EdgeInsets.symmetric(horizontal: defaultPadding),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(defaultBorderRadious),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                ),
              ),
              child: AppListTile(
                onTap: () async {
                  await Navigator.pushNamed(context, selectLanguageScreenRoute);
                  setState(() {});
                },
                minLeadingWidth: 24,
                leading: Container(
                  padding: const EdgeInsets.all(defaultPadding / 2),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(defaultPadding / 2),
                  ),
                  child: SvgPicture.asset(
                    "assets/icons/Language.svg",
                    height: 24,
                    width: 24,
                    colorFilter:
                        const ColorFilter.mode(primaryColor, BlendMode.srcIn),
                  ),
                ),
                title: Text(
                  l10n?.language ?? 'Language',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      currentLanguageName,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.color
                                ?.withValues(alpha: 0.6),
                          ),
                    ),
                    const SizedBox(width: defaultPadding / 4),
                    Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: Theme.of(context)
                          .iconTheme
                          .color
                          ?.withValues(alpha: 0.3),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: defaultPadding * 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
              child: Text(
                l10n?.location ?? 'Location',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(height: defaultPadding),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: defaultPadding),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(defaultBorderRadious),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                ),
              ),
              child: AppListTile(
                onTap: () async {
                  await _openLocationPicker();
                  await _loadLocation();
                },
                minLeadingWidth: 24,
                leading: Container(
                  padding: const EdgeInsets.all(defaultPadding / 2),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(defaultPadding / 2),
                  ),
                  child: SvgPicture.asset(
                    "assets/icons/Location.svg",
                    height: 24,
                    width: 24,
                    colorFilter:
                        const ColorFilter.mode(primaryColor, BlendMode.srcIn),
                  ),
                ),
                title: Text(
                  l10n?.location ?? 'Location',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_isLoadingLocation)
                      const AppSpinner(size: 5)
                    else
                      Flexible(
                        child: Text(
                          _translatedCity != null && _translatedCountry != null
                              ? '$_translatedCity, $_translatedCountry'
                              : _currentLocation?.displayName ??
                                  l10n?.selectLocation ??
                                  'Select Location',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.color
                                        ?.withValues(alpha: 0.6),
                                  ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    const SizedBox(width: defaultPadding / 4),
                    Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: Theme.of(context)
                          .iconTheme
                          .color
                          ?.withValues(alpha: 0.3),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: defaultPadding * 2),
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
                  "Analytics cookies help us improve our application by collecting and reporting info on how you use it.",
              isActive: true,
              press: () {},
            ),
            const AppDivider(height: defaultPadding * 2),
            PreferencesListTile(
              titleText: l10n?.settings ?? "Settings",
              subtitleTxt: l10n?.settingsDescription ??
                  "Personalisation cookies collect information about your use of this app to display relevant content.",
              isActive: false,
              press: () {},
            ),
            const AppDivider(height: defaultPadding * 2),
            PreferencesListTile(
              titleText: l10n?.marketing ?? "Marketing",
              subtitleTxt: l10n?.marketingDescription ??
                  "Marketing cookies collect information to enable display of relevant ads and marketing.",
              isActive: false,
              press: () {},
            ),
            const AppDivider(height: defaultPadding * 2),
            PreferencesListTile(
              titleText: l10n?.socialMediaCookies ?? "Social media cookies",
              subtitleTxt: l10n?.socialMediaCookiesDescription ??
                  "These cookies enable you to share our content with your friends and networks.",
              isActive: false,
              press: () {},
            ),
          ],
        ),
      ),
    );
  }
}
