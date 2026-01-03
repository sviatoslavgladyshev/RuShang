import 'package:shop/models/product_model.dart';
import 'package:shop/services/api_service.dart';

/// Model for a recommendation with score and reasons
class RecommendedBusiness {
  final String id;
  final String title;
  final String? image;
  final String category;
  final double? rating;
  final int? reviewCount;
  final String? address;
  final double score;
  final List<String> reasons;

  RecommendedBusiness({
    required this.id,
    required this.title,
    this.image,
    required this.category,
    this.rating,
    this.reviewCount,
    this.address,
    required this.score,
    required this.reasons,
  });

  factory RecommendedBusiness.fromMap(Map<String, dynamic> map) {
    final scoreValue = map['recommendationScore'] ?? map['partnerScore'] ?? map['similarityScore'] ?? 0.0;
    final score = scoreValue is int ? scoreValue.toDouble() : (scoreValue as num?)?.toDouble() ?? 0.0;
    
    final ratingValue = map['rating'];
    final rating = ratingValue == null 
        ? null 
        : (ratingValue is int ? ratingValue.toDouble() : (ratingValue as num?)?.toDouble());
    
    return RecommendedBusiness(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      image: map['image'] as String?,
      category: map['category'] as String? ?? '',
      rating: rating,
      reviewCount: map['reviewCount'] as int?,
      address: map['address'] as String?,
      score: score,
      reasons: List<String>.from(map['recommendationReasons'] ?? map['partnerReasons'] ?? []),
    );
  }

  /// Convert to BusinessModel for compatibility
  BusinessModel toBusinessModel() {
    return BusinessModel(
      id: id,
      title: title,
      image: image ?? '',
      category: category,
      description: '',
      rating: rating,
      reviewCount: reviewCount,
      address: address,
    );
  }
}

/// Model for trending business
class TrendingBusiness {
  final String id;
  final String title;
  final String? image;
  final String category;
  final double? rating;
  final int? reviewCount;
  final int? requestCount;
  final int? trendingRank;
  final String? trendingReason;

  TrendingBusiness({
    required this.id,
    required this.title,
    this.image,
    required this.category,
    this.rating,
    this.reviewCount,
    this.requestCount,
    this.trendingRank,
    this.trendingReason,
  });

  factory TrendingBusiness.fromMap(Map<String, dynamic> map) {
    final ratingValue = map['rating'];
    final rating = ratingValue == null 
        ? null 
        : (ratingValue is int ? ratingValue.toDouble() : (ratingValue as num?)?.toDouble());
    
    return TrendingBusiness(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      image: map['image'] as String?,
      category: map['category'] as String? ?? '',
      rating: rating,
      reviewCount: map['reviewCount'] as int?,
      requestCount: map['requestCount'] as int?,
      trendingRank: map['trendingRank'] as int?,
      trendingReason: map['trendingReason'] as String?,
    );
  }

  BusinessModel toBusinessModel() {
    return BusinessModel(
      id: id,
      title: title,
      image: image ?? '',
      category: category,
      description: '',
      rating: rating,
      reviewCount: reviewCount,
    );
  }
}

/// Model for recommended service
class RecommendedService {
  final String id;
  final String businessId;
  final String businessName;
  final String? businessImage;
  final String name;
  final String? description;
  final double? price;
  final String? category;

  RecommendedService({
    required this.id,
    required this.businessId,
    required this.businessName,
    this.businessImage,
    required this.name,
    this.description,
    this.price,
    this.category,
  });

  factory RecommendedService.fromMap(Map<String, dynamic> map) {
    return RecommendedService(
      id: map['id'] as String? ?? '',
      businessId: map['businessId'] as String? ?? '',
      businessName: map['businessName'] as String? ?? '',
      businessImage: map['businessImage'] as String?,
      name: map['name'] as String? ?? '',
      description: map['description'] as String?,
      price: (map['price'] as num?)?.toDouble(),
      category: map['category'] as String?,
    );
  }
}

/// Recommendation Service
/// Fetches personalized recommendations from the backend
class RecommendationService {
  /// Get personalized business recommendations for the current user
  static Future<List<RecommendedBusiness>> getForUser({int limit = 10}) async {
    try {
      final response = await ApiService.get(
        '/recommendations/for-user',
        queryParams: {'limit': limit.toString()},
      );

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((item) => RecommendedBusiness.fromMap(item as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting user recommendations: $e');
      return [];
    }
  }

  /// Get B2B partnership recommendations for a business
  static Future<List<RecommendedBusiness>> getForBusiness(String businessId, {int limit = 10}) async {
    try {
      final response = await ApiService.get(
        '/recommendations/for-business/$businessId',
        queryParams: {'limit': limit.toString()},
      );

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((item) => RecommendedBusiness.fromMap(item as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting B2B recommendations: $e');
      return [];
    }
  }

  /// Get trending businesses
  static Future<List<TrendingBusiness>> getTrending({
    String? category,
    int limit = 10,
    int days = 7,
  }) async {
    try {
      final queryParams = <String, String>{
        'limit': limit.toString(),
        'days': days.toString(),
      };
      if (category != null) {
        queryParams['category'] = category;
      }

      final response = await ApiService.get('/recommendations/trending', queryParams: queryParams);

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((item) => TrendingBusiness.fromMap(item as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting trending: $e');
      return [];
    }
  }

  /// Get similar businesses
  static Future<List<RecommendedBusiness>> getSimilar(String businessId, {int limit = 6}) async {
    try {
      final response = await ApiService.get(
        '/recommendations/similar/$businessId',
        queryParams: {'limit': limit.toString()},
      );

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((item) => RecommendedBusiness.fromMap(item as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting similar businesses: $e');
      return [];
    }
  }

  /// Get recommended services for the current user
  static Future<List<RecommendedService>> getRecommendedServices({int limit = 10}) async {
    try {
      final response = await ApiService.get(
        '/recommendations/services',
        queryParams: {'limit': limit.toString()},
      );

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((item) => RecommendedService.fromMap(item as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting recommended services: $e');
      return [];
    }
  }

  /// Convert recommendations to BusinessModels for UI compatibility
  static List<BusinessModel> toBusinessModels(List<RecommendedBusiness> recommendations) {
    return recommendations.map((r) => r.toBusinessModel()).toList();
  }

  /// Convert trending to BusinessModels for UI compatibility
  static List<BusinessModel> trendingToBusinessModels(List<TrendingBusiness> trending) {
    return trending.map((t) => t.toBusinessModel()).toList();
  }
}

