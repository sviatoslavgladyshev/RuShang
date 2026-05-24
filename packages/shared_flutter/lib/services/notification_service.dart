import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expandly/app/product_context.dart';
import 'package:expandly/firebase_options.dart';
import 'package:expandly/services/firebase_backend_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  await NotificationService.handleBackgroundMessage(message);
}

enum NotificationOpenSource {
  foreground,
  background,
  terminated,
  localForeground,
}

enum NotificationTriggerType {
  bookingRequestReceived,
  bookingConfirmed,
  bookingRejected,
  chatMessageReceived,
}

class NotificationOpenEvent {
  const NotificationOpenEvent({
    required this.source,
    required this.data,
    this.message,
  });

  final NotificationOpenSource source;
  final Map<String, dynamic> data;
  final RemoteMessage? message;
}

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
      createdAt: FirebaseBackendService.parseTimestamp(map['createdAt']) ??
          DateTime.now(),
    );
  }
}

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  static final StreamController<NotificationOpenEvent> _openEvents =
      StreamController<NotificationOpenEvent>.broadcast();

  static const String _androidForegroundChannelId =
      'expandly_foreground_notifications';
  static StreamSubscription<String>? _tokenRefreshSubscription;
  static StreamSubscription<RemoteMessage>? _foregroundSubscription;
  static StreamSubscription<RemoteMessage>? _openedSubscription;
  static bool _appLaunchInitialized = false;
  static bool _localNotificationsInitialized = false;

  static Stream<NotificationOpenEvent> get openEvents => _openEvents.stream;

  static Future<void> initializeAppLaunchHandling() async {
    if (_appLaunchInitialized) return;
    _appLaunchInitialized = true;

    try {
      FirebaseMessaging.onBackgroundMessage(
        firebaseMessagingBackgroundHandler,
      );
      await _requestPermissions();
      await _initializeLocalNotifications();
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: false,
        badge: false,
        sound: false,
      );

      _foregroundSubscription ??=
          FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      _openedSubscription ??=
          FirebaseMessaging.onMessageOpenedApp.listen(_handleOpenedMessage);
      _tokenRefreshSubscription ??=
          _messaging.onTokenRefresh.listen(registerToken);

      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        _openEvents.add(
          NotificationOpenEvent(
            source: NotificationOpenSource.terminated,
            data: Map<String, dynamic>.from(initialMessage.data),
            message: initialMessage,
          ),
        );
      }
    } catch (_) {
      // FCM is optional at runtime; app launch should not fail without it.
    }
  }

  static Future<void> initialize() async {
    await initializeAppLaunchHandling();
    await registerCurrentToken();
  }

  static Future<void> handleBackgroundMessage(RemoteMessage message) async {
    // Remote notification display is handled by the platform while the app is
    // backgrounded. This hook keeps the background isolate registered for
    // future background-side work.
  }

  static Future<bool> registerCurrentToken() async {
    try {
      final token = await _messaging.getToken();
      if (token == null || token.isEmpty) return false;
      return registerToken(token);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> registerToken(String token) async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null || token.isEmpty) return false;
    await FirebaseBackendService.users.doc(userId).set(
      {
        'fcmToken': token,
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
        'notificationTokens': FieldValue.arrayUnion([token]),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    return true;
  }

  static Future<bool> unregisterToken(String token) async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null || token.isEmpty) return false;
    await FirebaseBackendService.users.doc(userId).set(
      {
        'fcmToken': FieldValue.delete(),
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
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

  static void setupBackgroundTapHandler(
    void Function(RemoteMessage) onMessageTap,
  ) {
    FirebaseMessaging.onMessageOpenedApp.listen(onMessageTap);
  }

  static Future<String> createBookingRequestReceivedNotification({
    required String businessOwnerId,
    required String bookingId,
    required String businessId,
    required String title,
    required String body,
  }) {
    return createNotificationDocument(
      recipientId: businessOwnerId,
      title: title,
      body: body,
      type: NotificationTriggerType.bookingRequestReceived.name,
      data: {
        'bookingId': bookingId,
        'businessId': businessId,
      },
    );
  }

  static Future<String> createBookingStatusNotification({
    required String userId,
    required String bookingId,
    required String businessId,
    required String status,
    required String title,
    required String body,
  }) {
    final triggerType = status == 'rejected'
        ? NotificationTriggerType.bookingRejected
        : NotificationTriggerType.bookingConfirmed;
    return createNotificationDocument(
      recipientId: userId,
      title: title,
      body: body,
      type: triggerType.name,
      data: {
        'bookingId': bookingId,
        'businessId': businessId,
        'status': status,
      },
    );
  }

  static Future<String> createChatMessageNotification({
    required String recipientId,
    required String chatId,
    required String messageId,
    required String senderId,
    required String title,
    required String body,
  }) {
    return createNotificationDocument(
      recipientId: recipientId,
      title: title,
      body: body,
      type: NotificationTriggerType.chatMessageReceived.name,
      data: {
        'chatId': chatId,
        'messageId': messageId,
        'senderId': senderId,
      },
    );
  }

  static Future<String> createNotificationDocument({
    required String recipientId,
    required String title,
    required String body,
    required String type,
    Map<String, dynamic> data = const {},
  }) async {
    final ref = FirebaseBackendService.notifications.doc();
    await ref.set({
      'recipientId': recipientId,
      'title': title,
      'body': body,
      'type': type,
      'data': data,
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  static Future<void> _requestPermissions() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (kIsWeb) return;
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> _initializeLocalNotifications() async {
    if (_localNotificationsInitialized || kIsWeb) return;

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
      macOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _localNotifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: _handleLocalNotificationResponse,
      onDidReceiveBackgroundNotificationResponse:
          notificationTapBackgroundHandler,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          AndroidNotificationChannel(
            _androidForegroundChannelId,
            ProductContext.appTitle,
            importance: Importance.high,
          ),
        );

    _localNotificationsInitialized = true;
  }

  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    _openEvents.add(
      NotificationOpenEvent(
        source: NotificationOpenSource.foreground,
        data: Map<String, dynamic>.from(message.data),
        message: message,
      ),
    );
    await _showForegroundLocalNotification(message);
  }

  static void _handleOpenedMessage(RemoteMessage message) {
    _openEvents.add(
      NotificationOpenEvent(
        source: NotificationOpenSource.background,
        data: Map<String, dynamic>.from(message.data),
        message: message,
      ),
    );
  }

  static Future<void> _showForegroundLocalNotification(
    RemoteMessage message,
  ) async {
    if (kIsWeb) return;
    final title = message.notification?.title ?? _stringData(message, 'title');
    final body = message.notification?.body ?? _stringData(message, 'body');
    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return;
    }

    await _initializeLocalNotifications();
    await _localNotifications.show(
      id: message.hashCode,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _androidForegroundChannelId,
          ProductContext.appTitle,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
        macOS: const DarwinNotificationDetails(),
      ),
      payload: jsonEncode(message.data),
    );
  }

  static String? _stringData(RemoteMessage message, String key) {
    final value = message.data[key];
    return value is String ? value : null;
  }

  static void _handleLocalNotificationResponse(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;
    final decoded = jsonDecode(payload);
    if (decoded is! Map) return;
    _openEvents.add(
      NotificationOpenEvent(
        source: NotificationOpenSource.localForeground,
        data: Map<String, dynamic>.from(decoded),
      ),
    );
  }
}

@pragma('vm:entry-point')
void notificationTapBackgroundHandler(NotificationResponse response) {
  NotificationService._handleLocalNotificationResponse(response);
}
