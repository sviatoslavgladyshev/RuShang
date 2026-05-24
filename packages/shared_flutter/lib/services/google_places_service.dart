import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:expandly/core/http_json.dart';

class GooglePlacesService {
  static String get _apiKey {
    try {
      return dotenv.env['GOOGLE_PLACES_API_KEY'] ?? '';
    } catch (_) {
      return '';
    }
  }
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api/place';

  /// Get autocomplete predictions for an address query
  static Future<List<PlacePrediction>> getAutocompletePredictions(
    String query, {
    String? language,
  }) async {
    if (query.isEmpty || _apiKey.isEmpty) {
      return [];
    }

    try {
      // Removed types restriction to allow searching for both place names (establishments) and addresses
      final url = Uri.parse(
        '$_baseUrl/autocomplete/json?'
        'input=${Uri.encodeComponent(query)}&'
        'key=$_apiKey&'
        'language=${language ?? 'en'}',
      );

      final response = await http.get(url).timeout(
        const Duration(seconds: 5),
      );

      if (response.statusCode == 200) {
        final data = HttpJson.decode(
          response.body,
          context: 'Google Places autocomplete',
        );
        if (data['status'] == 'OK' || data['status'] == 'ZERO_RESULTS') {
          final predictions = data['predictions'] as List<dynamic>? ?? [];
          return predictions
              .where((prediction) {
                // Filter out predictions with empty mainText, description, or placeId
                final mainText = prediction['structured_formatting']?['main_text'] as String? ?? '';
                final description = prediction['description'] as String? ?? '';
                final placeId = prediction['place_id'] as String? ?? '';
                return mainText.isNotEmpty && 
                       description.isNotEmpty && 
                       placeId.isNotEmpty;
              })
              .map((prediction) {
                return PlacePrediction(
                  placeId: prediction['place_id'] as String? ?? '',
                  description: prediction['description'] as String? ?? '',
                  mainText: prediction['structured_formatting']?['main_text'] as String? ?? '',
                  secondaryText: prediction['structured_formatting']?['secondary_text'] as String? ?? '',
                );
              }).toList();
        }
      }
    } catch (e) {
      debugPrint('Error fetching Google Places predictions: $e');
    }

    return [];
  }

  /// Get place details by place ID
  static Future<PlaceDetails?> getPlaceDetails(String placeId) async {
    if (placeId.isEmpty || _apiKey.isEmpty) {
      return null;
    }

    try {
      final url = Uri.parse(
        '$_baseUrl/details/json?'
        'place_id=$placeId&'
        'key=$_apiKey&'
        'fields=formatted_address,geometry,name',
      );

      final response = await http.get(url).timeout(
        const Duration(seconds: 5),
      );

      if (response.statusCode == 200) {
        final data = HttpJson.decode(
          response.body,
          context: 'Google Places details',
        );
        if (data['status'] == 'OK') {
          final result = data['result'] as Map<String, dynamic>?;
          if (result != null) {
            return PlaceDetails(
              formattedAddress: result['formatted_address'] as String? ?? '',
              name: result['name'] as String? ?? '',
              placeId: placeId,
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching place details: $e');
    }

    return null;
  }
}

class PlacePrediction {
  final String placeId;
  final String description;
  final String mainText;
  final String secondaryText;

  PlacePrediction({
    required this.placeId,
    required this.description,
    required this.mainText,
    required this.secondaryText,
  });
}

class PlaceDetails {
  final String formattedAddress;
  final String name;
  final String placeId;

  PlaceDetails({
    required this.formattedAddress,
    required this.name,
    required this.placeId,
  });
}

