import 'package:expandly/services/backend_api_service.dart';

class BusinessServiceCatalogModel {
  const BusinessServiceCatalogModel({
    required this.id,
    required this.businessId,
    required this.name,
    required this.price,
    this.durationMinutes = 60,
    required this.currency,
    required this.pricingModel,
    this.ownerId,
    this.description,
    this.isActive = true,
    this.requiresApproval = true,
    this.maxBookingsPerSlot = 1,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String businessId;
  final String name;
  final String? ownerId;
  final String? description;
  final int durationMinutes;
  final double price;
  final String currency;
  final String pricingModel;
  final bool isActive;
  final bool requiresApproval;
  final int maxBookingsPerSlot;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isPerPerson => pricingModel == 'per_person';

  factory BusinessServiceCatalogModel.fromMap(Map<String, dynamic> map) {
    return BusinessServiceCatalogModel(
      id: map['id'] as String? ?? '',
      businessId: map['businessId'] as String? ?? '',
      ownerId: map['ownerId'] as String?,
      name: map['name'] as String? ?? '',
      description: map['description'] as String?,
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 60,
      price: (map['price'] as num?)?.toDouble() ?? 0,
      currency: map['currency'] as String? ?? 'CNY',
      pricingModel: map['pricingModel'] as String? ?? 'per_booking',
      isActive: map['isActive'] as bool? ?? true,
      requiresApproval: map['requiresApproval'] as bool? ?? true,
      maxBookingsPerSlot: (map['maxBookingsPerSlot'] as num?)?.toInt() ?? 1,
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'name': name,
      'description': description,
      'durationMinutes': durationMinutes,
      'price': price,
      'currency': currency,
      'pricingModel': pricingModel,
      'isActive': isActive,
      'requiresApproval': requiresApproval,
      'maxBookingsPerSlot': maxBookingsPerSlot,
    }..removeWhere((key, value) => value == null);
  }
}

class BusinessServiceCatalogService {
  static Future<List<BusinessServiceCatalogModel>> getBusinessServices(
    String businessId,
  ) async {
    final response = await BackendApiService.getClient(
      '/client/businesses/$businessId/services',
    );
    return (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => BusinessServiceCatalogModel.fromMap(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  static Future<List<BusinessServiceCatalogModel>> getOwnedBusinessServices(
    String businessId,
  ) async {
    final response = await BackendApiService.getBusiness(
      '/business/businesses/$businessId/services',
    );
    return (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => BusinessServiceCatalogModel.fromMap(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  static Future<BusinessServiceCatalogModel> createOwnedBusinessService({
    required String businessId,
    required String name,
    required double price,
    String? description,
    String currency = 'CNY',
    String pricingModel = 'per_booking',
    bool isActive = true,
    int durationMinutes = 60,
    bool requiresApproval = true,
    int maxBookingsPerSlot = 1,
  }) async {
    final response = await BackendApiService.postBusiness(
      '/business/businesses/$businessId/services',
      body: {
        'name': name,
        'description': description,
        'durationMinutes': durationMinutes,
        'price': price,
        'currency': currency,
        'pricingModel': pricingModel,
        'isActive': isActive,
        'requiresApproval': requiresApproval,
        'maxBookingsPerSlot': maxBookingsPerSlot,
      }..removeWhere((key, value) => value == null),
    );
    return BusinessServiceCatalogModel.fromMap(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  static Future<BusinessServiceCatalogModel> updateOwnedBusinessService(
    String serviceId,
    Map<String, dynamic> patch,
  ) async {
    final response = await BackendApiService.patchBusiness(
      '/business/services/$serviceId',
      body: patch,
    );
    return BusinessServiceCatalogModel.fromMap(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  static Future<BusinessServiceCatalogModel> setOwnedBusinessServiceActive(
    String serviceId,
    bool isActive,
  ) async {
    final response = await BackendApiService.postBusiness(
      '/business/services/$serviceId/toggle',
      body: {'isActive': isActive},
    );
    return BusinessServiceCatalogModel.fromMap(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }
}
