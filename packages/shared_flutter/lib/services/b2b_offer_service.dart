import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/services/firebase_backend_service.dart';

class B2BOfferModel {
  final String id;
  final String senderBusinessId;
  final String senderBusinessName;
  final String? senderBusinessImage;
  final String senderBusinessOwnerId;
  final String targetBusinessId;
  final String targetBusinessName;
  final String? targetBusinessImage;
  final String targetBusinessOwnerId;
  final String offerType;
  final String title;
  final String? description;
  final String? terms;
  final double? proposedValue;
  final String currency;
  final DateTime? validUntil;
  final String status;
  final String? responseMessage;
  final DateTime? respondedAt;
  final DateTime createdAt;
  final String direction;

  B2BOfferModel({
    required this.id,
    required this.senderBusinessId,
    required this.senderBusinessName,
    this.senderBusinessImage,
    required this.senderBusinessOwnerId,
    required this.targetBusinessId,
    required this.targetBusinessName,
    this.targetBusinessImage,
    required this.targetBusinessOwnerId,
    required this.offerType,
    required this.title,
    this.description,
    this.terms,
    this.proposedValue,
    required this.currency,
    this.validUntil,
    required this.status,
    this.responseMessage,
    this.respondedAt,
    required this.createdAt,
    required this.direction,
  });

  factory B2BOfferModel.fromMap(Map<String, dynamic> map, String id) {
    return B2BOfferModel(
      id: id,
      senderBusinessId: map['senderBusinessId'] as String? ?? '',
      senderBusinessName: map['senderBusinessName'] as String? ?? '',
      senderBusinessImage: map['senderBusinessImage'] as String?,
      senderBusinessOwnerId: map['senderBusinessOwnerId'] as String? ?? '',
      targetBusinessId: map['targetBusinessId'] as String? ?? '',
      targetBusinessName: map['targetBusinessName'] as String? ?? '',
      targetBusinessImage: map['targetBusinessImage'] as String?,
      targetBusinessOwnerId: map['targetBusinessOwnerId'] as String? ?? '',
      offerType: map['offerType'] as String? ?? 'other',
      title: map['title'] as String? ?? '',
      description: map['description'] as String?,
      terms: map['terms'] as String?,
      proposedValue: (map['proposedValue'] as num?)?.toDouble(),
      currency: map['currency'] as String? ?? 'CNY',
      validUntil: FirebaseBackendService.parseTimestamp(map['validUntil']),
      status: map['status'] as String? ?? 'pending',
      responseMessage: map['responseMessage'] as String?,
      respondedAt: FirebaseBackendService.parseTimestamp(map['respondedAt']),
      createdAt: FirebaseBackendService.parseTimestamp(map['createdAt']) ?? DateTime.now(),
      direction: map['direction'] as String? ?? 'incoming',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderBusinessId': senderBusinessId,
      'targetBusinessId': targetBusinessId,
      'offerType': offerType,
      'title': title,
      'description': description,
      'terms': terms,
      'proposedValue': proposedValue,
      'currency': currency,
      'validUntil': validUntil?.toIso8601String(),
    };
  }
}

enum B2BOfferType {
  partnership,
  collaboration,
  wholesale,
  referral,
  service,
  other,
}

extension B2BOfferTypeExtension on B2BOfferType {
  String get apiString {
    switch (this) {
      case B2BOfferType.partnership:
        return 'partnership';
      case B2BOfferType.collaboration:
        return 'collaboration';
      case B2BOfferType.wholesale:
        return 'wholesale';
      case B2BOfferType.referral:
        return 'referral';
      case B2BOfferType.service:
        return 'service';
      case B2BOfferType.other:
        return 'other';
    }
  }
}

