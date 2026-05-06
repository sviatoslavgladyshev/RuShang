import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expandly/dev_preview.dart';
import 'package:expandly/services/firebase_backend_service.dart';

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
      expiresAt: FirebaseBackendService.parseTimestamp(map['expiresAt']),
      createdAt: FirebaseBackendService.parseTimestamp(map['createdAt']) ??
          DateTime.now(),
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

class BusinessOfferService {
  static List<BusinessOfferModel> _previewOffers() {
    final now = DateTime.now();
    return [
      BusinessOfferModel(
        id: 'preview-offer-1',
        ownerId: 'preview-owner',
        businessId: 'preview-business-1',
        businessName: 'Preview Bistro',
        businessImage: null,
        businessCategory: 'Restaurants',
        title: 'Brunch Set for Two',
        description: 'Weekend brunch with complimentary dessert.',
        discountPercent: 25,
        originalPrice: 320,
        offerPrice: 240,
        promoCode: 'BRUNCH25',
        termsAndConditions: 'Valid on weekends before 2 PM.',
        views: 182,
        clicks: 47,
        isActive: true,
        expiresAt: now.add(const Duration(days: 12)),
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      BusinessOfferModel(
        id: 'preview-offer-2',
        ownerId: 'preview-owner',
        businessId: 'preview-business-2',
        businessName: 'Preview Wellness',
        businessImage: null,
        businessCategory: 'Services',
        title: 'New Client Package',
        description: 'Introductory package for first-time appointments.',
        discountPercent: 15,
        originalPrice: 680,
        offerPrice: 578,
        promoCode: 'FIRST15',
        termsAndConditions: 'One redemption per customer.',
        views: 96,
        clicks: 21,
        isActive: true,
        expiresAt: now.add(const Duration(days: 25)),
        createdAt: now.subtract(const Duration(days: 7)),
      ),
    ];
  }

  static Future<BusinessOfferModel?> create({
    String? businessId,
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
    final ownerId = FirebaseBackendService.currentUserId;
    if (ownerId == null) return null;

    final business = businessId == null || businessId.isEmpty
        ? await FirebaseBackendService.getPrimaryBusinessForOwner(ownerId)
        : await FirebaseBackendService.getBusinessById(businessId);
    if (business?.id == null) return null;
    final selectedBusiness = business!;
    if (selectedBusiness.ownerId != null &&
        selectedBusiness.ownerId != ownerId) {
      return null;
    }

    final doc = FirebaseBackendService.businessOffers.doc();
    final payload = <String, dynamic>{
      'ownerId': ownerId,
      'businessId': selectedBusiness.id,
      'businessName': selectedBusiness.title,
      'businessImage': selectedBusiness.image,
      'businessCategory': selectedBusiness.category,
      'title': title,
      'description': description,
      'image': image,
      'discountPercent': discountPercent,
      'originalPrice': originalPrice,
      'offerPrice': offerPrice,
      'promoCode': promoCode,
      'termsAndConditions': termsAndConditions,
      'views': 0,
      'clicks': 0,
      'isActive': true,
      'expiresAt': expiresAt?.toIso8601String(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }..removeWhere((_, value) => value == null);

    await doc.set(payload);
    return BusinessOfferModel.fromMap(
      {
        ...payload,
        'createdAt': DateTime.now().toIso8601String(),
      },
      doc.id,
    );
  }

  static Future<List<BusinessOfferModel>> getActiveOffers({
    String? category,
    int limit = 20,
  }) async {
    if (isDevPreviewMode()) {
      final items = _previewOffers()
          .where((offer) => category == null || offer.businessCategory == category)
          .where((offer) => offer.isActive && !offer.isExpired)
          .toList();
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items.take(limit).toList();
    }

    final snapshot =
        await FirebaseBackendService.businessOffers.limit(limit * 3).get();
    final items = snapshot.docs
        .map((doc) => BusinessOfferModel.fromMap(doc.data(), doc.id))
        .where((offer) => offer.isActive && !offer.isExpired)
        .where(
            (offer) => category == null || offer.businessCategory == category)
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items.take(limit).toList();
  }

  static Future<List<BusinessOfferModel>> getMyOffers(
      {bool activeOnly = false}) async {
    if (isDevPreviewMode()) {
      final items = _previewOffers();
      if (!activeOnly) return items;
      return items.where((offer) => offer.isActive && !offer.isExpired).toList();
    }

    final ownerId = FirebaseBackendService.currentUserId;
    if (ownerId == null) return [];

    final snapshot = await FirebaseBackendService.businessOffers
        .where('ownerId', isEqualTo: ownerId)
        .get();
    final items = snapshot.docs
        .map((doc) => BusinessOfferModel.fromMap(doc.data(), doc.id))
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (!activeOnly) return items;
    return items.where((offer) => offer.isActive && !offer.isExpired).toList();
  }

  static Future<List<BusinessOfferModel>> getByBusiness(
    String businessId, {
    bool activeOnly = true,
  }) async {
    final snapshot = await FirebaseBackendService.businessOffers
        .where('businessId', isEqualTo: businessId)
        .get();
    final items = snapshot.docs
        .map((doc) => BusinessOfferModel.fromMap(doc.data(), doc.id))
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (!activeOnly) return items;
    return items.where((offer) => offer.isActive && !offer.isExpired).toList();
  }

  static Future<BusinessOfferModel?> getById(String offerId) async {
    final doc = await FirebaseBackendService.businessOffers.doc(offerId).get();
    if (!doc.exists) return null;
    return BusinessOfferModel.fromMap(doc.data()!, doc.id);
  }

  static Future<bool> update(
    String offerId, {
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
    await FirebaseBackendService.businessOffers.doc(offerId).set(
      {
        if (title != null) 'title': title,
        if (description != null) 'description': description,
        if (image != null) 'image': image,
        if (discountPercent != null) 'discountPercent': discountPercent,
        if (originalPrice != null) 'originalPrice': originalPrice,
        if (offerPrice != null) 'offerPrice': offerPrice,
        if (promoCode != null) 'promoCode': promoCode,
        if (termsAndConditions != null)
          'termsAndConditions': termsAndConditions,
        if (expiresAt != null) 'expiresAt': expiresAt.toIso8601String(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    return true;
  }

  static Future<bool> deactivate(String offerId) async {
    await FirebaseBackendService.businessOffers.doc(offerId).set(
      {
        'isActive': false,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    return true;
  }

  static Future<bool> reactivate(
    String offerId, {
    DateTime? newExpirationDate,
  }) async {
    await FirebaseBackendService.businessOffers.doc(offerId).set(
      {
        'isActive': true,
        if (newExpirationDate != null)
          'expiresAt': newExpirationDate.toIso8601String(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    return true;
  }

  static Future<bool> delete(String offerId) async {
    await FirebaseBackendService.businessOffers.doc(offerId).delete();
    return true;
  }

  static Future<void> trackClick(String offerId) async {
    await FirebaseBackendService.businessOffers.doc(offerId).set(
      {
        'clicks': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  static Future<Map<String, dynamic>?> getStats(String offerId) async {
    final offer = await getById(offerId);
    if (offer == null) return null;
    return {
      'views': offer.views,
      'clicks': offer.clicks,
      'conversionRate': offer.views == 0
          ? 0.0
          : double.parse(
              ((offer.clicks / offer.views) * 100).toStringAsFixed(1),
            ),
    };
  }
}
