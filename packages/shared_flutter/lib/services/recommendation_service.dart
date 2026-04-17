import 'package:expandly/models/product_model.dart';
import 'package:expandly/services/business_service.dart';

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

  factory RecommendedBusiness.fromBusinessModel(
    BusinessModel business, {
    required double score,
    required List<String> reasons,
  }) {
    return RecommendedBusiness(
      id: business.id ?? '',
      title: business.title,
      image: business.image,
      category: business.category,
      rating: business.rating,
      reviewCount: business.reviewCount,
      address: business.address,
      score: score,
      reasons: reasons,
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
      address: address,
    );
  }
}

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

  factory TrendingBusiness.fromBusinessModel(BusinessModel business, int index) {
    return TrendingBusiness(
      id: business.id ?? '',
      title: business.title,
      image: business.image,
      category: business.category,
      rating: business.rating,
      reviewCount: business.reviewCount,
      requestCount: business.reviewCount,
      trendingRank: index + 1,
      trendingReason: business.isPopular ? 'popular' : 'recommended',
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
}

class RecommendationService {
  static Future<List<RecommendedBusiness>> getForUser({int limit = 10}) async {
    final businesses = await BusinessService.getRecommendedBusinesses(limit: limit * 2);
    return businesses
        .take(limit)
        .map(
          (business) => RecommendedBusiness.fromBusinessModel(
            business,
            score: (business.rating ?? 0) * 20 + (business.reviewCount ?? 0) / 10,
            reasons: [
              if (business.isRecommended) 'recommended',
              if (business.isPopular) 'popular',
              if ((business.rating ?? 0) >= 4.5) 'high_rating',
            ],
          ),
        )
        .toList();
  }

  static Future<List<RecommendedBusiness>> getForBusiness(
    String businessId, {
    int limit = 10,
  }) async {
    final target = await BusinessService.getBusinessById(businessId);
    final businesses = await BusinessService.getBusinesses(limit: 200);
    final filtered = businesses.where((business) {
      if (business.id == null || business.id == businessId) return false;
      if (target == null) return true;
      return business.category != target.category || business.ownerId != target.ownerId;
    }).toList()
      ..sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));

    return filtered.take(limit).map((business) {
      final score = (business.rating ?? 0) * 20 + (business.reviewCount ?? 0) / 10;
      return RecommendedBusiness.fromBusinessModel(
        business,
        score: score,
        reasons: [
          if (target != null && business.category != target.category) 'complementary_category',
          if (business.isPopular) 'popular',
        ],
      );
    }).toList();
  }

  static Future<List<TrendingBusiness>> getTrending({
    String? category,
    int limit = 10,
    int days = 7,
  }) async {
    final businesses = await BusinessService.getBusinesses(limit: limit * 5);
    final filtered = businesses.where((business) {
      return category == null || business.category == category;
    }).toList()
      ..sort((a, b) {
        final ratingCompare = (b.rating ?? 0).compareTo(a.rating ?? 0);
        if (ratingCompare != 0) return ratingCompare;
        return (b.reviewCount ?? 0).compareTo(a.reviewCount ?? 0);
      });

    return filtered.take(limit).toList().asMap().entries.map((entry) {
      return TrendingBusiness.fromBusinessModel(entry.value, entry.key);
    }).toList();
  }

  static Future<List<RecommendedBusiness>> getSimilar(
    String businessId, {
    int limit = 6,
  }) async {
    final target = await BusinessService.getBusinessById(businessId);
    if (target == null) return [];

    final businesses = await BusinessService.getBusinesses(category: target.category, limit: limit * 3);
    return businesses
        .where((business) => business.id != businessId)
        .take(limit)
        .map(
          (business) => RecommendedBusiness.fromBusinessModel(
            business,
            score: (business.rating ?? 0) * 20 + (business.reviewCount ?? 0) / 10,
            reasons: ['same_category'],
          ),
        )
        .toList();
  }

  static Future<List<RecommendedService>> getRecommendedServices({int limit = 10}) async {
    final businesses = await BusinessService.getRecommendedBusinesses(limit: limit);
    return businesses.map((business) {
      return RecommendedService(
        id: business.id ?? '',
        businessId: business.id ?? '',
        businessName: business.title,
        businessImage: business.image,
        name: business.title,
        description: business.description,
        category: business.category,
      );
    }).toList();
  }

  static List<BusinessModel> toBusinessModels(List<RecommendedBusiness> recommendations) {
    return recommendations.map((recommendation) => recommendation.toBusinessModel()).toList();
  }

  static List<BusinessModel> trendingToBusinessModels(List<TrendingBusiness> trending) {
    return trending.map((business) => business.toBusinessModel()).toList();
  }
}