class B2BOfferService {
  static Future<B2BOfferModel?> create({
    required String senderBusinessId,
    required String targetBusinessId,
    required String offerType,
    required String title,
    String? description,
    String? terms,
    double? proposedValue,
    String currency = 'CNY',
    DateTime? validUntil,
  }) async {
    final currentUserId = FirebaseBackendService.currentUserId;
    if (currentUserId == null) return null;

    final senderBusiness = await BusinessService.getBusinessById(senderBusinessId);
    final targetBusiness = await BusinessService.getBusinessById(targetBusinessId);
    if (senderBusiness?.id == null || targetBusiness?.id == null) return null;

    final doc = FirebaseBackendService.b2bOffers.doc();
    final payload = <String, dynamic>{
      'senderBusinessId': senderBusiness!.id,
      'senderBusinessName': senderBusiness.title,
      'senderBusinessImage': senderBusiness.image,
      'senderBusinessOwnerId': senderBusiness.ownerId ?? currentUserId,
      'targetBusinessId': targetBusiness!.id,
      'targetBusinessName': targetBusiness.title,
      'targetBusinessImage': targetBusiness.image,
      'targetBusinessOwnerId': targetBusiness.ownerId ?? '',
      'offerType': offerType,
      'title': title,
      'description': description,
      'terms': terms,
      'proposedValue': proposedValue,
      'currency': currency,
      'validUntil': validUntil?.toIso8601String(),
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }..removeWhere((_, value) => value == null);

    await doc.set(payload);
    return B2BOfferModel.fromMap(
      {
        ...payload,
        'direction': 'outgoing',
        'createdAt': DateTime.now().toIso8601String(),
      },
      doc.id,
    );
  }

  static Future<List<B2BOfferModel>> getMyOffers({String? status}) async {
    final currentUserId = FirebaseBackendService.currentUserId;
    if (currentUserId == null) return [];

    final incoming = await FirebaseBackendService.b2bOffers
        .where('targetBusinessOwnerId', isEqualTo: currentUserId)
        .get();
    final outgoing = await FirebaseBackendService.b2bOffers
        .where('senderBusinessOwnerId', isEqualTo: currentUserId)
        .get();

    final merged = <String, B2BOfferModel>{};
    for (final doc in incoming.docs) {
      final data = doc.data();
      final item = B2BOfferModel.fromMap({
        ...data,
        'direction': 'incoming',
      }, doc.id);
      merged[item.id] = item;
    }
    for (final doc in outgoing.docs) {
      final data = doc.data();
      final item = B2BOfferModel.fromMap({
        ...data,
        'direction': 'outgoing',
      }, doc.id);
      merged[item.id] = item;
    }

    final items = merged.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (status == null) return items;
    return items.where((item) => item.status == status).toList();
  }

  static Future<List<B2BOfferModel>> getByBusiness(
    String businessId, {
    String direction = 'all',
    String? status,
  }) async {
    final items = await getMyOffers(status: status);
    return items.where((item) {
      final matchesBusiness =
          item.senderBusinessId == businessId || item.targetBusinessId == businessId;
      final matchesDirection = direction == 'all' || item.direction == direction;
      return matchesBusiness && matchesDirection;
    }).toList();
  }

  static Future<B2BOfferModel?> getById(String offerId) async {
    final doc = await FirebaseBackendService.b2bOffers.doc(offerId).get();
    if (!doc.exists) return null;

    final currentUserId = FirebaseBackendService.currentUserId;
    final direction = doc.data()!['targetBusinessOwnerId'] == currentUserId
        ? 'incoming'
        : 'outgoing';
    return B2BOfferModel.fromMap({
      ...doc.data()!,
      'direction': direction,
    }, doc.id);
  }

  static Future<bool> accept(String offerId, {String? responseMessage}) {
    return _updateOffer(offerId, status: 'accepted', responseMessage: responseMessage);
  }

  static Future<bool> reject(String offerId, {String? responseMessage}) {
    return _updateOffer(offerId, status: 'rejected', responseMessage: responseMessage);
  }

  static Future<bool> cancel(String offerId, {String? reason}) {
    return _updateOffer(offerId, status: 'cancelled', responseMessage: reason);
  }

  static Future<bool> _updateOffer(
    String offerId, {
    required String status,
    String? responseMessage,
  }) async {
    await FirebaseBackendService.b2bOffers.doc(offerId).set(
      {
        'status': status,
        'responseMessage': responseMessage,
        'respondedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }..removeWhere((_, value) => value == null),
      SetOptions(merge: true),
    );
    return true;
  }

  static Future<int> getPendingCount() async {
    final items = await getMyOffers(status: 'pending');
    return items.where((item) => item.direction == 'incoming').length;
  }
}
