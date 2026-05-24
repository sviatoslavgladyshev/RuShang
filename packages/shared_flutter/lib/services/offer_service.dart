import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expandly/models/offer_model.dart';

class OfferService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _offersCollection = 'offers';

  /// Fetch all active offers
  static Future<List<OfferModel>> getOffers({int? limit}) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection(_offersCollection)
          .where('isActive', isEqualTo: true)
          .orderBy('order', descending: false);

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return OfferModel.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      debugPrint('Error fetching offers: $e');
      return [];
    }
  }

  /// Fetch a single offer by ID
  static Future<OfferModel?> getOfferById(String offerId) async {
    try {
      final doc = await _firestore
          .collection(_offersCollection)
          .doc(offerId)
          .get();

      if (doc.exists) {
        return OfferModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching offer: $e');
      return null;
    }
  }
}

