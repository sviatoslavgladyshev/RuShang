import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

class LocationData {
  final String city;
  final String country;
  final String? countryCode;

  LocationData({
    required this.city,
    required this.country,
    this.countryCode,
  });

  String get displayName => '$city, $country';

  Map<String, dynamic> toJson() => {
        'city': city,
        'country': country,
        'countryCode': countryCode,
      };

  factory LocationData.fromJson(Map<String, dynamic> json) => LocationData(
        city: json['city'] as String,
        country: json['country'] as String,
        countryCode: json['countryCode'] as String?,
      );
}

class LocationService {
  static const String _locationKey = 'user_location';

  static final List<LocationData> majorLocations = [
    LocationData(city: 'Shanghai', country: 'China', countryCode: 'CN'),
    LocationData(city: 'Beijing', country: 'China', countryCode: 'CN'),
    LocationData(city: 'Guangzhou', country: 'China', countryCode: 'CN'),
    LocationData(city: 'Shenzhen', country: 'China', countryCode: 'CN'),
    LocationData(city: 'Chengdu', country: 'China', countryCode: 'CN'),
    LocationData(city: 'Hangzhou', country: 'China', countryCode: 'CN'),
    LocationData(city: 'Nanjing', country: 'China', countryCode: 'CN'),
    LocationData(city: 'Wuhan', country: 'China', countryCode: 'CN'),
    LocationData(city: 'Xi\'an', country: 'China', countryCode: 'CN'),
    LocationData(city: 'Tianjin', country: 'China', countryCode: 'CN'),
    LocationData(city: 'New York', country: 'United States', countryCode: 'US'),
    LocationData(city: 'Los Angeles', country: 'United States', countryCode: 'US'),
    LocationData(city: 'Chicago', country: 'United States', countryCode: 'US'),
    LocationData(city: 'Houston', country: 'United States', countryCode: 'US'),
    LocationData(city: 'Phoenix', country: 'United States', countryCode: 'US'),
    LocationData(city: 'Philadelphia', country: 'United States', countryCode: 'US'),
    LocationData(city: 'San Antonio', country: 'United States', countryCode: 'US'),
    LocationData(city: 'San Diego', country: 'United States', countryCode: 'US'),
    LocationData(city: 'Dallas', country: 'United States', countryCode: 'US'),
    LocationData(city: 'San Jose', country: 'United States', countryCode: 'US'),
    LocationData(city: 'London', country: 'United Kingdom', countryCode: 'GB'),
    LocationData(city: 'Manchester', country: 'United Kingdom', countryCode: 'GB'),
    LocationData(city: 'Birmingham', country: 'United Kingdom', countryCode: 'GB'),
    LocationData(city: 'Glasgow', country: 'United Kingdom', countryCode: 'GB'),
    LocationData(city: 'Liverpool', country: 'United Kingdom', countryCode: 'GB'),
    LocationData(city: 'Leeds', country: 'United Kingdom', countryCode: 'GB'),
    LocationData(city: 'Edinburgh', country: 'United Kingdom', countryCode: 'GB'),
    LocationData(city: 'Moscow', country: 'Russia', countryCode: 'RU'),
    LocationData(city: 'Saint Petersburg', country: 'Russia', countryCode: 'RU'),
    LocationData(city: 'Novosibirsk', country: 'Russia', countryCode: 'RU'),
    LocationData(city: 'Yekaterinburg', country: 'Russia', countryCode: 'RU'),
    LocationData(city: 'Kazan', country: 'Russia', countryCode: 'RU'),
    LocationData(city: 'Nizhny Novgorod', country: 'Russia', countryCode: 'RU'),
    LocationData(city: 'Paris', country: 'France', countryCode: 'FR'),
    LocationData(city: 'Berlin', country: 'Germany', countryCode: 'DE'),
    LocationData(city: 'Madrid', country: 'Spain', countryCode: 'ES'),
    LocationData(city: 'Rome', country: 'Italy', countryCode: 'IT'),
    LocationData(city: 'Amsterdam', country: 'Netherlands', countryCode: 'NL'),
    LocationData(city: 'Vienna', country: 'Austria', countryCode: 'AT'),
    LocationData(city: 'Brussels', country: 'Belgium', countryCode: 'BE'),
    LocationData(city: 'Zurich', country: 'Switzerland', countryCode: 'CH'),
    LocationData(city: 'Tokyo', country: 'Japan', countryCode: 'JP'),
    LocationData(city: 'Seoul', country: 'South Korea', countryCode: 'KR'),
    LocationData(city: 'Singapore', country: 'Singapore', countryCode: 'SG'),
    LocationData(city: 'Bangkok', country: 'Thailand', countryCode: 'TH'),
    LocationData(city: 'Kuala Lumpur', country: 'Malaysia', countryCode: 'MY'),
    LocationData(city: 'Jakarta', country: 'Indonesia', countryCode: 'ID'),
    LocationData(city: 'Manila', country: 'Philippines', countryCode: 'PH'),
    LocationData(city: 'Ho Chi Minh City', country: 'Vietnam', countryCode: 'VN'),
    LocationData(city: 'Mumbai', country: 'India', countryCode: 'IN'),
    LocationData(city: 'Delhi', country: 'India', countryCode: 'IN'),
    LocationData(city: 'Bangalore', country: 'India', countryCode: 'IN'),
    LocationData(city: 'Dubai', country: 'United Arab Emirates', countryCode: 'AE'),
    LocationData(city: 'Riyadh', country: 'Saudi Arabia', countryCode: 'SA'),
    LocationData(city: 'Tel Aviv', country: 'Israel', countryCode: 'IL'),
    LocationData(city: 'Sydney', country: 'Australia', countryCode: 'AU'),
    LocationData(city: 'Melbourne', country: 'Australia', countryCode: 'AU'),
    LocationData(city: 'Auckland', country: 'New Zealand', countryCode: 'NZ'),
    LocationData(city: 'São Paulo', country: 'Brazil', countryCode: 'BR'),
    LocationData(city: 'Rio de Janeiro', country: 'Brazil', countryCode: 'BR'),
    LocationData(city: 'Buenos Aires', country: 'Argentina', countryCode: 'AR'),
    LocationData(city: 'Lima', country: 'Peru', countryCode: 'PE'),
    LocationData(city: 'Bogotá', country: 'Colombia', countryCode: 'CO'),
    LocationData(city: 'Cairo', country: 'Egypt', countryCode: 'EG'),
    LocationData(city: 'Johannesburg', country: 'South Africa', countryCode: 'ZA'),
    LocationData(city: 'Lagos', country: 'Nigeria', countryCode: 'NG'),
    LocationData(city: 'Nairobi', country: 'Kenya', countryCode: 'KE'),
  ];

