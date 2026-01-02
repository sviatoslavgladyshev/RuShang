import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shop/services/api_service.dart';

/// Model for a notification
class NotificationModel {
  final String id;
  final String recipientId;
  final String title;
  final String body;
  final String type; // 'chat', 'service_request', 'system', 'promotion'
  final Map<String, dynamic> data;
  final bool read;
  final DateTime? readAt;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.recipientId,
    required this.title,
    required this.body,
    required this.type,
    required this.data,
    required this.read,
    this.readAt,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map, String id) {
    return NotificationModel(
      id: id,
      recipientId: map['recipientId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      type: map['type'] as String? ?? 'system',
      data: Map<String, dynamic>.from(map['data'] as Map? ?? {}),
      read: map['read'] as bool? ?? false,
      readAt: (map['readAt'] as Timestamp?)?.toDate(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

/// Notification Service
class NotificationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  /// Initialize notifications
  static Future<void> initialize() async {
    // Request permission
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Get FCM token and register it
      final token = await _messaging.getToken();
      if (token != null) {
        await registerToken(token);
      }

      // Listen for token refresh
      _messaging.onTokenRefresh.listen((newToken) {
        registerToken(newToken);
      });
    }
  }

  /// Register FCM token
  static Future<bool> registerToken(String token) async {
    try {
      final response = await ApiService.post('/notifications/register-token', body: {
        'token': token,
      });
      return response['success'] == true;
    } catch (e) {
      print('Error registering token: $e');
      return false;
    }
  }

  /// Unregister FCM token
  static Future<bool> unregisterToken(String token) async {
    try {
      final response = await ApiService.post('/notifications/unregister-token', body: {
        'token': token,
      });
      return response['success'] == true;
    } catch (e) {
      print('Error unregistering token: $e');
      return false;
    }
  }

  /// Get notifications for current user
  static Future<List<NotificationModel>> getNotifications({bool unreadOnly = false, int limit = 50}) async {
    try {
      final queryParams = <String, String>{
        'limit': limit.toString(),
      };
      if (unreadOnly) {
        queryParams['unreadOnly'] = 'true';
      }

      final response = await ApiService.get('/notifications', queryParams: queryParams);

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> notificationsData = response['data'];
        return notificationsData.map((data) {
          return NotificationModel.fromMap(data as Map<String, dynamic>, data['id'] ?? '');
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error getting notifications: $e');
      return [];
    }
  }

  /// Mark notification as read
  static Future<bool> markAsRead(String notificationId) async {
    try {
      final response = await ApiService.put('/notifications/$notificationId/read');
      return response['success'] == true;
    } catch (e) {
      print('Error marking as read: $e');
      return false;
    }
  }

  /// Mark all notifications as read
  static Future<bool> markAllAsRead() async {
    try {
      final response = await ApiService.put('/notifications/read-all');
      return response['success'] == true;
    } catch (e) {
      print('Error marking all as read: $e');
      return false;
    }
  }

  /// Get unread notification count
  static Future<int> getUnreadCount() async {
    try {
      final response = await ApiService.get('/notifications/unread-count');
      if (response['success'] == true && response['data'] != null) {
        return response['data']['unreadCount'] as int? ?? 0;
      }
      return 0;
    } catch (e) {
      print('Error getting unread count: $e');
      return 0;
    }
  }

  /// Delete a notification
  static Future<bool> delete(String notificationId) async {
    try {
      final response = await ApiService.delete('/notifications/$notificationId');
      return response['success'] == true;
    } catch (e) {
      print('Error deleting notification: $e');
      return false;
    }
  }

  /// Get notifications stream for real-time updates
  static Stream<List<NotificationModel>> getNotificationsStream() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return Stream.value([]);

    return _firestore
        .collection('notifications')
        .where('recipientId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return NotificationModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Handle foreground messages
  static void setupForegroundHandler(void Function(RemoteMessage) onMessage) {
    FirebaseMessaging.onMessage.listen(onMessage);
  }

  /// Handle background message tap
  static void setupBackgroundTapHandler(void Function(RemoteMessage) onMessageTap) {
    FirebaseMessaging.onMessageOpenedApp.listen(onMessageTap);
  }
}

