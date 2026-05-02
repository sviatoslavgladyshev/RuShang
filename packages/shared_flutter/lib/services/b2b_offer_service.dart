import 'package:expandly/services/backend_api_service.dart';
import 'package:expandly/services/firebase_backend_service.dart';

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
    final currentUserId = FirebaseBackendService.currentUserId;
    final sourceOwnerId = map['sourceBusinessOwnerId'] as String? ??
        map['senderBusinessOwnerId'] as String? ??
        '';
    final targetOwnerId = map['targetBusinessOwnerId'] as String? ??
        map['targetBusinessOwnerId'] as String? ??
        '';
    final direction = sourceOwnerId == currentUserId ? 'outgoing' : 'incoming';
    final notes = map['notes'] as String? ?? map['description'] as String?;
    final relationshipType = map['relationshipType'] as String? ??
        map['offerType'] as String? ??
        'partnership';

    return B2BOfferModel(
      id: id,
      senderBusinessId: map['sourceBusinessId'] as String? ??
          map['senderBusinessId'] as String? ??
          '',
      senderBusinessName: map['sourceBusinessTitle'] as String? ??
          map['senderBusinessName'] as String? ??
          '',
      senderBusinessImage: map['sourceBusinessImage'] as String? ??
          map['senderBusinessImage'] as String?,
      senderBusinessOwnerId: sourceOwnerId,
      targetBusinessId: map['targetBusinessId'] as String? ?? '',
      targetBusinessName: map['targetBusinessTitle'] as String? ??
          map['targetBusinessName'] as String? ??
          '',
      targetBusinessImage: map['targetBusinessImage'] as String?,
      targetBusinessOwnerId: targetOwnerId,
      offerType: relationshipType,
      title: map['title'] as String? ?? 'Connection request',
      description: notes,
      terms:
          map['crossPromoEnabled'] == true ? 'Cross-promotion enabled' : null,
      proposedValue: (map['proposedValue'] as num?)?.toDouble(),
      currency: map['currency'] as String? ?? 'CNY',
      validUntil: DateTime.tryParse(map['validUntil']?.toString() ?? ''),
      status: map['status'] as String? ?? 'pending',
      responseMessage: map['responseMessage'] as String? ?? notes,
      respondedAt: DateTime.tryParse(map['respondedAt']?.toString() ?? ''),
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      direction: map['direction'] as String? ?? direction,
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
    final response = await BackendApiService.postBusiness(
      '/business/connections',
      body: {
        'sourceBusinessId': senderBusinessId,
        'targetBusinessId': targetBusinessId,
        'relationshipType': offerType,
        'notes': [
          title.trim(),
          if (description != null && description.trim().isNotEmpty)
            description.trim(),
          if (terms != null && terms.trim().isNotEmpty)
            'Terms: ${terms.trim()}',
          if (proposedValue != null)
            'Value: $currency ${proposedValue.toStringAsFixed(2)}',
          if (validUntil != null)
            'Valid until: ${validUntil.toIso8601String()}',
        ].join('\n\n'),
        'crossPromoEnabled': offerType == 'partner' ||
            offerType == 'partnership' ||
            offerType == 'collaboration',
      },
    );

    final data = response['data'];
    if (data is! Map) return null;
    return B2BOfferModel.fromMap(
      {
        ...Map<String, dynamic>.from(data),
        'title': title,
        'description': description,
        'terms': terms,
        'proposedValue': proposedValue,
        'currency': currency,
        'validUntil': validUntil?.toIso8601String(),
      },
      data['id']?.toString() ?? '',
    );
  }

  static Future<List<B2BOfferModel>> getMyOffers({String? status}) async {
    final response = await BackendApiService.getBusiness(
      '/business/connections',
      queryParameters: {
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    final items = (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((doc) => B2BOfferModel.fromMap(
              Map<String, dynamic>.from(doc),
              (doc)['id']?.toString() ?? '',
            ))
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  static Future<List<B2BOfferModel>> getByBusiness(
    String businessId, {
    String direction = 'all',
    String? status,
  }) async {
    final items = await getMyOffers(status: status);
    return items.where((item) {
      final matchesBusiness = item.senderBusinessId == businessId ||
          item.targetBusinessId == businessId;
      final matchesDirection =
          direction == 'all' || item.direction == direction;
      return matchesBusiness && matchesDirection;
    }).toList();
  }

  static Future<B2BOfferModel?> getById(String offerId) async {
    final items = await getMyOffers();
    for (final item in items) {
      if (item.id == offerId) return item;
    }
    return null;
  }

  static Future<bool> accept(String offerId, {String? responseMessage}) async {
    await BackendApiService.postBusiness(
      '/business/connections/$offerId/respond',
      body: {
        'status': 'accepted',
        if (responseMessage != null && responseMessage.isNotEmpty)
          'notes': responseMessage,
        'crossPromoEnabled': true,
      },
    );
    return true;
  }

  static Future<bool> reject(String offerId, {String? responseMessage}) async {
    await BackendApiService.postBusiness(
      '/business/connections/$offerId/respond',
      body: {
        'status': 'rejected',
        if (responseMessage != null && responseMessage.isNotEmpty)
          'notes': responseMessage,
      },
    );
    return true;
  }

  static Future<bool> block(String offerId, {String? responseMessage}) async {
    await BackendApiService.postBusiness(
      '/business/connections/$offerId/respond',
      body: {
        'status': 'blocked',
        if (responseMessage != null && responseMessage.isNotEmpty)
          'notes': responseMessage,
      },
    );
    return true;
  }

  static Future<bool> cancel(String offerId, {String? reason}) async {
    await BackendApiService.postBusiness(
      '/business/connections/$offerId/cancel',
      body: {
        if (reason != null && reason.isNotEmpty) 'notes': reason,
      },
    );
    return true;
  }

  static Future<int> getPendingCount() async {
    final response =
        await BackendApiService.getBusiness('/business/connections/pending');
    final items = response['data'] as List<dynamic>? ?? const [];
    return items.length;
  }
}
