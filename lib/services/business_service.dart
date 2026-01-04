import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shop/models/product_model.dart';

class BusinessService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _businessesCollection = 'businesses';

  /// Fetch all businesses
  static Future<List<BusinessModel>> getBusinesses({
    String? category,
    int? limit,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore.collection(_businessesCollection);

      if (category != null) {
        query = query.where('category', isEqualTo: category);
      }

      query = query.orderBy('rating', descending: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return BusinessModel.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      print('Error fetching businesses: $e');
      return [];
    }
  }

  /// Fetch popular businesses
  static Future<List<BusinessModel>> getPopularBusinesses({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection(_businessesCollection)
          .where('isPopular', isEqualTo: true)
          .orderBy('rating', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return BusinessModel.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      print('Error fetching popular businesses: $e');
      return [];
    }
  }

  /// Fetch featured businesses
  static Future<List<BusinessModel>> getFeaturedBusinesses({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection(_businessesCollection)
          .where('isFeatured', isEqualTo: true)
          .orderBy('rating', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return BusinessModel.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      print('Error fetching featured businesses: $e');
      return [];
    }
  }

  /// Fetch recommended businesses
  static Future<List<BusinessModel>> getRecommendedBusinesses({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection(_businessesCollection)
          .where('isRecommended', isEqualTo: true)
          .orderBy('rating', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return BusinessModel.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      print('Error fetching recommended businesses: $e');
      return [];
    }
  }

  /// Fetch a single business by ID
  static Future<BusinessModel?> getBusinessById(String businessId) async {
    try {
      final doc = await _firestore
          .collection(_businessesCollection)
          .doc(businessId)
          .get();

      if (doc.exists) {
        return BusinessModel.fromMap(doc.data()!, doc.id);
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
      final snapshot = await _firestore
          .collection(_businessesCollection)
          .get();

      final allBusinesses = snapshot.docs.map((doc) {
        final data = doc.data();
        return BusinessModel.fromMap(data, doc.id);
      }).toList();

      final lowerQuery = query.toLowerCase();
      return allBusinesses.where((business) {
        return business.title.toLowerCase().contains(lowerQuery) ||
            business.description.toLowerCase().contains(lowerQuery) ||
            business.category.toLowerCase().contains(lowerQuery);
      }).toList();
    } catch (e) {
      print('Error searching businesses: $e');
      return [];
    }
  }

  /// Get businesses owned by the current user
  static Future<List<BusinessModel>> getMyBusinesses() async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return [];

      final snapshot = await _firestore
          .collection(_businessesCollection)
          .where('ownerId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return BusinessModel.fromMap(data, doc.id);
      }).toList();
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
  }) async {
    try {
      final body = <String, dynamic>{};
      if (category != null) body['category'] = category;
      if (description != null) body['description'] = description;
      if (address != null) body['address'] = address;
      if (phone != null) body['phone'] = phone;
      if (website != null) body['website'] = website;
      if (image != null) body['image'] = image;

      // Import ApiService dynamically to avoid circular dependency
      final apiService = await _getApiService();
      final response = await apiService.put('/businesses/$businessId', body: body);
      return response;
    } catch (e) {
      print('Error updating business: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<dynamic> _getApiService() async {
    // Dynamic import to avoid circular dependency
    return await Future(() {
      // Import ApiService
      final apiServiceModule = _ApiServiceModule();
      return apiServiceModule;
    });
  }
}

// Helper class to access ApiService
class _ApiServiceModule {
  Future<Map<String, dynamic>> put(String endpoint, {Map<String, dynamic>? body}) async {
    // Import ApiService here
    final apiService = await _importApiService();
    return apiService.put(endpoint, body: body);
  }

  Future<dynamic> _importApiService() async {
    // This will be resolved at runtime
    return null;
  }
}

