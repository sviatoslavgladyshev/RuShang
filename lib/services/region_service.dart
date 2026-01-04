import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum BackendProvider {
  firebase,
  alibabaCloud,
}

class RegionService {
  static const String _regionKey = 'user_region';
  static const String _backendKey = 'backend_provider';
  
  // Countries/regions that should use Alibaba Cloud
  static const List<String> _chinaRegions = [
    'CN', // China
    'HK', // Hong Kong
    'MO', // Macau
    'TW', // Taiwan
  ];
  
  // Countries/regions that should use Firebase
  static const List<String> _firebaseRegions = [
    'RU', // Russia
    'US', // United States
    'GB', // United Kingdom
    'DE', // Germany
    'FR', // France
    'IT', // Italy
    'ES', // Spain
    'CA', // Canada
    'AU', // Australia
    'JP', // Japan
    'KR', // South Korea
    // Add more as needed
  ];

  /// Detect user's region based on device locale or saved preference
  static Future<String?> detectRegion() async {
    try {
      // First, check if user has manually set a region
      final prefs = await SharedPreferences.getInstance();
      final savedRegion = prefs.getString(_regionKey);
      if (savedRegion != null) {
        return savedRegion;
      }

      // Try to detect from device locale
      final locale = await _getDeviceLocale();
      if (locale != null) {
        return locale;
      }

      // Default to Firebase (international)
      return 'US';
    } catch (e) {
      print('Error detecting region: $e');
      return 'US'; // Default to Firebase
    }
  }

  /// Get device locale country code
  static Future<String?> _getDeviceLocale() async {
    try {
      final platform = MethodChannel('app.channel.region');
      final String? countryCode = await platform.invokeMethod('getCountryCode');
      return countryCode;
    } catch (e) {
      // Fallback: try to get from system
      try {
        final locale = PlatformDispatcher.instance.locales.firstOrNull;
        if (locale != null) {
          return locale.countryCode;
        }
      } catch (e2) {
        // Ignore
      }
      return null;
    }
  }

  /// Get the appropriate backend provider for a region
  static BackendProvider getBackendProvider(String? region) {
    if (region == null) {
      return BackendProvider.firebase;
    }

    final upperRegion = region.toUpperCase();
    
    if (_chinaRegions.contains(upperRegion)) {
      return BackendProvider.alibabaCloud;
    }
    
    // Default to Firebase for all other regions
    return BackendProvider.firebase;
  }

  /// Get current backend provider
  static Future<BackendProvider> getCurrentBackendProvider() async {
    final region = await detectRegion();
    return getBackendProvider(region);
  }

  /// Set user's preferred region (manual override)
  static Future<void> setRegion(String region) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_regionKey, region);
    
    // Update backend provider
    final provider = getBackendProvider(region);
    await prefs.setString(_backendKey, provider.name);
  }

  /// Get saved backend provider
  static Future<BackendProvider?> getSavedBackendProvider() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final providerName = prefs.getString(_backendKey);
      if (providerName != null) {
        return BackendProvider.values.firstWhere(
          (p) => p.name == providerName,
          orElse: () => BackendProvider.firebase,
        );
      }
    } catch (e) {
      print('Error getting saved backend provider: $e');
    }
    return null;
  }

  /// Check if region requires Alibaba Cloud
  static bool requiresAlibabaCloud(String? region) {
    if (region == null) return false;
    return _chinaRegions.contains(region.toUpperCase());
  }

  /// Check if region can use Firebase
  static bool canUseFirebase(String? region) {
    if (region == null) return true;
    return !_chinaRegions.contains(region.toUpperCase());
  }
}

