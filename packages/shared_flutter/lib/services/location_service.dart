import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';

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
    LocationData(
        city: 'Los Angeles', country: 'United States', countryCode: 'US'),
    LocationData(city: 'Chicago', country: 'United States', countryCode: 'US'),
    LocationData(city: 'Houston', country: 'United States', countryCode: 'US'),
    LocationData(city: 'Phoenix', country: 'United States', countryCode: 'US'),
    LocationData(
        city: 'Philadelphia', country: 'United States', countryCode: 'US'),
    LocationData(
        city: 'San Antonio', country: 'United States', countryCode: 'US'),
    LocationData(
        city: 'San Diego', country: 'United States', countryCode: 'US'),
    LocationData(city: 'Dallas', country: 'United States', countryCode: 'US'),
    LocationData(city: 'San Jose', country: 'United States', countryCode: 'US'),
    LocationData(city: 'London', country: 'United Kingdom', countryCode: 'GB'),
    LocationData(
        city: 'Manchester', country: 'United Kingdom', countryCode: 'GB'),
    LocationData(
        city: 'Birmingham', country: 'United Kingdom', countryCode: 'GB'),
    LocationData(city: 'Glasgow', country: 'United Kingdom', countryCode: 'GB'),
    LocationData(
        city: 'Liverpool', country: 'United Kingdom', countryCode: 'GB'),
    LocationData(city: 'Leeds', country: 'United Kingdom', countryCode: 'GB'),
    LocationData(
        city: 'Edinburgh', country: 'United Kingdom', countryCode: 'GB'),
    LocationData(city: 'Moscow', country: 'Russia', countryCode: 'RU'),
    LocationData(
        city: 'Saint Petersburg', country: 'Russia', countryCode: 'RU'),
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
    LocationData(
        city: 'Ho Chi Minh City', country: 'Vietnam', countryCode: 'VN'),
    LocationData(city: 'Mumbai', country: 'India', countryCode: 'IN'),
    LocationData(city: 'Delhi', country: 'India', countryCode: 'IN'),
    LocationData(city: 'Bangalore', country: 'India', countryCode: 'IN'),
    LocationData(
        city: 'Dubai', country: 'United Arab Emirates', countryCode: 'AE'),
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
    LocationData(
        city: 'Johannesburg', country: 'South Africa', countryCode: 'ZA'),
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
        final saved = LocationData.fromJson(locationMap);
        final normalized = _normalizeToChina(saved);
        if (!_sameLocation(saved, normalized)) {
          await saveLocation(normalized);
        }
        return normalized;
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

  static Future<LocationData?> _detectWithGps({
    required bool requestPermission,
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestPermission) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );

      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final city = (p.locality ?? '').trim().isNotEmpty
              ? p.locality!.trim()
              : ((p.subAdministrativeArea ?? '').trim().isNotEmpty
                  ? p.subAdministrativeArea!.trim()
                  : (p.administrativeArea ?? '').trim());
          final country = (p.country ?? '').trim();
          final countryCode = (p.isoCountryCode ?? '').trim();

          if (city.isNotEmpty && country.isNotEmpty) {
            return LocationData(
              city: city,
              country: country,
              countryCode: countryCode.isEmpty ? null : countryCode,
            );
          }
        }
      } catch (_) {
        // Fall through to nearest-major-city fallback.
      }

      LocationData? nearest;
      double nearestDistance = double.infinity;
      for (final location in majorLocations) {
        final distance = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          _cityLatLng[location.city]?.$1 ?? 0.0,
          _cityLatLng[location.city]?.$2 ?? 0.0,
        );
        if (distance < nearestDistance &&
            _cityLatLng.containsKey(location.city)) {
          nearestDistance = distance;
          nearest = location;
        }
      }
      return nearest;
    } catch (_) {
      return null;
    }
  }

  static Future<LocationData?> autoDetectLocation() async {
    try {
      final gpsDetected = await _detectWithGps(requestPermission: true);
      return _normalizeToChina(gpsDetected ?? _chinaFallback);
    } catch (_) {
      return _chinaFallback;
    }
  }

  static Future<LocationData> initializeLocation() async {
    final savedLocation = await getSavedLocation();
    if (savedLocation != null) {
      final normalizedSaved = _normalizeToChina(savedLocation);
      if (!_sameLocation(savedLocation, normalizedSaved)) {
        await saveLocation(normalizedSaved);
      }
      return normalizedSaved;
    }

    final gpsDetected = await _detectWithGps(requestPermission: false);
    if (gpsDetected != null) {
      final normalizedGps = _normalizeToChina(gpsDetected);
      await saveLocation(normalizedGps);
      return normalizedGps;
    }

    final autoDetected = await autoDetectLocation();
    if (autoDetected != null) {
      await saveLocation(autoDetected);
      return autoDetected;
    }

    final defaultLocation = _chinaFallback;
    await saveLocation(defaultLocation);
    return defaultLocation;
  }

  static LocationData get _chinaFallback {
    return majorLocations.firstWhere(
      (loc) =>
          (loc.countryCode ?? '').toUpperCase() == 'CN' ||
          loc.country.toLowerCase() == 'china',
      orElse: () => majorLocations.first,
    );
  }

  static bool _isChinaLocation(LocationData location) {
    return (location.countryCode ?? '').toUpperCase() == 'CN' ||
        location.country.toLowerCase() == 'china';
  }

  static LocationData _normalizeToChina(LocationData location) {
    return _isChinaLocation(location) ? location : _chinaFallback;
  }

  static bool _sameLocation(LocationData a, LocationData b) {
    return a.city == b.city &&
        a.country == b.country &&
        (a.countryCode ?? '') == (b.countryCode ?? '');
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

  // Minimal city centroids for nearest-city fallback when reverse geocoding is unavailable.
  static const Map<String, (double, double)> _cityLatLng = {
    'Shanghai': (31.2304, 121.4737),
    'Beijing': (39.9042, 116.4074),
    'Guangzhou': (23.1291, 113.2644),
    'Shenzhen': (22.5431, 114.0579),
    'Chengdu': (30.5728, 104.0668),
    'Hangzhou': (30.2741, 120.1551),
    'Nanjing': (32.0603, 118.7969),
    'Wuhan': (30.5928, 114.3055),
    'Xi\'an': (34.3416, 108.9398),
    'Tianjin': (39.3434, 117.3616),
    'New York': (40.7128, -74.0060),
    'Los Angeles': (34.0522, -118.2437),
    'Chicago': (41.8781, -87.6298),
    'Houston': (29.7604, -95.3698),
    'Phoenix': (33.4484, -112.0740),
    'Philadelphia': (39.9526, -75.1652),
    'San Antonio': (29.4241, -98.4936),
    'San Diego': (32.7157, -117.1611),
    'Dallas': (32.7767, -96.7970),
    'San Jose': (37.3382, -121.8863),
    'London': (51.5074, -0.1278),
    'Manchester': (53.4808, -2.2426),
    'Birmingham': (52.4862, -1.8904),
    'Glasgow': (55.8642, -4.2518),
    'Liverpool': (53.4084, -2.9916),
    'Leeds': (53.8008, -1.5491),
    'Edinburgh': (55.9533, -3.1883),
    'Moscow': (55.7558, 37.6173),
    'Saint Petersburg': (59.9311, 30.3609),
    'Novosibirsk': (55.0084, 82.9357),
    'Yekaterinburg': (56.8389, 60.6057),
    'Kazan': (55.8304, 49.0661),
    'Nizhny Novgorod': (56.2965, 43.9361),
    'Paris': (48.8566, 2.3522),
    'Berlin': (52.5200, 13.4050),
    'Madrid': (40.4168, -3.7038),
    'Rome': (41.9028, 12.4964),
    'Amsterdam': (52.3676, 4.9041),
    'Vienna': (48.2082, 16.3738),
    'Brussels': (50.8503, 4.3517),
    'Zurich': (47.3769, 8.5417),
    'Tokyo': (35.6762, 139.6503),
    'Seoul': (37.5665, 126.9780),
    'Singapore': (1.3521, 103.8198),
    'Bangkok': (13.7563, 100.5018),
    'Kuala Lumpur': (3.1390, 101.6869),
    'Jakarta': (-6.2088, 106.8456),
    'Manila': (14.5995, 120.9842),
    'Ho Chi Minh City': (10.8231, 106.6297),
    'Mumbai': (19.0760, 72.8777),
    'Delhi': (28.6139, 77.2090),
    'Bangalore': (12.9716, 77.5946),
    'Dubai': (25.2048, 55.2708),
    'Riyadh': (24.7136, 46.6753),
    'Tel Aviv': (32.0853, 34.7818),
    'Sydney': (-33.8688, 151.2093),
    'Melbourne': (-37.8136, 144.9631),
    'Auckland': (-36.8509, 174.7645),
    'São Paulo': (-23.5505, -46.6333),
    'Rio de Janeiro': (-22.9068, -43.1729),
    'Buenos Aires': (-34.6037, -58.3816),
    'Lima': (-12.0464, -77.0428),
    'Bogotá': (4.7110, -74.0721),
    'Cairo': (30.0444, 31.2357),
    'Johannesburg': (-26.2041, 28.0473),
    'Lagos': (6.5244, 3.3792),
    'Nairobi': (-1.2921, 36.8219),
  };
}
