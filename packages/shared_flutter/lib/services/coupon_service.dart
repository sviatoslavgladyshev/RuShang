import 'package:expandly/dev_preview.dart';
import 'package:expandly/services/backend_api_service.dart';
import 'package:expandly/services/service_request_service.dart';

class CouponModel {
  const CouponModel({
    required this.id,
    required this.businessId,
    required this.title,
    required this.code,
    required this.type,
    required this.value,
    this.description,
    this.minimumSpend,
    this.minimumBookingRequirement,
    this.validFrom,
    this.validUntil,
    this.totalRedemptionLimit,
    this.perUserRedemptionLimit,
    this.usageCount = 0,
    this.isActive = true,
    this.isPublic = true,
    this.status = 'active',
    this.firstTimeCustomerOnly = false,
    this.applicableServiceIds = const <String>[],
    this.conditions = const <String, dynamic>{},
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.deletedBy,
  });

  final String id;
  final String businessId;
  final String title;
  final String? description;
  final String code;
  final String type;
  final double value;
  final double? minimumSpend;
  final int? minimumBookingRequirement;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final int? totalRedemptionLimit;
  final int? perUserRedemptionLimit;
  final int usageCount;
  final bool isActive;
  final bool isPublic;
  final String status;
  final bool firstTimeCustomerOnly;
  final List<String> applicableServiceIds;
  final Map<String, dynamic> conditions;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final String? deletedBy;

  factory CouponModel.fromMap(Map<String, dynamic> map) {
    return CouponModel(
      id: map['id'] as String? ?? '',
      businessId: map['businessId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String?,
      code: map['code'] as String? ?? '',
      type: map['type'] as String? ?? 'percentage',
      value: (map['value'] as num?)?.toDouble() ?? 0,
      minimumSpend: (map['minimumSpend'] as num?)?.toDouble(),
      minimumBookingRequirement:
          (map['minimumBookingRequirement'] as num?)?.toInt(),
      validFrom: DateTime.tryParse(map['validFrom']?.toString() ?? ''),
      validUntil: DateTime.tryParse(map['validUntil']?.toString() ?? ''),
      totalRedemptionLimit: (map['totalRedemptionLimit'] as num?)?.toInt(),
      perUserRedemptionLimit: (map['perUserRedemptionLimit'] as num?)?.toInt(),
      usageCount: (map['usageCount'] as num?)?.toInt() ?? 0,
      isActive: map['isActive'] as bool? ?? true,
      isPublic: map['isPublic'] as bool? ?? true,
      status: map['status'] as String? ?? 'active',
      firstTimeCustomerOnly: map['firstTimeCustomerOnly'] as bool? ?? false,
      applicableServiceIds: (map['applicableServiceIds'] as List<dynamic>? ??
              map['applicableServices'] as List<dynamic>? ??
              const [])
          .map((item) => item.toString())
          .where((item) => item.trim().isNotEmpty)
          .toList(),
      conditions: map['conditions'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(map['conditions'] as Map<String, dynamic>)
          : const <String, dynamic>{},
      createdBy: map['createdBy'] as String?,
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? ''),
      deletedAt: DateTime.tryParse(map['deletedAt']?.toString() ?? ''),
      deletedBy: map['deletedBy'] as String?,
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'businessId': businessId,
      'title': title,
      'description': description,
      'code': code,
      'type': type,
      'value': value,
      'minimumSpend': minimumSpend,
      'minimumBookingRequirement': minimumBookingRequirement,
      'validFrom': validFrom?.toIso8601String(),
      'validUntil': validUntil?.toIso8601String(),
      'totalRedemptionLimit': totalRedemptionLimit,
      'perUserRedemptionLimit': perUserRedemptionLimit,
      'isActive': isActive,
      'isPublic': isPublic,
      'firstTimeCustomerOnly': firstTimeCustomerOnly,
      'applicableServiceIds': applicableServiceIds,
      'conditions': conditions,
    }..removeWhere((key, value) => value == null);
  }
}

class CouponService {
  static List<CouponModel> _previewCoupons({String? businessId}) {
    final now = DateTime.now();
    return [
      CouponModel(
        id: 'preview-coupon-1',
        businessId: businessId ?? 'preview-business-1',
        title: 'Lunch 20% Off',
        description: 'Valid for weekday lunch reservations.',
        code: 'LUNCH20',
        type: 'percentage',
        value: 20,
        validFrom: now.subtract(const Duration(days: 5)),
        validUntil: now.add(const Duration(days: 20)),
        usageCount: 12,
      ),
      CouponModel(
        id: 'preview-coupon-2',
        businessId: businessId ?? 'preview-business-2',
        title: '¥80 Welcome Discount',
        description: 'For first-time customers only.',
        code: 'WELCOME80',
        type: 'fixed',
        value: 80,
        minimumSpend: 300,
        validFrom: now.subtract(const Duration(days: 2)),
        validUntil: now.add(const Duration(days: 14)),
        usageCount: 5,
        firstTimeCustomerOnly: true,
      ),
    ];
  }

