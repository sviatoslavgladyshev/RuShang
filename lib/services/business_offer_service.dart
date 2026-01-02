import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shop/services/api_service.dart';

/// Model for a business offer
class BusinessOfferModel {
  final String id;
  final String ownerId;
  final String businessId;
  final String businessName;
  final String? businessImage;
  final String? businessCategory;
  final String title;
  final String? description;
  final String? image;
  final double? discountPercent;
  final double? originalPrice;
  final double? offerPrice;
  final String? promoCode;
  final String? termsAndConditions;
  final int views;
  final int clicks;
  final bool isActive;
  final DateTime? expiresAt;
  final DateTime createdAt;

  BusinessOfferModel({
    required this.id,
    required this.ownerId,
    required this.businessId,
    required this.businessName,
    this.businessImage,
    this.businessCategory,
    required this.title,
    this.description,
    this.image,
    this.discountPercent,
    this.originalPrice,
    this.offerPrice,
    this.promoCode,
    this.termsAndConditions,
    required this.views,
    required this.clicks,
    required this.isActive,
    this.expiresAt,
    required this.createdAt,
  });

  factory BusinessOfferModel.fromMap(Map<String, dynamic> map, String id) {
    return BusinessOfferModel(
      id: id,
      ownerId: map['ownerId'] as String? ?? '',
      businessId: map['businessId'] as String? ?? '',
      businessName: map['businessName'] as String? ?? '',
      businessImage: map['businessImage'] as String?,
      businessCategory: map['businessCategory'] as String?,
      title: map['title'] as String? ?? '',
      description: map['description'] as String?,
      image: map['image'] as String?,
      discountPercent: (map['discountPercent'] as num?)?.toDouble(),
      originalPrice: (map['originalPrice'] as num?)?.toDouble(),
      offerPrice: (map['offerPrice'] as num?)?.toDouble(),
      promoCode: map['promoCode'] as String?,
      termsAndConditions: map['termsAndConditions'] as String?,
      views: map['views'] as int? ?? 0,
      clicks: map['clicks'] as int? ?? 0,
      isActive: map['isActive'] as bool? ?? true,
      expiresAt: (map['expiresAt'] as Timestamp?)?.toDate(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  int get daysRemaining {
    if (expiresAt == null) return 0;
    final difference = expiresAt!.difference(DateTime.now());
    return difference.inDays < 0 ? 0 : difference.inDays;
  }
}

/// Business Offer Service
class BusinessOfferService {
  /// Create a new offer
  static Future<BusinessOfferModel?> create({
    required String title,
    String? description,
    String? image,
    double? discountPercent,
    double? originalPrice,
    double? offerPrice,
    String? promoCode,
    String? termsAndConditions,
    DateTime? expiresAt,
  }) async {
    try {
      final response = await ApiService.post('/business-offers', body: {
        'title': title,
        'description': description,
        'image': image,
        'discountPercent': discountPercent,
        'originalPrice': originalPrice,
        'offerPrice': offerPrice,
        'promoCode': promoCode,
        'termsAndConditions': termsAndConditions,
        'expiresAt': expiresAt?.toIso8601String(),
      });

      if (response['success'] == true && response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;
        return BusinessOfferModel.fromMap(data, data['id'] ?? '');
      }
      return null;
    } catch (e) {
      print('Error creating offer: $e');
      return null;
    }
  }

  /// Get all active offers
  static Future<List<BusinessOfferModel>> getActiveOffers({String? category, int limit = 20}) async {
    try {
      final queryParams = <String, String>{
        'limit': limit.toString(),
      };
      if (category != null) {
        queryParams['category'] = category;
      }

      final response = await ApiService.get('/business-offers', queryParams: queryParams);

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> offersData = response['data'];
        return offersData.map((data) {
          return BusinessOfferModel.fromMap(data as Map<String, dynamic>, data['id'] ?? '');
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting active offers: $e');
      return [];
    }
  }

  /// Get my offers (as business owner)
  static Future<List<BusinessOfferModel>> getMyOffers({bool activeOnly = false}) async {
    try {
      final queryParams = <String, String>{};
      if (activeOnly) {
        queryParams['activeOnly'] = 'true';
      }

      final response = await ApiService.get('/business-offers/my', queryParams: queryParams);

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> offersData = response['data'];
        return offersData.map((data) {
          return BusinessOfferModel.fromMap(data as Map<String, dynamic>, data['id'] ?? '');
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting my offers: $e');
      return [];
    }
  }

  /// Get offers by business
  static Future<List<BusinessOfferModel>> getByBusiness(String businessId, {bool activeOnly = true}) async {
    try {
      final response = await ApiService.get('/business-offers/business/$businessId', queryParams: {
        'activeOnly': activeOnly.toString(),
      });

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> offersData = response['data'];
        return offersData.map((data) {
          return BusinessOfferModel.fromMap(data as Map<String, dynamic>, data['id'] ?? '');
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting business offers: $e');
      return [];
    }
  }

  /// Get a single offer
  static Future<BusinessOfferModel?> getById(String offerId) async {
    try {
      final response = await ApiService.get('/business-offers/$offerId');

      if (response['success'] == true && response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;
        return BusinessOfferModel.fromMap(data, data['id'] ?? '');
      }
      return null;
    } catch (e) {
      print('Error getting offer: $e');
      return null;
    }
  }

  /// Update an offer
  static Future<bool> update(String offerId, {
    String? title,
    String? description,
    String? image,
    double? discountPercent,
    double? originalPrice,
    double? offerPrice,
    String? promoCode,
    String? termsAndConditions,
    DateTime? expiresAt,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (title != null) body['title'] = title;
      if (description != null) body['description'] = description;
      if (image != null) body['image'] = image;
      if (discountPercent != null) body['discountPercent'] = discountPercent;
      if (originalPrice != null) body['originalPrice'] = originalPrice;
      if (offerPrice != null) body['offerPrice'] = offerPrice;
      if (promoCode != null) body['promoCode'] = promoCode;
      if (termsAndConditions != null) body['termsAndConditions'] = termsAndConditions;
      if (expiresAt != null) body['expiresAt'] = expiresAt.toIso8601String();

      final response = await ApiService.put('/business-offers/$offerId', body: body);
      return response['success'] == true;
    } catch (e) {
      print('Error updating offer: $e');
      return false;
    }
  }

  /// Deactivate an offer
  static Future<bool> deactivate(String offerId) async {
    try {
      final response = await ApiService.put('/business-offers/$offerId/deactivate');
      return response['success'] == true;
    } catch (e) {
      print('Error deactivating offer: $e');
      return false;
    }
  }

  /// Reactivate an offer
  static Future<bool> reactivate(String offerId, {DateTime? newExpirationDate}) async {
    try {
      final response = await ApiService.put('/business-offers/$offerId/reactivate', body: {
        if (newExpirationDate != null) 'newExpirationDate': newExpirationDate.toIso8601String(),
      });
      return response['success'] == true;
    } catch (e) {
      print('Error reactivating offer: $e');
      return false;
    }
  }

  /// Delete an offer
  static Future<bool> delete(String offerId) async {
    try {
      final response = await ApiService.delete('/business-offers/$offerId');
      return response['success'] == true;
    } catch (e) {
      print('Error deleting offer: $e');
      return false;
    }
  }

  /// Track offer click
  static Future<void> trackClick(String offerId) async {
    try {
      await ApiService.post('/business-offers/$offerId/click');
    } catch (e) {
      print('Error tracking click: $e');
    }
  }

  /// Get offer statistics
  static Future<Map<String, dynamic>?> getStats(String offerId) async {
    try {
      final response = await ApiService.get('/business-offers/$offerId/stats');
      if (response['success'] == true && response['data'] != null) {
        return response['data'] as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error getting offer stats: $e');
      return null;
    }
  }
}

