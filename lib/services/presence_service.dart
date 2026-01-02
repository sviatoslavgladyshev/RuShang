import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shop/services/api_service.dart';

/// Service for managing user online status and presence
class PresenceService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static Timer? _heartbeatTimer;
  static bool _isInitialized = false;

  /// Initialize presence tracking
  /// Call this when the app starts
  static Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;

    // Set online when app starts
    await goOnline();

    // Start heartbeat timer (every 2 minutes)
    _startHeartbeat();
  }

  /// Set user as online
  static Future<void> goOnline() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    try {
      await ApiService.put('/users/me/online');
    } catch (e) {
      print('Error going online: $e');
    }
  }

  /// Set user as offline
  /// Call this when app goes to background or closes
  static Future<void> goOffline() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    try {
      await ApiService.put('/users/me/offline');
    } catch (e) {
      print('Error going offline: $e');
    }
  }

  /// Send heartbeat to keep online status active
  static Future<void> _sendHeartbeat() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    try {
      await ApiService.put('/users/me/heartbeat');
    } catch (e) {
      print('Error sending heartbeat: $e');
    }
  }

  /// Start the heartbeat timer
  static void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(minutes: 2), (_) {
      _sendHeartbeat();
    });
  }

  /// Stop the heartbeat timer
  static void stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  /// Dispose of resources
  static void dispose() {
    stopHeartbeat();
    goOffline();
    _isInitialized = false;
  }

  /// Get user's online status
  static Future<OnlineStatus?> getUserOnlineStatus(String userId) async {
    try {
      final response = await ApiService.get('/users/$userId/online-status');
      if (response['success'] == true && response['data'] != null) {
        return OnlineStatus.fromMap(response['data']);
      }
      return null;
    } catch (e) {
      print('Error getting user online status: $e');
      return null;
    }
  }

  /// Get business's online status
  static Future<OnlineStatus?> getBusinessOnlineStatus(String businessId) async {
    try {
      final response = await ApiService.get('/businesses/$businessId/online-status');
      if (response['success'] == true && response['data'] != null) {
        return OnlineStatus.fromMap(response['data']);
      }
      return null;
    } catch (e) {
      print('Error getting business online status: $e');
      return null;
    }
  }

  /// Stream user's online status for real-time updates
  static Stream<OnlineStatus?> streamUserOnlineStatus(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      final data = doc.data()!;
      return OnlineStatus(
        isOnline: data['isOnline'] as bool? ?? false,
        lastSeenAt: (data['lastSeenAt'] as Timestamp?)?.toDate(),
      );
    });
  }

  /// Stream business's online status for real-time updates
  static Stream<OnlineStatus?> streamBusinessOnlineStatus(String businessId) {
    return _firestore
        .collection('businesses')
        .doc(businessId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      final data = doc.data()!;
      return OnlineStatus(
        isOnline: data['isOnline'] as bool? ?? false,
        lastSeenAt: (data['lastSeenAt'] as Timestamp?)?.toDate(),
      );
    });
  }
}

/// Model for online status
class OnlineStatus {
  final bool isOnline;
  final DateTime? lastSeenAt;

  OnlineStatus({
    required this.isOnline,
    this.lastSeenAt,
  });

  factory OnlineStatus.fromMap(Map<String, dynamic> map) {
    DateTime? lastSeen;
    if (map['lastSeenAt'] != null) {
      if (map['lastSeenAt'] is Timestamp) {
        lastSeen = (map['lastSeenAt'] as Timestamp).toDate();
      } else if (map['lastSeenAt'] is Map) {
        final seconds = map['lastSeenAt']['_seconds'] as int?;
        if (seconds != null) {
          lastSeen = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
        }
      }
    }

    return OnlineStatus(
      isOnline: map['isOnline'] as bool? ?? false,
      lastSeenAt: lastSeen,
    );
  }

  /// Get human-readable last seen text
  String get lastSeenText {
    if (isOnline) return 'Online';
    if (lastSeenAt == null) return 'Offline';

    final now = DateTime.now();
    final difference = now.difference(lastSeenAt!);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return 'Long time ago';
    }
  }
}

