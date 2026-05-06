import 'dart:async';
import 'dart:convert';

import 'package:expandly/dev_preview.dart';
import 'package:intl/intl.dart';
import 'package:expandly/services/backend_api_service.dart';
import 'package:expandly/utils/account_type_manager.dart';

/// Compatibility layer over the canonical backend booking API.
enum ServiceRequestStatus {
  pending,
  accepted,
  rejected,
  inProgress,
  completed,
  cancelled,
}

extension ServiceRequestStatusExtension on ServiceRequestStatus {
  String get value {
    switch (this) {
      case ServiceRequestStatus.pending:
        return 'pending';
      case ServiceRequestStatus.accepted:
        return 'accepted';
      case ServiceRequestStatus.rejected:
        return 'rejected';
      case ServiceRequestStatus.inProgress:
        return 'in_progress';
      case ServiceRequestStatus.completed:
        return 'completed';
      case ServiceRequestStatus.cancelled:
        return 'cancelled';
    }
  }

  String get apiValue {
    switch (this) {
      case ServiceRequestStatus.pending:
        return 'pending';
      case ServiceRequestStatus.accepted:
      case ServiceRequestStatus.inProgress:
        return 'confirmed';
      case ServiceRequestStatus.rejected:
        return 'rejected';
      case ServiceRequestStatus.completed:
        return 'completed';
      case ServiceRequestStatus.cancelled:
        return 'cancelled';
    }
  }

  static ServiceRequestStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return ServiceRequestStatus.pending;
      case 'accepted':
      case 'confirmed':
        return ServiceRequestStatus.accepted;
      case 'rejected':
        return ServiceRequestStatus.rejected;
      case 'in_progress':
        return ServiceRequestStatus.inProgress;
      case 'completed':
        return ServiceRequestStatus.completed;
      case 'cancelled':
        return ServiceRequestStatus.cancelled;
      default:
        return ServiceRequestStatus.pending;
    }
  }
}

class BookingPricingModel {
  const BookingPricingModel({
    required this.currency,
    required this.partySize,
    required this.pricingModel,
    required this.baseUnitPrice,
    required this.originalSubtotal,
    required this.discountAmount,
    required this.finalTotal,
    required this.priceSource,
  });

  final String currency;
  final int partySize;
  final String pricingModel;
  final double baseUnitPrice;
  final double originalSubtotal;
  final double discountAmount;
  final double finalTotal;
  final String priceSource;

  factory BookingPricingModel.fromMap(Map<String, dynamic> map) {
    return BookingPricingModel(
      currency: map['currency'] as String? ?? 'CNY',
      partySize: (map['partySize'] as num?)?.toInt() ?? 1,
      pricingModel: map['pricingModel'] as String? ?? 'per_booking',
      baseUnitPrice: (map['unitPrice'] as num?)?.toDouble() ??
          (map['baseUnitPrice'] as num?)?.toDouble() ??
          0,
      originalSubtotal: (map['originalSubtotal'] as num?)?.toDouble() ??
          (map['subtotal'] as num?)?.toDouble() ??
          (map['estimatedPrice'] as num?)?.toDouble() ??
          0,
      discountAmount: (map['discountAmount'] as num?)?.toDouble() ?? 0,
      finalTotal: (map['finalTotal'] as num?)?.toDouble() ??
          (map['finalPrice'] as num?)?.toDouble() ??
          0,
      priceSource: map['priceSource'] as String? ?? 'default',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'currency': currency,
      'partySize': partySize,
      'pricingModel': pricingModel,
      'baseUnitPrice': baseUnitPrice,
      'originalSubtotal': originalSubtotal,
      'discountAmount': discountAmount,
      'finalTotal': finalTotal,
      'priceSource': priceSource,
    };
  }
}

class BookingQuoteModel {
  const BookingQuoteModel({
    required this.pricing,
    this.coupon,
  });

  final BookingPricingModel pricing;
  final Map<String, dynamic>? coupon;

