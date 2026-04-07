import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/services/firebase_backend_service.dart';

class BusinessService {
  static Future<List<BusinessModel>> getBusinesses({
    String? category,
    int? limit,
  }) async {
    Query<Map<String, dynamic>> query = FirebaseBackendService.businesses;
    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }
    if (limit != null) {
      query = query.limit(limit);
    }

    final snapshot = await query.get();
    final items = snapshot.docs
        .map((doc) => BusinessModel.fromMap(doc.data(), doc.id))
        .toList();
    items.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return items;
  }

  static Future<List<BusinessModel>> getPopularBusinesses({int limit = 10}) async {
    final items = await getBusinesses(limit: limit * 3);
    final filtered = items.where((item) => item.isPopular).toList();
    filtered.sort((a, b) => (b.reviewCount ?? 0).compareTo(a.reviewCount ?? 0));
    return filtered.take(limit).toList();
  }

  static Future<List<BusinessModel>> getFeaturedBusinesses({int limit = 10}) async {
    final items = await getBusinesses(limit: limit * 3);
    final filtered = items.where((item) => item.isFeatured).toList();
    filtered.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    return filtered.take(limit).toList();
  }

  static Future<List<BusinessModel>> getRecommendedBusinesses({int limit = 10}) async {
    final items = await getBusinesses(limit: limit * 5);
    final recommended = items.where((item) => item.isRecommended).toList();
    final fallback = items
        .where((item) => item.isPopular || item.isFeatured)
        .toList();
    final result = recommended.isNotEmpty ? recommended : fallback;
    result.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    return result.take(limit).toList();
  }

  static Future<BusinessModel?> getBusinessById(String businessId) {
    return FirebaseBackendService.getBusinessById(businessId);
  }

  static Future<List<BusinessModel>> searchBusinesses(String query) async {
    final items = await getBusinesses(limit: 200);
    final lowerQuery = query.trim().toLowerCase();
    if (lowerQuery.isEmpty) return items;
    return items.where((item) {
      final haystacks = <String?>[
        item.title,
        item.description,
        item.category,
        item.address,
      ];
      return haystacks.any(
        (value) => value != null && value.toLowerCase().contains(lowerQuery),
      );
    }).toList();
  }

  static Future<List<BusinessModel>> getMyBusinesses() async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) return [];
    return FirebaseBackendService.getBusinessesForOwner(userId);
  }

  static Future<BusinessModel?> createBusiness({
    required String title,
    required String category,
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
    String? availability,
  }) async {
    final ownerId = FirebaseBackendService.currentUserId;
    if (ownerId == null) {
      throw Exception('No authenticated user found');
    }

    final doc = FirebaseBackendService.businesses.doc();
    final payload = <String, dynamic>{
      'ownerId': ownerId,
      'title': title,
      'category': category,
      'description': description ?? '',
      'address': address,
      'phone': phone,
      'website': website,
      'image': image,
      'targetAudience': targetAudience,
      'telegram': telegram,
      'wechat': wechat,
      'whatsapp': whatsapp,
      'instagram': instagram,
      'availability': availability,
      'rating': 0,
      'reviewCount': 0,
      'isPopular': false,
      'isFeatured': false,
      'isRecommended': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }..removeWhere((_, value) => value == null);

    await doc.set(payload);
    return BusinessModel.fromMap(payload, doc.id);
  }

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
    final body = <String, dynamic>{
      if (category != null) 'category': category,
      if (description != null) 'description': description,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
      if (website != null) 'website': website,
      if (image != null) 'image': image,
      if (targetAudience != null) 'targetAudience': targetAudience,
      if (telegram != null) 'telegram': telegram,
      if (wechat != null) 'wechat': wechat,
      if (whatsapp != null) 'whatsapp': whatsapp,
      if (instagram != null) 'instagram': instagram,
      if (companyPhotos != null) 'companyPhotos': companyPhotos,
      if (availability != null) 'availability': availability,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await FirebaseBackendService.businesses.doc(businessId).set(
      body,
      SetOptions(merge: true),
    );

    return {'success': true, 'data': {'id': businessId}};
  }
}
