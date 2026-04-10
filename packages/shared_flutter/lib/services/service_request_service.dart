import 'dart:async';

import 'package:intl/intl.dart';
import 'package:shop/services/backend_api_service.dart';
import 'package:shop/utils/account_type_manager.dart';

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
  final String? couponId;
  final String? couponCode;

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
    this.couponId,
    this.couponCode,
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
      couponId: map['couponId'] as String?,
      couponCode:
          map['couponCode'] as String? ?? discountSnapshot?['code'] as String?,
    );
  }
}

class ServiceRequestService {
  static Future<ServiceRequestModel?> create({
    required String businessId,
    String? serviceId,
    required String serviceName,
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
        'serviceName': serviceName,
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

  static Future<List<ServiceRequestModel>> getUserRequests(
      {String? status}) async {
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
              (doc as Map)['id']?.toString() ?? '',
            ))
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (status == null) return items;
    return items.where((item) => item.status.value == status).toList();
  }

  static Future<List<ServiceRequestModel>> getBusinessRequests(
      {String? status}) async {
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
              (doc as Map)['id']?.toString() ?? '',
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
