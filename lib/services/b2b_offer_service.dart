import 'package:shop/services/api_service.dart';

/// Model for B2B offers between businesses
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
  final String offerType; // partnership, collaboration, wholesale, referral, service, other
  final String title;
  final String? description;
  final String? terms;
  final double? proposedValue;
  final String currency;
  final DateTime? validUntil;
  final String status; // pending, accepted, rejected, expired, cancelled
  final String? responseMessage;
  final DateTime? respondedAt;
  final DateTime createdAt;
  final String direction; // incoming or outgoing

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
      validUntil: map['validUntil'] != null
          ? DateTime.tryParse(map['validUntil'].toString())
          : null,
      status: map['status'] as String? ?? 'pending',
      responseMessage: map['responseMessage'] as String?,
      respondedAt: map['respondedAt'] != null
          ? DateTime.tryParse(map['respondedAt'].toString())
          : null,
      createdAt: _parseDateTime(map['createdAt']),
      direction: map['direction'] as String? ?? 'incoming',
    );
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    if (value is Map) {
      // Handle Firestore timestamp format
      final seconds = value['_seconds'] as int?;
      if (seconds != null) {
        return DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
      }
    }
    return DateTime.now();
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

/// Available offer types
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

/// B2B Offer Service
class B2BOfferService {
  /// Create a new B2B offer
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
    try {
      final response = await ApiService.post('/b2b-offers', body: {
        'senderBusinessId': senderBusinessId,
        'targetBusinessId': targetBusinessId,
        'offerType': offerType,
        'title': title,
        'description': description,
        'terms': terms,
        'proposedValue': proposedValue,
        'currency': currency,
        'validUntil': validUntil?.toIso8601String(),
      });

      if (response['success'] == true && response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;
        return B2BOfferModel.fromMap(data, data['id'] ?? '');
      }
      return null;
    } catch (e) {
      print('Error creating B2B offer: $e');
      return null;
    }
  }

  /// Get all B2B offers for the current user
  static Future<List<B2BOfferModel>> getMyOffers({String? status}) async {
    try {
      final queryParams = <String, String>{};
      if (status != null) queryParams['status'] = status;

      final response = await ApiService.get('/b2b-offers', queryParams: queryParams);

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> offersData = response['data'];
        return offersData.map((data) {
          return B2BOfferModel.fromMap(data as Map<String, dynamic>, data['id'] ?? '');
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting B2B offers: $e');
      return [];
    }
  }

  /// Get B2B offers for a specific business
  static Future<List<B2BOfferModel>> getByBusiness(
    String businessId, {
    String direction = 'all',
    String? status,
  }) async {
    try {
      final queryParams = <String, String>{
        'direction': direction,
      };
      if (status != null) queryParams['status'] = status;

      final response = await ApiService.get(
        '/b2b-offers/business/$businessId',
        queryParams: queryParams,
      );

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> offersData = response['data'];
        return offersData.map((data) {
          return B2BOfferModel.fromMap(data as Map<String, dynamic>, data['id'] ?? '');
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting B2B offers for business: $e');
      return [];
    }
  }

  /// Get a specific B2B offer
  static Future<B2BOfferModel?> getById(String offerId) async {
    try {
      final response = await ApiService.get('/b2b-offers/$offerId');

      if (response['success'] == true && response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;
        return B2BOfferModel.fromMap(data, data['id'] ?? '');
      }
      return null;
    } catch (e) {
      print('Error getting B2B offer: $e');
      return null;
    }
  }

  /// Accept a B2B offer
  static Future<bool> accept(String offerId, {String? responseMessage}) async {
    try {
      final response = await ApiService.put(
        '/b2b-offers/$offerId/accept',
        body: {'responseMessage': responseMessage},
      );
      return response['success'] == true;
    } catch (e) {
      print('Error accepting B2B offer: $e');
      return false;
    }
  }

  /// Reject a B2B offer
  static Future<bool> reject(String offerId, {String? responseMessage}) async {
    try {
      final response = await ApiService.put(
        '/b2b-offers/$offerId/reject',
        body: {'responseMessage': responseMessage},
      );
      return response['success'] == true;
    } catch (e) {
      print('Error rejecting B2B offer: $e');
      return false;
    }
  }

  /// Cancel a B2B offer
  static Future<bool> cancel(String offerId, {String? reason}) async {
    try {
      final response = await ApiService.put(
        '/b2b-offers/$offerId/cancel',
        body: {'reason': reason},
      );
      return response['success'] == true;
    } catch (e) {
      print('Error cancelling B2B offer: $e');
      return false;
    }
  }

  /// Get pending offer count
  static Future<int> getPendingCount() async {
    try {
      final response = await ApiService.get('/b2b-offers/pending-count');
      if (response['success'] == true && response['data'] != null) {
        return response['data']['pendingCount'] as int? ?? 0;
      }
      return 0;
    } catch (e) {
      print('Error getting pending B2B offer count: $e');
      return 0;
    }
  }
}

