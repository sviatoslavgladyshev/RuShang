import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:expandly/services/firebase_backend_service.dart';

class NotificationModel {
  final String id;
  final String recipientId;
  final String title;
  final String body;
  final String type;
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
      data: Map<String, dynamic>.from(map['data'] as Map? ?? const {}),
      read: map['read'] as bool? ?? false,
      readAt: FirebaseBackendService.parseTimestamp(map['readAt']),
      createdAt: FirebaseBackendService.parseTimestamp(map['createdAt']) ?? DateTime.now(),
    );
  }
}

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        final token = await _messaging.getToken();
        if (token != null) await registerToken(token);
        _messaging.onTokenRefresh.listen(registerToken);
      }
    } catch (_) {
      // Firebase Messaging remains optional at runtime.
    }
  }

  static Future<bool> registerToken(String token) async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) return false;
    await FirebaseBackendService.users.doc(userId).set(
      {
        'notificationTokens': FieldValue.arrayUnion([token]),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    return true;
  }

  static Future<bool> unregisterToken(String token) async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) return false;
    await FirebaseBackendService.users.doc(userId).set(
      {
        'notificationTokens': FieldValue.arrayRemove([token]),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    return true;
  }

  static Future<List<NotificationModel>> getNotifications({
    bool unreadOnly = false,
    int limit = 50,
  }) async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) return [];

    final snapshot = await FirebaseBackendService.notifications
        .where('recipientId', isEqualTo: userId)
        .limit(limit)
        .get();
    final items = snapshot.docs
        .map((doc) => NotificationModel.fromMap(doc.data(), doc.id))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (!unreadOnly) return items;
    return items.where((item) => !item.read).toList();
  }

  static Future<bool> markAsRead(String notificationId) async {
    await FirebaseBackendService.notifications.doc(notificationId).set(
      {
        'read': true,
        'readAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    return true;
  }

  static Future<bool> markAllAsRead() async {
    final items = await getNotifications(unreadOnly: true);
    for (final item in items) {
      await markAsRead(item.id);
    }
    return true;
  }

  static Future<int> getUnreadCount() async {
    final items = await getNotifications(unreadOnly: true);
    return items.length;
  }

  static Future<bool> delete(String notificationId) async {
    await FirebaseBackendService.notifications.doc(notificationId).delete();
    return true;
  }

  static Stream<List<NotificationModel>> getNotificationsStream() {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) return const Stream.empty();

    return FirebaseBackendService.notifications
        .where('recipientId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final items = snapshot.docs
          .map((doc) => NotificationModel.fromMap(doc.data(), doc.id))
          .toList();
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    });
  }

  static void setupForegroundHandler(void Function(RemoteMessage) onMessage) {
    FirebaseMessaging.onMessage.listen(onMessage);
  }

  static void setupBackgroundTapHandler(void Function(RemoteMessage) onMessageTap) {
    FirebaseMessaging.onMessageOpenedApp.listen(onMessageTap);
  }
}
