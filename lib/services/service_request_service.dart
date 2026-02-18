import 'dart:async';
import 'package:shop/services/api_service.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

/// Model for a service request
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

  /// Helper to parse timestamp from various formats (Timestamp, Map, String, or null)
  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    
    // If it's already a Timestamp object (from Firestore)
    if (value is Timestamp) {
      return value.toDate();
    }
    
    // If it's a Map (from API JSON response)
    if (value is Map<String, dynamic>) {
      // Check if it's a Firestore timestamp format
      if (value.containsKey('_seconds') || value.containsKey('seconds')) {
        final seconds = (value['_seconds'] ?? value['seconds']) as int?;
        final nanoseconds = (value['_nanoseconds'] ?? value['nanoseconds'] ?? 0) as int;
        if (seconds != null) {
          return DateTime.fromMillisecondsSinceEpoch(
            seconds * 1000 + (nanoseconds ~/ 1000000),
          );
        }
      }
      // If it's an empty map (serverTimestamp placeholder), return null
      if (value.isEmpty) {
        return null;
      }
    }
    
    // If it's a String (ISO format)
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return null;
      }
    }
    
    return null;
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
      status: ServiceRequestStatusExtension.fromString(map['status'] as String? ?? 'pending'),
      statusHistory: (map['statusHistory'] as List<dynamic>?)
          ?.map((e) => Map<String, dynamic>.from(e as Map))
          .toList() ?? [],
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

/// Service Request Service
class ServiceRequestService {
  /// Create a new service request
  static Future<ServiceRequestModel?> create({
    required String businessId,
    String? serviceId,
    required String serviceName,
    String? description,
    String? preferredDate,
    String? preferredTime,
    Map<String, String>? contactInfo,
  }) async {
    try {
      final response = await ApiService.post('/service-requests', body: {
        'businessId': businessId,
        'serviceId': serviceId,
        'serviceName': serviceName,
        'description': description,
        'preferredDate': preferredDate,
        'preferredTime': preferredTime,
        'contactInfo': contactInfo,
      });

      print('Service request response: $response');

      if (response['success'] == true && response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;
        return ServiceRequestModel.fromMap(data, data['id'] ?? '');
      } else {
        final error = response['error'] ?? 'Unknown error';
        print('Service request creation failed: $error');
        throw Exception(error);
      }
    } catch (e) {
      print('Error creating service request: $e');
      rethrow;
    }
  }

  /// Get service requests for the current user
  static Future<List<ServiceRequestModel>> getUserRequests({String? status}) async {
    try {
      final queryParams = <String, String>{'type': 'user'};
      if (status != null) queryParams['status'] = status;

      final response = await ApiService.get('/service-requests', queryParams: queryParams);

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> requestsData = response['data'];
        return requestsData.map((data) {
          return ServiceRequestModel.fromMap(data as Map<String, dynamic>, data['id'] ?? '');
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting user requests: $e');
      return [];
    }
  }

  /// Get service requests for business owner
  static Future<List<ServiceRequestModel>> getBusinessRequests({String? status}) async {
    try {
      final queryParams = <String, String>{'type': 'business'};
      if (status != null) queryParams['status'] = status;

      final response = await ApiService.get('/service-requests', queryParams: queryParams);

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> requestsData = response['data'];
        return requestsData.map((data) {
          return ServiceRequestModel.fromMap(data as Map<String, dynamic>, data['id'] ?? '');
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting business requests: $e');
      return [];
    }
  }

  /// Sample requests used for mock data in bookings surfaces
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
      ServiceRequestModel(
        id: 'sample_req_3',
        businessId: 'biz_001',
        businessOwnerId: 'owner_001',
        businessName: 'My Business',
        businessImage: null,
        serviceId: 'svc_003',
        serviceName: 'Massage 60min',
        description: 'Relaxing full-body massage',
        userId: 'user_003',
        userName: 'Chen Wei',
        userEmail: 'chen@example.com',
        userPhone: '+86 13900000001',
        userImage: null,
        preferredDate: null,
        preferredTime: null,
        scheduledDate: DateFormat('yyyy-MM-dd').format(now),
        scheduledTime: '16:00',
        status: ServiceRequestStatus.inProgress,
        statusHistory: const [],
        estimatedPrice: 188,
        finalPrice: null,
        currency: 'CNY',
        userNotes: null,
        businessNotes: 'Prepare room 2',
        createdAt: now.subtract(const Duration(hours: 5)),
        acceptedAt: now.subtract(const Duration(hours: 2)),
        completedAt: null,
      ),
      ServiceRequestModel(
        id: 'sample_req_4',
        businessId: 'biz_001',
        businessOwnerId: 'owner_001',
        businessName: 'My Business',
        businessImage: null,
        serviceId: 'svc_004',
        serviceName: 'Nail Care',
        description: 'Manicure with gel polish',
        userId: 'user_004',
        userName: 'Daria Petrov',
        userEmail: 'daria@example.com',
        userPhone: '+7 901 234 56 78',
        userImage: null,
        preferredDate: null,
        preferredTime: null,
        scheduledDate: DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 1))),
        scheduledTime: '12:00',
        status: ServiceRequestStatus.completed,
        statusHistory: const [],
        estimatedPrice: 150,
        finalPrice: 150,
        currency: 'CNY',
        userNotes: null,
        businessNotes: null,
        createdAt: now.subtract(const Duration(days: 5)),
        acceptedAt: now.subtract(const Duration(days: 4)),
        completedAt: now.subtract(const Duration(days: 1)),
      ),
      ServiceRequestModel(
        id: 'sample_req_5',
        businessId: 'biz_001',
        businessOwnerId: 'owner_001',
        businessName: 'My Business',
        businessImage: null,
        serviceId: 'svc_005',
        serviceName: 'Makeup Session',
        description: 'Evening makeup for event',
        userId: 'user_005',
        userName: 'Elena Kim',
        userEmail: 'elena@example.com',
        userPhone: '+86 13700000002',
        userImage: null,
        preferredDate: DateFormat('yyyy-MM-dd').format(now.add(const Duration(days: 4))),
        preferredTime: '18:00',
        scheduledDate: null,
        scheduledTime: null,
        status: ServiceRequestStatus.rejected,
        statusHistory: const [],
        estimatedPrice: null,
        finalPrice: null,
        currency: 'CNY',
        userNotes: 'Need quick slot',
        businessNotes: 'No availability on requested time',
        createdAt: now.subtract(const Duration(days: 2)),
        acceptedAt: null,
        completedAt: null,
      ),
      ServiceRequestModel(
        id: 'sample_req_6',
        businessId: 'biz_001',
        businessOwnerId: 'owner_001',
        businessName: 'My Business',
        businessImage: null,
        serviceId: 'svc_006',
        serviceName: 'Hair Coloring',
        description: 'Balayage technique',
        userId: 'user_006',
        userName: 'Fang Li',
        userEmail: 'fang@example.com',
        userPhone: '+86 13600000003',
        userImage: null,
        preferredDate: null,
        preferredTime: null,
        scheduledDate: DateFormat('yyyy-MM-dd').format(now.add(const Duration(days: 3))),
        scheduledTime: '11:00',
        status: ServiceRequestStatus.cancelled,
        statusHistory: const [],
        estimatedPrice: 288,
        finalPrice: null,
        currency: 'CNY',
        userNotes: null,
        businessNotes: 'Client cancelled due to conflict',
        createdAt: now.subtract(const Duration(days: 6)),
        acceptedAt: now.subtract(const Duration(days: 5)),
        completedAt: null,
      ),
    ];

