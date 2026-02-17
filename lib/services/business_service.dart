import 'package:shop/models/product_model.dart';
import 'package:shop/services/api_service.dart';

class BusinessService {
  /// Fetch all businesses
  static Future<List<BusinessModel>> getBusinesses({String? category, int? limit}) async {
    try {
      final queryParams = <String, String>{};
      if (category != null) queryParams['category'] = category;
      if (limit != null) queryParams['limit'] = limit.toString();

      final response = await ApiService.get('/businesses', queryParams: queryParams);
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> items = response['data'];
        return items.map((i) => BusinessModel.fromMap(i as Map<String, dynamic>, i['id'] ?? '')).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching businesses: $e');
      return [];
    }
  }

  /// Fetch popular businesses
  static Future<List<BusinessModel>> getPopularBusinesses({int limit = 10}) async {
    try {
      final response = await ApiService.get('/businesses', queryParams: {'isPopular': 'true', 'limit': limit.toString()});
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> items = response['data'];
        return items.map((i) => BusinessModel.fromMap(i as Map<String, dynamic>, i['id'] ?? '')).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching popular businesses: $e');
      return [];
    }
  }

  /// Fetch featured businesses
  static Future<List<BusinessModel>> getFeaturedBusinesses({int limit = 10}) async {
    try {
      final response = await ApiService.get('/businesses', queryParams: {'isFeatured': 'true', 'limit': limit.toString()});
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> items = response['data'];
        return items.map((i) => BusinessModel.fromMap(i as Map<String, dynamic>, i['id'] ?? '')).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching featured businesses: $e');
      return [];
    }
  }

  /// Fetch recommended businesses
  static Future<List<BusinessModel>> getRecommendedBusinesses({int limit = 10}) async {
    try {
      final response = await ApiService.get('/businesses', queryParams: {'isRecommended': 'true', 'limit': limit.toString()});
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> items = response['data'];
        return items.map((i) => BusinessModel.fromMap(i as Map<String, dynamic>, i['id'] ?? '')).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching recommended businesses: $e');
      return [];
    }
  }

  /// Fetch a single business by ID
  static Future<BusinessModel?> getBusinessById(String businessId) async {
    try {
      final response = await ApiService.get('/businesses/$businessId');
      if (response['success'] == true && response['data'] != null) {
        return BusinessModel.fromMap(response['data'] as Map<String, dynamic>, response['data']['id'] ?? businessId);
      }
      return null;
    } catch (e) {
      print('Error fetching business: $e');
      return null;
    }
  }

  /// Search businesses by title or description
  static Future<List<BusinessModel>> searchBusinesses(String query) async {
    try {
      final response = await ApiService.get('/businesses/search', queryParams: {'q': query});
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> items = response['data'];
        return items.map((i) => BusinessModel.fromMap(i as Map<String, dynamic>, i['id'] ?? '')).toList();
      }
      return [];
    } catch (e) {
      print('Error searching businesses: $e');
      return [];
    }
  }

  /// Get businesses owned by the current user
  static Future<List<BusinessModel>> getMyBusinesses() async {
    try {
      final response = await ApiService.get('/businesses/my');
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> items = response['data'];
        return items.map((i) => BusinessModel.fromMap(i as Map<String, dynamic>, i['id'] ?? '')).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching my businesses: $e');
      return [];
    }
  }

  /// Update business information via API
  static Future<Map<String, dynamic>> updateBusiness({
    required String businessId,
    String? category,
    String? description,
    String? address,
    String? phone,
    String? website,
    String? image,
    String? targetAudience,
    String? telegram,
    String? wechat,
    String? whatsapp,
    String? instagram,
    List<String>? companyPhotos,
    String? availability,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (category != null) body['category'] = category;
      if (description != null) body['description'] = description;
      if (address != null) body['address'] = address;
      if (phone != null) body['phone'] = phone;
      if (website != null) body['website'] = website;
      if (image != null) body['image'] = image;
      if (targetAudience != null) body['targetAudience'] = targetAudience;
      if (telegram != null) body['telegram'] = telegram;
      if (wechat != null) body['wechat'] = wechat;
      if (whatsapp != null) body['whatsapp'] = whatsapp;
      if (instagram != null) body['instagram'] = instagram;
      if (companyPhotos != null) body['companyPhotos'] = companyPhotos;
      if (availability != null) body['availability'] = availability;

      final response = await ApiService.put('/businesses/$businessId', body: body);
      return response;
    } catch (e) {
      print('Error updating business: $e');
      return {'success': false, 'error': e.toString()};
    }
  }
}

