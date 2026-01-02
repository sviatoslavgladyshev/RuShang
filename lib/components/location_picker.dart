import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/location_service.dart';
import 'package:shop/utils/translation_service.dart';

class LocationPicker extends StatefulWidget {
  final LocationData? initialLocation;
  final Function(LocationData) onLocationSelected;
  final bool showAutoLocateButton;

  const LocationPicker({
    super.key,
    this.initialLocation,
    required this.onLocationSelected,
    this.showAutoLocateButton = true,
  });

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  LocationData? _selectedLocation;
  List<LocationData> _filteredLocations = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = false;
  bool _isSearching = false;
  String? _translatedCity;
  String? _translatedCountry;
  final Map<String, Map<String, String>> _translatedNames = {};
  bool _isTranslatingList = false;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation;
    _filteredLocations = LocationService.majorLocations;
    _searchController.addListener(_onSearchChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_selectedLocation != null) {
        _translateLocationNames();
      }
      _translateLocationList();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _translatedCity = null;
    _translatedCountry = null;
    _translatedNames.clear();

    if (_selectedLocation != null) {
      _translateLocationNames();
    }
    if (_filteredLocations.isNotEmpty) {
      _translateLocationList();
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      _performSearch();
    });
  }

  Future<void> _performSearch() async {
    final query = _searchController.text.trim();

    setState(() {
      _isSearching = true;
      _translatedNames.clear();
    });

    try {
      final results = await LocationService.searchLocations(query);
      setState(() {
        _filteredLocations = results;
        _isSearching = false;
      });
      await _translateLocationList();
    } catch (_) {
      setState(() => _isSearching = false);
    }
  }

  Future<void> _translateLocationList() async {
    final currentLocale = Localizations.localeOf(context);
    final targetLanguage = currentLocale.languageCode;

    if (targetLanguage == 'en') {
      setState(() => _isTranslatingList = false);
      return;
    }

    if (_filteredLocations.isEmpty) {
      setState(() => _isTranslatingList = false);
      return;
    }

    setState(() => _isTranslatingList = true);

    final textsNeedingApiTranslation = <String>[];

    for (final location in _filteredLocations) {
      final locationKey = '${location.city}_${location.country}';
      if (!_translatedNames.containsKey(locationKey)) {
        final translatedCity = TranslationService.translateCity(
          location.city,
          targetLanguage,
        );
        final translatedCountry = TranslationService.translateCountry(
          location.country,
          targetLanguage,
        );

        final cityNeedsApi =
            translatedCity == location.city && location.city.isNotEmpty;
        final countryNeedsApi =
            translatedCountry == location.country && location.country.isNotEmpty;

        _translatedNames[locationKey] = {
          'city': translatedCity,
          'country': translatedCountry,
        };

        if (cityNeedsApi) textsNeedingApiTranslation.add(location.city);
        if (countryNeedsApi) textsNeedingApiTranslation.add(location.country);
      }
    }

    if (mounted) setState(() {});

    if (textsNeedingApiTranslation.isNotEmpty) {
      try {
        final uniqueTexts = textsNeedingApiTranslation.toSet().toList();

        final translations = await TranslationService.batchTranslate(
          uniqueTexts,
          targetLanguage,
        );

        for (final location in _filteredLocations) {
          final locationKey = '${location.city}_${location.country}';
          final current = _translatedNames[locationKey];
          if (current != null) {
            if (translations.containsKey(location.city)) {
              current['city'] = translations[location.city]!;
            }
            if (translations.containsKey(location.country)) {
              current['country'] = translations[location.country]!;
            }
          }
        }
      } catch (_) {}
    }

    if (mounted) {
      setState(() => _isTranslatingList = false);
    }
  }

  void _translateLocationNames() {
    if (_selectedLocation == null) return;

    final currentLocale = Localizations.localeOf(context);
    final targetLanguage = currentLocale.languageCode;

    final translatedCity = TranslationService.translateCity(
      _selectedLocation!.city,
      targetLanguage,
    );
    final translatedCountry = TranslationService.translateCountry(
      _selectedLocation!.country,
      targetLanguage,
    );

    setState(() {
      _translatedCity = translatedCity;
      _translatedCountry = translatedCountry;
      _isLoading = false;
    });
  }

  Future<void> _autoLocate() async {
    setState(() => _isLoading = true);

    try {
      final location = await LocationService.autoDetectLocation();
      if (location != null) {
        setState(() => _selectedLocation = location);
        await LocationService.saveLocation(location);
        _translateLocationNames();
        widget.onLocationSelected(location);
      }
    } catch (_) {
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _selectLocation(LocationData location) {
    setState(() => _selectedLocation = location);
    LocationService.saveLocation(location);
    _translateLocationNames();
    widget.onLocationSelected(location);
    Navigator.pop(context, location);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final displayCity = _translatedCity ?? _selectedLocation?.city ?? '';
    final displayCountry = _translatedCountry ?? _selectedLocation?.country ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.location ?? 'Location'),
      ),
      body: Column(
        children: [
          if (widget.showAutoLocateButton)
            Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _autoLocate,
                icon: _isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
                label: Text(l10n?.autoLocate ?? 'Auto Locate'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: defaultPadding,
                    vertical: defaultPadding / 2,
                  ),
                ),
              ),
            ),
          if (_selectedLocation != null)
            Container(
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
                  Icon(Icons.location_on, color: primaryColor),
                  const SizedBox(width: defaultPadding),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n?.currentLocation ?? 'Current Location',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.color
                                    ?.withOpacity(0.6),
                              ),
                        ),
                        const SizedBox(height: 4),
                        if (_isLoading)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          Text(
                            '$displayCity, $displayCountry',
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: defaultPadding),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n?.searchLocations ?? 'Search locations...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                ),
              ),
            ),
          ),
          const SizedBox(height: defaultPadding),
          Expanded(
            child: _isSearching
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(defaultPadding),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : _filteredLocations.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(defaultPadding),
                          child: Text(
                            l10n?.noResultsFound ?? 'No results found',
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.color
                                          ?.withOpacity(0.6),
                                    ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _filteredLocations.length,
                        itemBuilder: (context, index) {
                          final location = _filteredLocations[index];
                          final isSelected =
                              _selectedLocation?.city == location.city &&
                                  _selectedLocation?.country == location.country;

                          final locationKey =
                              '${location.city}_${location.country}';
                          final translated = _translatedNames[locationKey];
                          final displayCity =
                              translated?['city'] ?? location.city;
                          final displayCountry =
                              translated?['country'] ?? location.country;

                          return ListTile(
                            leading: Icon(
                              Icons.location_city,
                              color: isSelected ? primaryColor : null,
                            ),
                            title: _isTranslatingList && translated == null
                                ? Row(
                                    children: [
                                      Expanded(child: Text(location.city)),
                                      const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2),
                                      ),
                                    ],
                                  )
                                : Text(displayCity),
                            subtitle: Text(displayCountry),
                            selected: isSelected,
                            onTap: () => _selectLocation(location),
                            trailing: isSelected
                                ? Icon(Icons.check, color: primaryColor)
                                : null,
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
