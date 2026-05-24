import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expandly/models/review_model.dart';
import 'package:expandly/services/firebase_backend_service.dart';

class ReviewService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _reviewsCollection = 'reviews';

  /// Fetch reviews for a specific business.
  ///
  /// Throws [FirebaseException] on Firestore errors.
  static Future<List<ReviewModel>> getReviewsForBusiness(
    String businessId, {
    int? limit,
  }) async {
    Query<Map<String, dynamic>> query = _firestore
        .collection(_reviewsCollection)
        .where('businessId', isEqualTo: businessId)
        .orderBy('createdAt', descending: true);

    if (limit != null) {
      query = query.limit(limit);
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => ReviewModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  /// Fetch all reviews ordered by creation date.
  ///
  /// Throws [FirebaseException] on Firestore errors.
  static Future<List<ReviewModel>> getAllReviews({int? limit}) async {
    Query<Map<String, dynamic>> query = _firestore
        .collection(_reviewsCollection)
        .orderBy('createdAt', descending: true);

    if (limit != null) {
      query = query.limit(limit);
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => ReviewModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  /// Add a new review and atomically update the business rating aggregate.
  ///
  /// Uses a Firestore transaction so that the review write and the business
  /// rating/reviewCount update are either both committed or both rolled back.
  ///
  /// Returns the new review document ID.
  /// Throws [FirebaseException] on Firestore errors or if no user is signed in.
  static Future<String> addReview(ReviewModel review) async {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unauthenticated',
        message: 'You must be signed in to submit a review.',
      );
    }

    final reviewRef = _firestore.collection(_reviewsCollection).doc();
    final businessRef =
        _firestore.collection('businesses').doc(review.businessId);

    await _firestore.runTransaction((transaction) async {
      // Read the business document inside the transaction so the rating
      // aggregate update is consistent with the current Firestore state.
      final businessSnapshot = await transaction.get(businessRef);

      final existingRatingAverage =
          (businessSnapshot.data()?['ratingAverage'] as num?)?.toDouble() ??
          (businessSnapshot.data()?['rating'] as num?)?.toDouble() ??
          0.0;
      final existingRatingCount =
          (businessSnapshot.data()?['ratingCount'] as num?)?.toInt() ??
          (businessSnapshot.data()?['reviewCount'] as num?)?.toInt() ??
          0;

      // Compute the new aggregate incrementally to avoid re-reading all reviews.
      final newCount = existingRatingCount + 1;
      final newAverage = (existingRatingAverage * existingRatingCount +
              review.rating) /
          newCount;
      final roundedAverage =
          double.parse(newAverage.toStringAsFixed(1));

      transaction.set(
        reviewRef,
        {
          ...review.toMap(),
          'authorId': userId,
          'createdAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: false),
      );

      transaction.set(
        businessRef,
        {
          'ratingAverage': roundedAverage,
          'rating': roundedAverage,
          'ratingCount': newCount,
          'reviewCount': newCount,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    });

    return reviewRef.id;
  }

  /// Returns the current rating average for a business, or 0.0 if no reviews
  /// exist or on error.
  ///
  /// Reads the aggregate stored on the business document rather than scanning
  /// the reviews collection, so this is an O(1) Firestore read.
  static Future<double> getAverageRating(String businessId) async {
    final doc =
        await _firestore.collection('businesses').doc(businessId).get();
    if (!doc.exists) return 0.0;
    return (doc.data()?['ratingAverage'] as num?)?.toDouble() ??
        (doc.data()?['rating'] as num?)?.toDouble() ??
        0.0;
  }
}