  static Future<LocationData?> getSavedLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final locationJson = prefs.getString(_locationKey);
      if (locationJson != null) {
        final locationMap = Map<String, dynamic>.from(
          json.decode(locationJson) as Map,
        );
        return LocationData.fromJson(locationMap);
      }
    } catch (_) {}
    return null;
  }

  static Future<void> saveLocation(LocationData location) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final locationJson = json.encode(location.toJson());
      await prefs.setString(_locationKey, locationJson);
    } catch (_) {}
  }

  static Future<LocationData?> autoDetectLocation() async {
    try {
      final locale = Platform.localeName;
      final localeParts = locale.split('_');
      final languageCode = localeParts[0];
      final countryCode = localeParts.length > 1 ? localeParts[1] : null;

      if (countryCode != null) {
        final matchingLocation = majorLocations.firstWhere(
          (loc) => loc.countryCode?.toUpperCase() == countryCode.toUpperCase(),
          orElse: () => majorLocations[0],
        );
        return matchingLocation;
      }

      if (languageCode == 'zh') {
        return majorLocations.firstWhere(
          (loc) => loc.countryCode == 'CN',
          orElse: () => majorLocations[0],
        );
      } else if (languageCode == 'ru') {
        return majorLocations.firstWhere(
          (loc) => loc.countryCode == 'RU',
          orElse: () => majorLocations[0],
        );
      }

      return majorLocations[0];
    } catch (_) {
      return majorLocations[0];
    }
  }

  static Future<LocationData> initializeLocation() async {
    final savedLocation = await getSavedLocation();
    if (savedLocation != null) {
      return savedLocation;
    }

    final autoDetected = await autoDetectLocation();
    if (autoDetected != null) {
      await saveLocation(autoDetected);
      return autoDetected;
    }

    final defaultLocation = majorLocations[0];
    await saveLocation(defaultLocation);
    return defaultLocation;
  }

  static Future<List<LocationData>> searchLocations(String query) async {
    if (query.isEmpty) return majorLocations;

    if (query.length >= 2) {
      try {
        final apiResults = await _searchViaGeocodingAPI(query);
        if (apiResults.isNotEmpty) {
          final lowerQuery = query.toLowerCase();
          final localMatches = majorLocations.where((location) {
            return location.city.toLowerCase() == lowerQuery ||
                location.city.toLowerCase().contains(lowerQuery);
          }).toList();

          final allResults = <LocationData>[];
          final seen = <String>{};

          for (final location in apiResults) {
            final key = '${location.city}_${location.country}';
            if (!seen.contains(key)) {
              allResults.add(location);
              seen.add(key);
            }
          }

          for (final location in localMatches) {
            final key = '${location.city}_${location.country}';
            if (!seen.contains(key)) {
              allResults.add(location);
              seen.add(key);
            }
          }

          return allResults;
        }
      } catch (_) {}
    }

    final lowerQuery = query.toLowerCase();
    return majorLocations.where((location) {
      return location.city.toLowerCase().contains(lowerQuery) ||
          location.country.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  static Future<List<LocationData>> _searchViaGeocodingAPI(String query) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?'
        'q=${Uri.encodeComponent(query)}&'
        'format=json&'
        'addressdetails=1&'
        'limit=30&'
        'accept-language=en',
      );

      final response = await http.get(
        url,
        headers: {'User-Agent': 'FlutterShopApp/1.0'},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final List<LocationData> results = [];
        final seen = <String>{};

        for (final item in data) {
          final address = item['address'] as Map<String, dynamic>?;
          if (address != null) {
            final city = address['city'] as String? ??
                address['town'] as String? ??
                address['village'] as String? ??
                address['municipality'] as String? ??
                address['county'] as String? ??
                item['name'] as String? ??
                '';

            final country = address['country'] as String? ?? '';
            final countryCode =
                (address['country_code'] as String? ?? '').toUpperCase();

            if (city.isNotEmpty && country.isNotEmpty) {
              final key = '${city}_$country';
              if (!seen.contains(key)) {
                results.add(LocationData(
                  city: city,
                  country: country,
                  countryCode: countryCode.isEmpty ? null : countryCode,
                ));
                seen.add(key);
              }
            }
          }
        }

        return results;
      }
    } catch (_) {}

    return [];
  }
}
