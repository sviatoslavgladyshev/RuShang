import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/services/firebase_backend_service.dart';
import 'package:shop/services/user_service.dart';

/// Status of a service request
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

  static ServiceRequestStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return ServiceRequestStatus.pending;
      case 'accepted':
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
  });

  static DateTime? _parseTimestamp(dynamic value) {
    return FirebaseBackendService.parseTimestamp(value);
  }

  factory ServiceRequestModel.fromMap(Map<String, dynamic> map, String id) {
    return ServiceRequestModel(
      id: id,
      businessId: map['businessId'] as String? ?? '',
      businessOwnerId: map['businessOwnerId'] as String? ?? '',
      businessName: map['businessName'] as String? ?? '',
      businessImage: map['businessImage'] as String?,
      serviceId: map['serviceId'] as String?,
      serviceName: map['serviceName'] as String? ?? 'Service',
      description: map['description'] as String?,
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? '',
      userEmail: map['userEmail'] as String?,
      userPhone: map['userPhone'] as String?,
      userImage: map['userImage'] as String?,
      preferredDate: map['preferredDate'] as String?,
      preferredTime: map['preferredTime'] as String?,
      scheduledDate: map['scheduledDate'] as String?,
      scheduledTime: map['scheduledTime'] as String?,
      status: ServiceRequestStatusExtension.fromString(
        map['status'] as String? ?? 'pending',
      ),
      statusHistory: (map['statusHistory'] as List<dynamic>?)
              ?.map((entry) => Map<String, dynamic>.from(entry as Map))
              .toList() ??
          const [],
      estimatedPrice: (map['estimatedPrice'] as num?)?.toDouble(),
      finalPrice: (map['finalPrice'] as num?)?.toDouble(),
      currency: map['currency'] as String? ?? 'CNY',
      userNotes: map['userNotes'] as String?,
      businessNotes: map['businessNotes'] as String?,
      createdAt: _parseTimestamp(map['createdAt']) ?? DateTime.now(),
      acceptedAt: _parseTimestamp(map['acceptedAt']),
      completedAt: _parseTimestamp(map['completedAt']),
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
  }) async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) {
      throw Exception('Authentication required');
    }

    final user = await UserService.getUserData();
    final business = await BusinessService.getBusinessById(businessId);
    if (business == null) {
      throw Exception('Business not found');
    }

    final doc = FirebaseBackendService.serviceRequests.doc();
    final payload = <String, dynamic>{
      'businessId': businessId,
      'businessOwnerId': business.ownerId ?? '',
      'businessName': business.title,
      'businessImage': business.image,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'description': description,
      'userId': userId,
      'userName': user?['businessName'] as String? ??
          user?['firstName'] as String? ??
          FirebaseBackendService.auth.currentUser?.displayName ??
          'User',
      'userEmail': contactInfo?['email'] ?? user?['email'],
      'userPhone': contactInfo?['phone'] ?? user?['phone'],
      'userImage': user?['profileImageUrl'],
      'preferredDate': preferredDate,
      'preferredTime': preferredTime,
      'status': ServiceRequestStatus.pending.value,
      'statusHistory': [
        {
          'status': ServiceRequestStatus.pending.value,
          'note': 'created',
          'createdAt': DateTime.now().toIso8601String(),
        },
      ],
      'currency': 'CNY',
      'userNotes': description,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }..removeWhere((_, value) => value == null);

    await doc.set(payload);
    return ServiceRequestModel.fromMap(
      {
        ...payload,
        'createdAt': DateTime.now().toIso8601String(),
      },
      doc.id,
    );
  }

  static Future<List<ServiceRequestModel>> getUserRequests({String? status}) async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) return [];

    final snapshot = await FirebaseBackendService.serviceRequests
        .where('userId', isEqualTo: userId)
        .get();

    final items = snapshot.docs
        .map((doc) => ServiceRequestModel.fromMap(doc.data(), doc.id))
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (status == null) return items;
    return items.where((item) => item.status.value == status).toList();
  }

  static Future<List<ServiceRequestModel>> getBusinessRequests({String? status}) async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) return [];

    final snapshot = await FirebaseBackendService.serviceRequests
        .where('businessOwnerId', isEqualTo: userId)
        .get();

    final items = snapshot.docs
        .map((doc) => ServiceRequestModel.fromMap(doc.data(), doc.id))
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
        serviceName: 'Haircut',
        description: 'Basic haircut with style',
        userId: 'user_001',
        userName: 'Alice Zhang',
        userEmail: 'alice@example.com',
        userPhone: '+86 13800000000',
        userImage: null,
        preferredDate: DateFormat('yyyy-MM-dd').format(now),
        preferredTime: '14:30',
        scheduledDate: DateFormat('yyyy-MM-dd').format(now),
        scheduledTime: '15:00',
        status: ServiceRequestStatus.pending,
        statusHistory: const [],
        estimatedPrice: 88,
        finalPrice: null,
        currency: 'CNY',
        userNotes: 'Prefer afternoon slot',
        businessNotes: null,
        createdAt: now.subtract(const Duration(days: 1)),
        acceptedAt: null,
        completedAt: null,
      ),
      ServiceRequestModel(
        id: 'sample_req_2',
        businessId: 'biz_001',
        businessOwnerId: 'owner_001',
        businessName: 'My Business',
        businessImage: null,
        serviceId: 'svc_002',
        serviceName: 'Facial Treatment',
        description: 'Deep cleansing and hydration',
        userId: 'user_002',
        userName: 'Boris Ivanov',
        userEmail: 'boris@example.com',
        userPhone: '+7 900 000 00 00',
        userImage: null,
        preferredDate: DateFormat('yyyy-MM-dd').format(now.add(const Duration(days: 1))),
        preferredTime: '10:00',
        scheduledDate: DateFormat('yyyy-MM-dd').format(now.add(const Duration(days: 1))),
        scheduledTime: '10:30',
        status: ServiceRequestStatus.accepted,
        statusHistory: const [],
        estimatedPrice: 120,
        finalPrice: null,
        currency: 'CNY',
        userNotes: null,
        businessNotes: 'Bring membership card',
        createdAt: now.subtract(const Duration(days: 3)),
        acceptedAt: now.subtract(const Duration(days: 1)),
        completedAt: null,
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
        'businessNotes': businessNotes,
        'acceptedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  static Future<bool> reject(String requestId, {String? reason}) {
    return _updateStatus(
      requestId,
      status: ServiceRequestStatus.rejected,
      extra: {'businessNotes': reason},
    );
  }

  static Future<bool> cancel(String requestId, {String? reason}) {
    return _updateStatus(
      requestId,
      status: ServiceRequestStatus.cancelled,
      extra: {'businessNotes': reason},
    );
  }

  static Future<bool> startProgress(String requestId, {String? note}) {
    return _updateStatus(
      requestId,
      status: ServiceRequestStatus.inProgress,
      extra: {'businessNotes': note},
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
        'businessNotes': completionNotes,
        'completedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  static Future<bool> _updateStatus(
    String requestId, {
    required ServiceRequestStatus status,
    Map<String, dynamic>? extra,
  }) async {
    final ref = FirebaseBackendService.serviceRequests.doc(requestId);
    final snapshot = await ref.get();
    if (!snapshot.exists) return false;

    final current = snapshot.data()!;
    final history = (current['statusHistory'] as List<dynamic>?)
            ?.map((entry) => Map<String, dynamic>.from(entry as Map))
            .toList() ??
        <Map<String, dynamic>>[];
    history.add({
      'status': status.value,
      'note': extra?['businessNotes'] ?? extra?['note'],
      'createdAt': DateTime.now().toIso8601String(),
    });

    await ref.set(
      {
        'status': status.value,
        'statusHistory': history,
        'updatedAt': FieldValue.serverTimestamp(),
        ...?extra,
      }..removeWhere((_, value) => value == null),
      SetOptions(merge: true),
    );

    return true;
  }

  static Future<int> getPendingCount() async {
    final items = await getBusinessRequests(status: ServiceRequestStatus.pending.value);
    return items.length;
  }

  static Future<List<ServiceRequestModel>> getRecentUserRequests({int limit = 5}) async {
    final items = await getUserRequests();
    return items.take(limit).toList();
  }

  static Stream<List<ServiceRequestModel>> getRequestsStream({String type = 'user'}) {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) {
      return const Stream.empty();
    }

    final query = type == 'business'
        ? FirebaseBackendService.serviceRequests.where('businessOwnerId', isEqualTo: userId)
        : FirebaseBackendService.serviceRequests.where('userId', isEqualTo: userId);

    return query.snapshots().map((snapshot) {
      final items = snapshot.docs
          .map((doc) => ServiceRequestModel.fromMap(doc.data(), doc.id))
          .toList();
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    });
  }
}