    if (status != null) {
      return samples.where((r) => r.status.value == status).toList();
    }
    return samples;
  }

  /// Accept a service request (business only)
  static Future<bool> accept(String requestId, {
    double? estimatedPrice,
    String? scheduledDate,
    String? scheduledTime,
    String? businessNotes,
  }) async {
    try {
      final response = await ApiService.put('/service-requests/$requestId/accept', body: {
        'estimatedPrice': estimatedPrice,
        'scheduledDate': scheduledDate,
        'scheduledTime': scheduledTime,
        'businessNotes': businessNotes,
      });
      return response['success'] == true;
    } catch (e) {
      print('Error accepting request: $e');
      return false;
    }
  }

  /// Reject a service request (business only)
  static Future<bool> reject(String requestId, {String? reason}) async {
    try {
      final response = await ApiService.put('/service-requests/$requestId/reject', body: {
        'reason': reason,
      });
      return response['success'] == true;
    } catch (e) {
      print('Error rejecting request: $e');
      return false;
    }
  }

  /// Cancel a service request
  static Future<bool> cancel(String requestId, {String? reason}) async {
    try {
      final response = await ApiService.put('/service-requests/$requestId/cancel', body: {
        'reason': reason,
      });
      return response['success'] == true;
    } catch (e) {
      print('Error cancelling request: $e');
      return false;
    }
  }

  /// Start progress (business only)
  static Future<bool> startProgress(String requestId, {String? note}) async {
    try {
      final response = await ApiService.put('/service-requests/$requestId/start', body: {
        'note': note,
      });
      return response['success'] == true;
    } catch (e) {
      print('Error starting progress: $e');
      return false;
    }
  }

  /// Complete a service request (business only)
  static Future<bool> complete(String requestId, {double? finalPrice, String? completionNotes}) async {
    try {
      final response = await ApiService.put('/service-requests/$requestId/complete', body: {
        'finalPrice': finalPrice,
        'completionNotes': completionNotes,
      });
      return response['success'] == true;
    } catch (e) {
      print('Error completing request: $e');
      return false;
    }
  }

  /// Get pending request count for business
  static Future<int> getPendingCount() async {
    try {
      final response = await ApiService.get('/service-requests/pending-count');
      if (response['success'] == true && response['data'] != null) {
        return response['data']['pendingCount'] as int? ?? 0;
      }
      return 0;
    } catch (e) {
      print('Error getting pending count: $e');
      return 0;
    }
  }

  /// Get service requests stream for real-time updates
  /// Get recent requests from user's subcollection (faster, direct Firestore access)
  static Future<List<ServiceRequestModel>> getRecentUserRequests({int limit = 5}) async {
    try {
      final response = await ApiService.get('/service-requests', queryParams: {'type': 'user', 'limit': limit.toString()});
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> requestsData = response['data'];
        return requestsData.map((data) {
          return ServiceRequestModel.fromMap(data as Map<String, dynamic>, data['id'] ?? '');
        }).toList();
      }
      return [];
    } catch (e) {
      print("Error getting recent user requests: $e");
      return [];
    }
  }

  static Stream<List<ServiceRequestModel>> getRequestsStream({String type = 'user', int pollSeconds = 3}) async* {
    while (true) {
      try {
        final response = await ApiService.get('/service-requests', queryParams: {'type': type});
        if (response['success'] == true && response['data'] != null) {
          final List<dynamic> requestsData = response['data'];
          yield requestsData.map((data) => ServiceRequestModel.fromMap(data as Map<String, dynamic>, data['id'] ?? '')).toList();
        } else {
          yield [];
        }
      } catch (e) {
        print('Error polling service requests: $e');
        yield [];
      }
      await Future.delayed(Duration(seconds: pollSeconds));
    }
  }
}

