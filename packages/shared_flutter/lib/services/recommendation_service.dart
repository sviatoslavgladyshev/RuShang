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
  static String _normalizeCategory(String? value) {
    if (value == null) return '';
    final normalized = value
        .toLowerCase()
        .trim()
        .replaceAll('&', 'and')
        .replaceAll(RegExp(r'[^a-z0-9а-яё]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (normalized.isEmpty) return '';
    if (normalized == 'all' || normalized == 'all categories') return 'all';
    if (normalized.contains('entertain') || normalized.contains('развлеч')) {
      return 'entertainment';
    }
    if (normalized.contains('restaurant') ||
        normalized.contains('food') ||
        normalized.contains('еда')) {
      return 'restaurants';
    }
    if (normalized.contains('service') || normalized.contains('услуг')) {
      return 'services';
    }
    if (normalized.contains('shop') ||
        normalized.contains('store') ||
        normalized.contains('магаз')) {
      return 'shops';
    }
    if (normalized.contains('business') || normalized.contains('бизнес')) {
      return 'businesses';
    }
    if (normalized.contains('education') || normalized.contains('образова')) {
      return 'education';
    }
    if (normalized.contains('health') ||
        normalized.contains('medical') ||
        normalized.contains('здоров')) {
      return 'health';
    }
    if (normalized.contains('sport') || normalized.contains('спорт')) {
      return 'sports';
    }
    if (normalized.contains('beauty') || normalized.contains('красот')) {
      return 'beauty';
    }
    if (normalized.contains('legal') || normalized.contains('юрид')) {
      return 'legal services';
    }
    return normalized;
  }

  static bool _matchesCategory(String sourceCategory, String? selectedCategory) {
    final selected = _normalizeCategory(selectedCategory);
    if (selected.isEmpty || selected == 'all') return true;
    return _normalizeCategory(sourceCategory) == selected;
  }

  static Future<List<RecommendedBusiness>> getForUser({int limit = 10}) async {
    try {
      final businesses =
          await BusinessService.getRecommendedBusinesses(limit: limit * 2);
      final recommendations = businesses
          .take(limit)
          .map(
            (business) => RecommendedBusiness.fromBusinessModel(
              business,
              score:
                  (business.rating ?? 0) * 20 + (business.reviewCount ?? 0) / 10,
              reasons: [
                if (business.isRecommended) 'recommended',
                if (business.isPopular) 'popular',
                if ((business.rating ?? 0) >= 4.5) 'highly_rated',
              ],
            ),
          )
          .toList();

      if (recommendations.isNotEmpty) {
        return recommendations;
      }
    } catch (_) {
      // Fall through to deterministic mock data used by preview and empty states.
    }

    return _mockRecommendedBusinesses(limit: limit);
  }

  static List<RecommendedBusiness> _mockRecommendedBusinesses({
    required int limit,
  }) {
    final mock = [
      RecommendedBusiness(
        id: 'mock-1',
        title: 'Aurora Coffee Lab',
        image:
            'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=1200&q=80',
        category: 'Restaurants',
        rating: 4.8,
        reviewCount: 214,
        address: 'Jing\'an, Shanghai',
        score: 96,
        reasons: const ['popular', 'highly_rated'],
      ),
      RecommendedBusiness(
        id: 'mock-2',
        title: 'Lotus Wellness Studio',
        image:
            'https://images.unsplash.com/photo-1545205597-3d9d02c29597?w=1200&q=80',
        category: 'Health',
        rating: 4.7,
        reviewCount: 163,
        address: 'Xuhui, Shanghai',
        score: 93,
        reasons: const ['matches_preferences'],
      ),
      RecommendedBusiness(
        id: 'mock-3',
        title: 'Nova Beauty Atelier',
        image:
            'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=1200&q=80',
        category: 'Beauty',
        rating: 4.6,
        reviewCount: 129,
        address: 'Pudong, Shanghai',
        score: 91,
        reasons: const ['featured'],
      ),
      RecommendedBusiness(
        id: 'mock-4',
        title: 'Skyline Paddle Club',
        image:
            'https://images.unsplash.com/photo-1517649763962-0c623066013b?w=1200&q=80',
        category: 'Sports',
        rating: 4.5,
        reviewCount: 88,
        address: 'Minhang, Shanghai',
        score: 88,
        reasons: const ['in_your_area'],
      ),
      RecommendedBusiness(
        id: 'mock-5',
        title: 'Mandarin Legal Advisory',
        image:
            'https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=1200&q=80',
        category: 'Legal Services',
        rating: 4.9,
        reviewCount: 74,
        address: 'Huangpu, Shanghai',
        score: 97,
        reasons: const ['recommended'],
      ),
      RecommendedBusiness(
        id: 'mock-6',
        title: 'Little Orbit Learning',
        image:
            'https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=1200&q=80',
        category: 'Education',
        rating: 4.7,
        reviewCount: 142,
        address: 'Changning, Shanghai',
        score: 92,
        reasons: const ['new'],
      ),
      RecommendedBusiness(
        id: 'mock-7',
        title: 'Moonlight Escape Rooms',
        image:
            'https://images.unsplash.com/photo-1511512578047-dfb367046420?w=1200&q=80',
        category: 'Entertainment',
        rating: 4.7,
        reviewCount: 187,
        address: 'Jing\'an, Shanghai',
        score: 94,
        reasons: const ['popular'],
      ),
      RecommendedBusiness(
        id: 'mock-8',
        title: 'Harbor Electronics Store',
        image:
            'https://images.unsplash.com/photo-1518770660439-4636190af475?w=1200&q=80',
        category: 'Shops',
        rating: 4.4,
        reviewCount: 97,
        address: 'Putuo, Shanghai',
        score: 86,
        reasons: const ['featured'],
      ),
      RecommendedBusiness(
        id: 'mock-9',
        title: 'Prime Business Center',
        image:
            'https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=1200&q=80',
        category: 'Businesses',
        rating: 4.8,
        reviewCount: 120,
        address: 'Pudong, Shanghai',
        score: 95,
        reasons: const ['matches_preferences'],
      ),
      RecommendedBusiness(
        id: 'mock-10',
        title: 'FixRight Home Services',
        image:
            'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=1200&q=80',
        category: 'Services',
        rating: 4.5,
        reviewCount: 83,
        address: 'Hongkou, Shanghai',
        score: 87,
        reasons: const ['in_your_area'],
      ),
      RecommendedBusiness(
        id: 'mock-11',
        title: 'Urban Sushi Counter',
        image:
            'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=1200&q=80',
        category: 'Restaurants',
        rating: 4.9,
        reviewCount: 231,
        address: 'Xintiandi, Shanghai',
        score: 98,
        reasons: const ['highly_rated'],
      ),
      RecommendedBusiness(
        id: 'mock-12',
        title: 'Victory Athletics Hub',
        image:
            'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=1200&q=80',
        category: 'Sports',
        rating: 4.6,
        reviewCount: 101,
        address: 'Yangpu, Shanghai',
        score: 89,
        reasons: const ['new'],
      ),
    ];

    return mock.take(limit).toList();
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
    try {
      final businesses = await BusinessService.getBusinesses(limit: limit * 5);
      final filtered = businesses.where((business) {
        return _matchesCategory(business.category, category);
      }).toList()
        ..sort((a, b) {
          final ratingCompare = (b.rating ?? 0).compareTo(a.rating ?? 0);
          if (ratingCompare != 0) return ratingCompare;
          return (b.reviewCount ?? 0).compareTo(a.reviewCount ?? 0);
        });

      if (filtered.isNotEmpty) {
        return filtered.take(limit).toList().asMap().entries.map((entry) {
          return TrendingBusiness.fromBusinessModel(entry.value, entry.key);
        }).toList();
      }
    } catch (_) {
      // Fall through to deterministic mock data for preview and offline states.
    }

    final mock = <TrendingBusiness>[
      TrendingBusiness(
        id: 'trend-1',
        title: 'Neon Arcade Club',
        image:
            'https://images.unsplash.com/photo-1511512578047-dfb367046420?w=1200&q=80',
        category: 'Entertainment',
        rating: 4.8,
        reviewCount: 240,
        requestCount: 121,
        trendingRank: 1,
        trendingReason: 'popular',
      ),
      TrendingBusiness(
        id: 'trend-2',
        title: 'Aria Pasta House',
        image:
            'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=1200&q=80',
        category: 'Restaurants',
        rating: 4.9,
        reviewCount: 286,
        requestCount: 133,
        trendingRank: 2,
        trendingReason: 'popular',
      ),
      TrendingBusiness(
        id: 'trend-3',
        title: 'Urban Glow Beauty',
        image:
            'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=1200&q=80',
        category: 'Beauty',
        rating: 4.7,
        reviewCount: 155,
        requestCount: 99,
        trendingRank: 3,
        trendingReason: 'recommended',
      ),
      TrendingBusiness(
        id: 'trend-4',
        title: 'Lotus Care Clinic',
        image:
            'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=1200&q=80',
        category: 'Health',
        rating: 4.8,
        reviewCount: 178,
        requestCount: 89,
        trendingRank: 4,
        trendingReason: 'highly_rated',
      ),
      TrendingBusiness(
        id: 'trend-5',
        title: 'Velocity Fitness Arena',
        image:
            'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=1200&q=80',
        category: 'Sports',
        rating: 4.6,
        reviewCount: 132,
        requestCount: 82,
        trendingRank: 5,
        trendingReason: 'popular',
      ),
      TrendingBusiness(
        id: 'trend-6',
        title: 'Northbridge Learning Hub',
        image:
            'https://images.unsplash.com/photo-1509062522246-3755977927d7?w=1200&q=80',
        category: 'Education',
        rating: 4.7,
        reviewCount: 141,
        requestCount: 75,
        trendingRank: 6,
        trendingReason: 'recommended',
      ),
      TrendingBusiness(
        id: 'trend-7',
        title: 'FixRight Home Services',
        image:
            'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=1200&q=80',
        category: 'Services',
        rating: 4.5,
        reviewCount: 103,
        requestCount: 66,
        trendingRank: 7,
        trendingReason: 'recommended',
      ),
      TrendingBusiness(
        id: 'trend-8',
        title: 'Harbor Electronics Store',
        image:
            'https://images.unsplash.com/photo-1518770660439-4636190af475?w=1200&q=80',
        category: 'Shops',
        rating: 4.4,
        reviewCount: 98,
        requestCount: 63,
        trendingRank: 8,
        trendingReason: 'popular',
      ),
      TrendingBusiness(
        id: 'trend-9',
        title: 'Prime Business Center',
        image:
            'https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=1200&q=80',
        category: 'Businesses',
        rating: 4.6,
        reviewCount: 119,
        requestCount: 57,
        trendingRank: 9,
        trendingReason: 'recommended',
      ),
    ];

    return mock
        .where((item) => _matchesCategory(item.category, category))
        .take(limit)
        .toList();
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
