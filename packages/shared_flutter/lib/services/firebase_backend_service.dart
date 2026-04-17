import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:expandly/models/product_model.dart';

class FirebaseBackendService {
  static final FirebaseAuth auth = FirebaseAuth.instance;
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get users =>
      firestore.collection('users');
  static CollectionReference<Map<String, dynamic>> get businesses =>
      firestore.collection('businesses');
  static CollectionReference<Map<String, dynamic>> get bookings =>
      firestore.collection('bookings');
  static CollectionReference<Map<String, dynamic>> get serviceRequests =>
      firestore.collection('serviceRequests');
  static CollectionReference<Map<String, dynamic>> get coupons =>
      firestore.collection('coupons');
  static CollectionReference<Map<String, dynamic>> get favorites =>
      firestore.collection('favorites');
  static CollectionReference<Map<String, dynamic>> get availabilitySchedules =>
      firestore.collection('availabilitySchedules');
  static CollectionReference<Map<String, dynamic>> get businessConnections =>
      firestore.collection('businessConnections');
  static CollectionReference<Map<String, dynamic>> get businessOffers =>
      firestore.collection('businessOffers');
  static CollectionReference<Map<String, dynamic>> get b2bOffers =>
      firestore.collection('b2bOffers');
  static CollectionReference<Map<String, dynamic>> get chats =>
      firestore.collection('chats');
  static CollectionReference<Map<String, dynamic>> get notifications =>
      firestore.collection('notifications');

  static String? get currentUserId => auth.currentUser?.uid;

  static CollectionReference<Map<String, dynamic>> messagesForChat(
          String chatId) =>
      chats.doc(chatId).collection('messages');

  static DateTime? parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    if (value is Map<String, dynamic>) {
      final seconds = (value['_seconds'] ?? value['seconds']) as int?;
      final nanoseconds =
          (value['_nanoseconds'] ?? value['nanoseconds'] ?? 0) as int;
      if (seconds != null) {
        return DateTime.fromMillisecondsSinceEpoch(
          seconds * 1000 + (nanoseconds ~/ 1000000),
        );
      }
      if (value.isEmpty) return null;
    }
    return null;
  }

  static Future<Map<String, dynamic>?> getCurrentUserData() async {
    final userId = currentUserId;
    if (userId == null) return null;
    return getUserDataById(userId);
  }

  static Future<Map<String, dynamic>?> getUserDataById(String userId) async {
    final doc = await users.doc(userId).get();
    if (!doc.exists) return null;
    return <String, dynamic>{
      'id': doc.id,
      ...doc.data()!,
    };
  }

  static Future<BusinessModel?> getBusinessById(String businessId) async {
    final doc = await businesses.doc(businessId).get();
    if (!doc.exists) return null;
    return BusinessModel.fromMap(doc.data()!, doc.id);
  }

  static Future<List<BusinessModel>> getBusinessesForOwner(
      String ownerId) async {
    final snapshot =
        await businesses.where('ownerId', isEqualTo: ownerId).get();
    final items = snapshot.docs
        .map((doc) => BusinessModel.fromMap(doc.data(), doc.id))
        .toList();
    items
        .sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return items;
  }

  static Future<BusinessModel?> getPrimaryBusinessForOwner(
      String ownerId) async {
    final items = await getBusinessesForOwner(ownerId);
    if (items.isEmpty) return null;
    return items.first;
  }
}
