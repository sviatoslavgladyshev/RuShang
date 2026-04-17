import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expandly/models/review_model.dart';

class ReviewService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _reviewsCollection = 'reviews';

  /// Fetch reviews for a specific business
  static Future<List<ReviewModel>> getReviewsForBusiness(String businessId, {int? limit}) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection(_reviewsCollection)
          .where('businessId', isEqualTo: businessId)
          .orderBy('createdAt', descending: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return ReviewModel.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      print('Error fetching reviews: $e');
      return [];
    }
  }

  /// Fetch all reviews (for demo/testing)
  static Future<List<ReviewModel>> getAllReviews({int? limit}) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection(_reviewsCollection)
          .orderBy('createdAt', descending: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return ReviewModel.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      print('Error fetching all reviews: $e');
      return [];
    }
  }

  /// Add a new review
  static Future<String?> addReview(ReviewModel review) async {
    try {
      final docRef = await _firestore.collection(_reviewsCollection).add(review.toMap());
      
      // Update business rating and review count
      await _updateBusinessRating(review.businessId);
      
      return docRef.id;
    } catch (e) {
      print('Error adding review: $e');
      return null;
    }
  }

  /// Update business rating based on all reviews
  static Future<void> _updateBusinessRating(String businessId) async {
    try {
      final reviews = await getReviewsForBusiness(businessId);
      
      if (reviews.isEmpty) return;

      final totalRating = reviews.fold<double>(0, (sum, review) => sum + review.rating);
      final averageRating = totalRating / reviews.length;

      await _firestore.collection('businesses').doc(businessId).update({
        'rating': double.parse(averageRating.toStringAsFixed(1)),
        'reviewCount': reviews.length,
      });
    } catch (e) {
      print('Error updating business rating: $e');
    }
  }

  /// Get average rating for a business
  static Future<double> getAverageRating(String businessId) async {
    try {
      final reviews = await getReviewsForBusiness(businessId);
      
      if (reviews.isEmpty) return 0.0;

      final totalRating = reviews.fold<double>(0, (sum, review) => sum + review.rating);
      return totalRating / reviews.length;
    } catch (e) {
      print('Error getting average rating: $e');
      return 0.0;
    }
  }
}