  static Future<List<CouponModel>> getBusinessCoupons(
    String businessId, {
    bool publicOnly = true,
  }) async {
    if (isDevPreviewMode()) {
      return _previewCoupons(businessId: businessId);
    }

    final response = publicOnly
        ? await BackendApiService.getClient(
            '/client/businesses/$businessId/coupons')
        : await BackendApiService.getBusiness(
            '/business/businesses/$businessId/coupons',
          );
    return (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => CouponModel.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  static Future<List<CouponModel>> getMyCoupons({String? businessId}) async {
    if (isDevPreviewMode()) {
      return _previewCoupons(businessId: businessId);
    }

    final response = await BackendApiService.getBusiness(
      '/business/coupons',
      queryParameters: {
        if (businessId != null) 'businessId': businessId,
      },
    );
    return (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => CouponModel.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  static Future<CouponModel> createCoupon(CouponModel coupon) async {
    final response = await BackendApiService.postBusiness(
      '/business/coupons',
      body: coupon.toPayload(),
    );
    return CouponModel.fromMap(Map<String, dynamic>.from(response['data']));
  }

  static Future<CouponModel> updateCoupon(
    String couponId,
    Map<String, dynamic> patch,
  ) async {
    final response = await BackendApiService.patchBusiness(
      '/business/coupons/$couponId',
      body: patch,
    );
    return CouponModel.fromMap(Map<String, dynamic>.from(response['data']));
  }

  static Future<void> setCouponActive(String couponId, bool isActive) async {
    await BackendApiService.postBusiness(
      '/business/coupons/$couponId/toggle',
      body: {'isActive': isActive},
    );
  }

  static Future<void> deleteCoupon(String couponId) async {
    await BackendApiService.deleteBusiness('/business/coupons/$couponId');
  }

  static Future<CouponModel> validateCoupon({
    required String businessId,
    String? couponId,
    String? couponCode,
    int partySize = 1,
    double? subtotal,
    String? serviceId,
  }) async {
    final response = await BackendApiService.postClient(
      '/client/coupons/validate',
      body: {
        'businessId': businessId,
        'couponId': couponId,
        'couponCode': couponCode,
        'partySize': partySize,
        'subtotal': subtotal,
        'serviceId': serviceId,
      }..removeWhere((key, value) => value == null),
    );
    final data = Map<String, dynamic>.from(response['data'] as Map);
    final couponData = data['coupon'] is Map
        ? Map<String, dynamic>.from(data['coupon'] as Map)
        : data;
    return CouponModel.fromMap(couponData);
  }

  static Future<BookingQuoteModel> quoteCoupon({
    required String businessId,
    String? couponId,
    String? couponCode,
    int partySize = 1,
    String? serviceId,
  }) {
    return ServiceRequestService.quote(
      businessId: businessId,
      couponId: couponId,
      couponCode: couponCode,
      partySize: partySize,
      serviceId: serviceId,
    );
  }
}