  factory BookingQuoteModel.fromMap(Map<String, dynamic> map) {
    final pricingMap = map['pricing'] is Map
        ? Map<String, dynamic>.from(map['pricing'] as Map)
        : <String, dynamic>{};
    return BookingQuoteModel(
      pricing: BookingPricingModel.fromMap(pricingMap),
      coupon: map['coupon'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(map['coupon'] as Map<String, dynamic>)
          : (map['coupon'] is Map
              ? Map<String, dynamic>.from(map['coupon'] as Map)
              : null),
    );
  }
}

class BookingCheckInModel {
  const BookingCheckInModel({
    required this.status,
    this.token,
    this.issuedAt,
    this.checkedInAt,
    this.checkedInBy,
    this.invalidatedAt,
    this.invalidatedReason,
  });

  final String status;
  final String? token;
  final DateTime? issuedAt;
  final DateTime? checkedInAt;
  final String? checkedInBy;
  final DateTime? invalidatedAt;
  final String? invalidatedReason;

  bool get isPending => status == 'pending';
  bool get isCheckedIn => status == 'checked_in';
  bool get isInvalidated => status == 'invalidated';

  factory BookingCheckInModel.fromMap(Map<String, dynamic>? map) {
    final source = map ?? const <String, dynamic>{};
    return BookingCheckInModel(
      status: source['status'] as String? ?? 'pending',
      token: source['token'] as String?,
      issuedAt: DateTime.tryParse(source['issuedAt']?.toString() ?? ''),
      checkedInAt: DateTime.tryParse(source['checkedInAt']?.toString() ?? ''),
      checkedInBy: source['checkedInBy'] as String?,
      invalidatedAt:
          DateTime.tryParse(source['invalidatedAt']?.toString() ?? ''),
      invalidatedReason: source['invalidatedReason'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'status': status,
      'token': token,
      'issuedAt': issuedAt?.toIso8601String(),
      'checkedInAt': checkedInAt?.toIso8601String(),
      'checkedInBy': checkedInBy,
      'invalidatedAt': invalidatedAt?.toIso8601String(),
      'invalidatedReason': invalidatedReason,
    }..removeWhere((key, value) => value == null);
  }
}

class BookingCheckInResolutionModel {
  const BookingCheckInResolutionModel({
    required this.booking,
    required this.eligible,
    required this.code,
    required this.message,
  });

  final ServiceRequestModel booking;
  final bool eligible;
  final String code;
  final String message;

  factory BookingCheckInResolutionModel.fromMap(Map<String, dynamic> map) {
    final bookingMap = Map<String, dynamic>.from(map['booking'] as Map);
    final eligibility = map['eligibility'] is Map
        ? Map<String, dynamic>.from(map['eligibility'] as Map)
        : const <String, dynamic>{};
    return BookingCheckInResolutionModel(
      booking: ServiceRequestModel.fromMap(
        bookingMap,
        bookingMap['id']?.toString() ?? '',
      ),
      eligible: eligibility['eligible'] as bool? ?? false,
      code: eligibility['code'] as String? ?? 'booking-check-in-unavailable',
      message: eligibility['message'] as String? ?? 'Booking is not eligible.',
    );
  }
}

class ServiceRequestModel {
  final String id;
  final String businessId;
  final String businessOwnerId;
  final String businessName;
  final String? businessImage;
  final String? serviceId;
  final String serviceName;
  final String? description;
  final String userId;
  final String userName;
  final String? userEmail;
  final String? userPhone;
  final String? userImage;
  final String? preferredDate;
  final String? preferredTime;
  final String? scheduledDate;
  final String? scheduledTime;
  final ServiceRequestStatus status;
  final List<Map<String, dynamic>> statusHistory;
  final double? estimatedPrice;
  final double? finalPrice;
  final String currency;
  final String? userNotes;
  final String? businessNotes;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? completedAt;
  final int partySize;
  final BookingPricingModel pricing;
  final double originalSubtotal;
  final double discountAmount;
  final double totalPrice;
  final String? couponId;
  final String? couponCode;
  final String? couponTitle;
  final BookingCheckInModel checkIn;

