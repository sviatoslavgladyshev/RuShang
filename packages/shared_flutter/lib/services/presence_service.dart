import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expandly/services/firebase_backend_service.dart';

class PresenceService {
  static Timer? _heartbeatTimer;
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized || FirebaseBackendService.currentUserId == null) return;
    _isInitialized = true;
    await goOnline();
    _startHeartbeat();
  }

  static Future<void> goOnline() async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) return;
    await FirebaseBackendService.users.doc(userId).set(
      {
        'isOnline': true,
        'lastSeenAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    final businesses = await FirebaseBackendService.getBusinessesForOwner(userId);
    for (final business in businesses) {
      if (business.id != null) {
        await FirebaseBackendService.businesses.doc(business.id!).set(
          {
            'isOnline': true,
            'lastSeenAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }
    }
  }

  static Future<void> goOffline() async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) return;
    await FirebaseBackendService.users.doc(userId).set(
      {
        'isOnline': false,
        'lastSeenAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    final businesses = await FirebaseBackendService.getBusinessesForOwner(userId);
    for (final business in businesses) {
      if (business.id != null) {
        await FirebaseBackendService.businesses.doc(business.id!).set(
          {
            'isOnline': false,
            'lastSeenAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }
    }
  }

  static Future<void> _sendHeartbeat() async {
    await goOnline();
  }

  static void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(minutes: 2), (_) {
      _sendHeartbeat();
    });
  }

  static void stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  static void dispose() {
    stopHeartbeat();
    unawaited(goOffline());
    _isInitialized = false;
  }

  static Future<OnlineStatus?> getUserOnlineStatus(String userId) async {
    final doc = await FirebaseBackendService.users.doc(userId).get();
    if (!doc.exists) return null;
    return OnlineStatus.fromMap(doc.data()!);
  }

  static Future<OnlineStatus?> getBusinessOnlineStatus(String businessId) async {
    final doc = await FirebaseBackendService.businesses.doc(businessId).get();
    if (!doc.exists) return null;
    return OnlineStatus.fromMap(doc.data()!);
  }

  static Stream<OnlineStatus?> streamUserOnlineStatus(String userId) {
    return FirebaseBackendService.users.doc(userId).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) return null;
      return OnlineStatus.fromMap(snapshot.data()!);
    });
  }

  static Stream<OnlineStatus?> streamBusinessOnlineStatus(String businessId) {
    return FirebaseBackendService.businesses.doc(businessId).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) return null;
      return OnlineStatus.fromMap(snapshot.data()!);
    });
  }
}

class OnlineStatus {
  final bool isOnline;
  final DateTime? lastSeenAt;

  OnlineStatus({
    required this.isOnline,
    this.lastSeenAt,
  });

  factory OnlineStatus.fromMap(Map<String, dynamic> map) {
    return OnlineStatus(
      isOnline: map['isOnline'] as bool? ?? false,
      lastSeenAt: FirebaseBackendService.parseTimestamp(map['lastSeenAt']),
    );
  }

  String get lastSeenText {
    if (isOnline) return 'Online';
    if (lastSeenAt == null) return 'Offline';

    final difference = DateTime.now().difference(lastSeenAt!);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return 'Long time ago';
  }
}