  ServiceRequestModel({
    required this.id,
    required this.businessId,
    required this.businessOwnerId,
    required this.businessName,
    this.businessImage,
    this.serviceId,
    required this.serviceName,
    this.description,
    required this.userId,
    required this.userName,
    this.userEmail,
    this.userPhone,
    this.userImage,
    this.preferredDate,
    this.preferredTime,
    this.scheduledDate,
    this.scheduledTime,
    required this.status,
    required this.statusHistory,
    this.estimatedPrice,
    this.finalPrice,
    required this.currency,
    this.userNotes,
    this.businessNotes,
    required this.createdAt,
    this.acceptedAt,
    this.completedAt,
    this.partySize = 1,
    required this.pricing,
    required this.originalSubtotal,
    required this.discountAmount,
    required this.totalPrice,
    this.couponId,
    this.couponCode,
    this.couponTitle,
    required this.checkIn,
  });

  static DateTime? _parseDate(dynamic value) {
    final raw = value?.toString() ?? '';
    if (raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  factory ServiceRequestModel.fromMap(Map<String, dynamic> map, String id) {
    final discountSnapshot = map['discountSnapshot'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(
            map['discountSnapshot'] as Map<String, dynamic>)
        : null;
    final appliedCoupon = map['appliedCoupon'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(
            map['appliedCoupon'] as Map<String, dynamic>)
        : discountSnapshot;
    final pricingMap = map['pricing'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(map['pricing'] as Map<String, dynamic>)
        : (map['pricing'] is Map
            ? Map<String, dynamic>.from(map['pricing'] as Map)
            : <String, dynamic>{
                'currency': discountSnapshot?['currency'] as String? ??
                    map['currency'] as String? ??
                    'CNY',
                'partySize': (map['partySize'] as num?)?.toInt() ?? 1,
                'pricingModel': map['pricingModel'] as String? ?? 'per_booking',
                'originalSubtotal':
                    (map['originalSubtotal'] as num?)?.toDouble() ??
                        (map['estimatedPrice'] as num?)?.toDouble() ??
                        0,
                'discountAmount':
                    (map['discountAmount'] as num?)?.toDouble() ?? 0,
                'finalTotal': (map['finalTotal'] as num?)?.toDouble() ??
                    (map['finalPrice'] as num?)?.toDouble() ??
                    0,
              });
    final pricing = BookingPricingModel.fromMap(pricingMap);
    final checkIn = BookingCheckInModel.fromMap(
      map['checkIn'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(map['checkIn'] as Map<String, dynamic>)
          : (map['checkIn'] is Map
              ? Map<String, dynamic>.from(map['checkIn'] as Map)
              : null),
    );

    return ServiceRequestModel(
      id: id,
      businessId: map['businessId'] as String? ?? '',
      businessOwnerId: map['businessOwnerId'] as String? ?? '',
      businessName: map['businessName'] as String? ?? '',
      businessImage: map['businessImage'] as String?,
      serviceId: map['serviceId'] as String?,
      serviceName: map['serviceName'] as String? ?? 'Reservation',
      description: map['description'] as String? ?? map['notes'] as String?,
      userId: map['userId'] as String? ?? map['clientUserId'] as String? ?? '',
      userName:
          map['userName'] as String? ?? map['clientName'] as String? ?? '',
      userEmail: map['userEmail'] as String? ?? map['clientEmail'] as String?,
      userPhone: map['userPhone'] as String? ?? map['clientPhone'] as String?,
      userImage: map['userImage'] as String? ?? map['clientImage'] as String?,
      preferredDate:
          map['preferredDate'] as String? ?? map['bookingDate'] as String?,
      preferredTime:
          map['preferredTime'] as String? ?? map['bookingTime'] as String?,
      scheduledDate:
          map['scheduledDate'] as String? ?? map['bookingDate'] as String?,
      scheduledTime:
          map['scheduledTime'] as String? ?? map['bookingTime'] as String?,
      status: ServiceRequestStatusExtension.fromString(
        map['status'] as String? ?? 'pending',
      ),
      statusHistory: (map['statusHistory'] as List<dynamic>? ?? const [])
          .map((entry) => Map<String, dynamic>.from(entry as Map))
          .toList(),
      estimatedPrice: (map['estimatedPrice'] as num?)?.toDouble(),
      finalPrice: (map['finalPrice'] as num?)?.toDouble(),
      currency: discountSnapshot?['currency'] as String? ??
          map['currency'] as String? ??
          'CNY',
      userNotes: map['userNotes'] as String? ?? map['notes'] as String?,
      businessNotes: map['businessNotes'] as String?,
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
      acceptedAt:
          _parseDate(map['confirmedAt']) ?? _parseDate(map['acceptedAt']),
      completedAt: _parseDate(map['completedAt']),
      partySize: (map['partySize'] as num?)?.toInt() ?? 1,
      pricing: pricing,
      originalSubtotal: pricing.originalSubtotal,
      discountAmount: pricing.discountAmount,
      totalPrice: pricing.finalTotal,
      couponId: map['couponId'] as String?,
      couponCode:
          map['couponCode'] as String? ?? discountSnapshot?['code'] as String?,
      couponTitle: appliedCoupon?['title'] as String?,
      checkIn: checkIn,
    );
  }
}

class BookingCheckInPayload {
  const BookingCheckInPayload({
    required this.type,
    required this.bookingId,
    required this.token,
  });

  final String type;
  final String bookingId;
  final String token;

  factory BookingCheckInPayload.fromJsonString(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('Unsupported QR payload');
    }
    final map = Map<String, dynamic>.from(decoded);
    final type = map['type']?.toString() ?? '';
    final bookingId = map['bookingId']?.toString() ?? '';
    final token = map['token']?.toString() ?? '';
    if (type != 'booking_checkin' || bookingId.isEmpty || token.isEmpty) {
      throw const FormatException('Unsupported QR payload');
    }
    return BookingCheckInPayload(
      type: type,
      bookingId: bookingId,
      token: token,
    );
  }

  String toJsonString() {
    return jsonEncode({
      'type': type,
      'bookingId': bookingId,
      'token': token,
    });
  }
}

class ServiceRequestService {
  static Future<ServiceRequestModel?> create({
    required String businessId,
    String? serviceId,
    String? serviceName,
    String? description,
    String? preferredDate,
    String? preferredTime,
    Map<String, String>? contactInfo,
    int partySize = 2,
    String? couponId,
    String? couponCode,
  }) async {
    final response = await BackendApiService.postClient(
      '/client/bookings',
      body: {
        'businessId': businessId,
        'serviceId': serviceId,
        if (serviceName != null) 'serviceName': serviceName,
        'bookingDate': preferredDate,
        'bookingTime': preferredTime,
        'notes': description,
        'partySize': partySize,
        'couponId': couponId,
        'couponCode': couponCode,
        'source': 'client_app',
        if (contactInfo != null) 'contactInfo': contactInfo,
      }..removeWhere((key, value) => value == null),
    );

    final data = response['data'];
    if (data is! Map) return null;
    return ServiceRequestModel.fromMap(
      Map<String, dynamic>.from(data),
      data['id']?.toString() ?? '',
    );
  }

  static Future<BookingQuoteModel> quote({
    required String businessId,
    String? serviceId,
    int partySize = 1,
    String? couponId,
    String? couponCode,
  }) async {
    final response = await BackendApiService.postClient(
      '/client/bookings/quote',
      body: {
        'businessId': businessId,
        'serviceId': serviceId,
        'partySize': partySize,
        'couponId': couponId,
        'couponCode': couponCode,
      }..removeWhere((key, value) => value == null),
    );
    return BookingQuoteModel.fromMap(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  static Future<List<ServiceRequestModel>> getUserRequests(
      {String? status}) async {
    if (isDevPreviewMode()) {
      return getSampleRequests(status: status);
    }

    final response = await BackendApiService.getClient(
      '/client/bookings',
      queryParameters: {
        if (status != null && status.isNotEmpty) 'status': _statusToApi(status),
      },
    );
    final items = (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((doc) => ServiceRequestModel.fromMap(
              Map<String, dynamic>.from(doc),
              (doc)['id']?.toString() ?? '',
            ))
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (status == null) return items;
    return items.where((item) => item.status.value == status).toList();
  }

  static Future<List<ServiceRequestModel>> getBusinessRequests(
      {String? status}) async {
    if (isDevPreviewMode()) {
      return getSampleRequests(status: status);
    }

    final response = await BackendApiService.getBusiness(
      '/business/bookings',
      queryParameters: {
        if (status != null && status.isNotEmpty) 'status': _statusToApi(status),
      },
    );
    final items = (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((doc) => ServiceRequestModel.fromMap(
              Map<String, dynamic>.from(doc),
              (doc)['id']?.toString() ?? '',
            ))
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (status == null) return items;
    return items.where((item) => item.status.value == status).toList();
  }

  /// Sample requests used for design-time previews.
  static List<ServiceRequestModel> getSampleRequests({String? status}) {
    final now = DateTime.now();
    final samples = [
      ServiceRequestModel(
        id: 'sample_req_1',
        businessId: 'biz_001',
        businessOwnerId: 'owner_001',
        businessName: 'My Business',
        businessImage: null,
        serviceId: 'svc_001',
        serviceName: 'Reservation',
        description: 'Window table if possible',
        userId: 'user_001',
        userName: 'Alice Zhang',
        userEmail: 'alice@example.com',
        userPhone: '+86 13800000000',
        userImage: null,
        preferredDate: DateFormat('yyyy-MM-dd').format(now),
        preferredTime: '14:30',
        scheduledDate: DateFormat('yyyy-MM-dd').format(now),
        scheduledTime: '14:30',
        status: ServiceRequestStatus.pending,
        statusHistory: const [],
        estimatedPrice: null,
        finalPrice: null,
        currency: 'CNY',
        userNotes: 'Prefer afternoon slot',
        businessNotes: null,
        createdAt: now.subtract(const Duration(days: 1)),
        acceptedAt: null,
        completedAt: null,
        partySize: 2,
        pricing: const BookingPricingModel(
          currency: 'CNY',
          partySize: 2,
          pricingModel: 'per_person',
          baseUnitPrice: 100,
          originalSubtotal: 200,
          discountAmount: 0,
          finalTotal: 200,
          priceSource: 'sample',
        ),
        originalSubtotal: 200,
        discountAmount: 0,
        totalPrice: 200,
        checkIn: const BookingCheckInModel(status: 'pending', token: 'sample'),
      ),
      ServiceRequestModel(
        id: 'sample_req_2',
        businessId: 'biz_001',
        businessOwnerId: 'owner_001',
        businessName: 'My Business',
        businessImage: null,
        serviceId: 'svc_002',
        serviceName: 'Reservation',
        description: 'Birthday dinner',
        userId: 'user_002',
        userName: 'Boris Ivanov',
        userEmail: 'boris@example.com',
        userPhone: '+7 900 000 00 00',
        userImage: null,
        preferredDate:
            DateFormat('yyyy-MM-dd').format(now.add(const Duration(days: 1))),
        preferredTime: '10:00',
        scheduledDate:
            DateFormat('yyyy-MM-dd').format(now.add(const Duration(days: 1))),
        scheduledTime: '10:00',
        status: ServiceRequestStatus.accepted,
        statusHistory: const [],
        estimatedPrice: null,
        finalPrice: null,
        currency: 'CNY',
        userNotes: null,
        businessNotes: 'Bring membership card',
        createdAt: now.subtract(const Duration(days: 3)),
        acceptedAt: now.subtract(const Duration(days: 1)),
        completedAt: null,
        partySize: 4,
        pricing: const BookingPricingModel(
          currency: 'CNY',
          partySize: 4,
          pricingModel: 'per_person',
          baseUnitPrice: 120,
          originalSubtotal: 480,
          discountAmount: 80,
          finalTotal: 400,
          priceSource: 'sample',
        ),
        originalSubtotal: 480,
        discountAmount: 80,
        totalPrice: 400,
        couponCode: 'WELCOME',
        couponTitle: 'Welcome Discount',
        checkIn:
            const BookingCheckInModel(status: 'checked_in', token: 'sample'),
      ),
    ];

    if (status == null) return samples;
    return samples.where((item) => item.status.value == status).toList();
  }

  static Future<bool> accept(
    String requestId, {
    double? estimatedPrice,
    String? scheduledDate,
    String? scheduledTime,
    String? businessNotes,
  }) {
    return _updateStatus(
      requestId,
      status: ServiceRequestStatus.accepted,
      extra: {
        'estimatedPrice': estimatedPrice,
        'scheduledDate': scheduledDate,
        'scheduledTime': scheduledTime,
        'notes': businessNotes,
      },
    );
  }

  static Future<bool> reject(String requestId, {String? reason}) {
    return _updateStatus(
      requestId,
      status: ServiceRequestStatus.rejected,
      extra: {'notes': reason},
    );
  }

  static Future<bool> cancel(String requestId, {String? reason}) async {
    if (AccountTypeManager.isBusiness()) {
      return _updateStatus(
        requestId,
        status: ServiceRequestStatus.cancelled,
        extra: {'cancellationReason': reason, 'notes': reason},
      );
    }

    await BackendApiService.postClient(
      '/client/bookings/$requestId/cancel',
      body: {
        if (reason != null && reason.isNotEmpty) 'cancellationReason': reason,
      },
    );
    return true;
  }

  static Future<BookingCheckInResolutionModel> resolveCheckIn({
    required String bookingId,
    required String token,
  }) async {
    final response = await BackendApiService.postBusiness(
      '/business/bookings/check-in/resolve',
      body: {
        'bookingId': bookingId,
        'token': token,
      },
    );
    return BookingCheckInResolutionModel.fromMap(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  static Future<ServiceRequestModel> confirmCheckIn({
    required String bookingId,
    required String token,
  }) async {
    final response = await BackendApiService.postBusiness(
      '/business/bookings/$bookingId/check-in',
      body: {'token': token},
    );
    return ServiceRequestModel.fromMap(
      Map<String, dynamic>.from(response['data'] as Map),
      (response['data'] as Map)['id']?.toString() ?? bookingId,
    );
  }

  static Future<bool> startProgress(String requestId, {String? note}) {
    return _updateStatus(
      requestId,
      status: ServiceRequestStatus.accepted,
      extra: {'notes': note},
    );
  }

  static Future<bool> complete(
    String requestId, {
    double? finalPrice,
    String? completionNotes,
  }) {
    return _updateStatus(
      requestId,
      status: ServiceRequestStatus.completed,
      extra: {
        'finalPrice': finalPrice,
        'notes': completionNotes,
      },
    );
  }

  static Future<bool> _updateStatus(
    String requestId, {
    required ServiceRequestStatus status,
    Map<String, dynamic>? extra,
  }) async {
    await BackendApiService.postBusiness(
      '/business/bookings/$requestId/status',
      body: {
        'status': status.apiValue,
        ...?extra,
      }..removeWhere((key, value) => value == null),
    );
    return true;
  }

  static Future<int> getPendingCount() async {
    final items =
        await getBusinessRequests(status: ServiceRequestStatus.pending.value);
    return items.length;
  }

  static Future<List<ServiceRequestModel>> getRecentUserRequests(
      {int limit = 5}) async {
    final items = await getUserRequests();
    return items.take(limit).toList();
  }

  static Stream<List<ServiceRequestModel>> getRequestsStream(
      {String type = 'user'}) async* {
    yield await _loadRequestsByType(type: type);
    yield* Stream.periodic(const Duration(seconds: 30)).asyncMap(
      (_) => _loadRequestsByType(type: type),
    );
  }

  static Future<List<ServiceRequestModel>> _loadRequestsByType(
      {required String type}) {
    return type == 'business' ? getBusinessRequests() : getUserRequests();
  }

  static String _statusToApi(String status) {
    switch (status) {
      case 'accepted':
      case 'in_progress':
        return 'confirmed';
      default:
        return status;
    }
  }
}
