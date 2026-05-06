import 'package:expandly/dev_preview.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/services/availability_service.dart';
import 'package:expandly/services/backend_api_service.dart';

class BusinessService {
  static List<BusinessModel> _previewBusinesses() {
    final previewItems = [
      ...demoPopularBusinesses,
      ...demoFeaturedBusinesses,
      ...demoRecommendedBusinesses,
    ];

    return previewItems.asMap().entries.map((entry) {
      final index = entry.key;
      final business = entry.value;
      final map = business.toMap();
      return BusinessModel.fromMap(
        {
          ...map,
          'ownerId': index < 3 ? 'preview-owner' : 'preview-partner',
          'isVerified': true,
          'isVisible': true,
          'isPopular': index < demoPopularBusinesses.length,
          'isFeatured': index >= demoPopularBusinesses.length &&
              index < demoPopularBusinesses.length + demoFeaturedBusinesses.length,
          'isRecommended': index >=
              demoPopularBusinesses.length + demoFeaturedBusinesses.length,
        },
        'preview-business-${index + 1}',
      );
    }).toList();
  }

  static List<BusinessModel> _filterPreviewBusinesses(
    List<BusinessModel> items, {
    String? category,
    int? limit,
    String? query,
    bool? featured,
    bool? recommended,
  }) {
    var filtered = items.where((item) {
      final matchesCategory =
          category == null || category.isEmpty || item.category == category;
      final matchesQuery = query == null ||
          query.isEmpty ||
          item.title.toLowerCase().contains(query.toLowerCase()) ||
          item.description.toLowerCase().contains(query.toLowerCase());
      final matchesFeatured = featured == null || item.isFeatured == featured;
      final matchesRecommended =
          recommended == null || item.isRecommended == recommended;
      return matchesCategory &&
          matchesQuery &&
          matchesFeatured &&
          matchesRecommended;
    }).toList();

    if (limit != null && filtered.length > limit) {
      filtered = filtered.take(limit).toList();
    }
    return filtered;
  }

  static Future<List<BusinessModel>> getBusinesses({
    String? category,
    int? limit,
    String? query,
    String? tag,
    String? amenity,
    bool? featured,
    bool? recommended,
  }) async {
    if (isDevPreviewMode()) {
      return _filterPreviewBusinesses(
        _previewBusinesses(),
        category: category,
        limit: limit,
        query: query,
        featured: featured,
        recommended: recommended,
      );
    }

    final response = await BackendApiService.getClient(
      '/client/businesses',
      queryParameters: {
        if (category != null && category.isNotEmpty) 'category': category,
        if (query != null && query.isNotEmpty) 'q': query,
        if (tag != null && tag.isNotEmpty) 'tag': tag,
        if (amenity != null && amenity.isNotEmpty) 'amenity': amenity,
        if (featured != null) 'featured': featured,
        if (recommended != null) 'recommended': recommended,
        if (limit != null) 'limit': limit,
      },
    );

    final items = (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((doc) => BusinessModel.fromMap(
              Map<String, dynamic>.from(doc),
              (doc)['id']?.toString() ?? '',
            ))
        .toList();
    items
        .sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return items;
  }

  static Future<List<BusinessModel>> getPopularBusinesses(
      {int limit = 10}) async {
    final items = await getBusinesses(limit: limit * 3);
    final filtered = items.where((item) => item.isPopular).toList();
    filtered.sort((a, b) => (b.reviewCount ?? 0).compareTo(a.reviewCount ?? 0));
    return filtered.take(limit).toList();
  }

  static Future<List<BusinessModel>> getFeaturedBusinesses(
      {int limit = 10}) async {
    final items = await getBusinesses(limit: limit, featured: true);
    if (items.isNotEmpty) return items.take(limit).toList();
    final fallback = await getBusinesses(limit: limit * 2);
    return fallback.where((item) => item.isFeatured).take(limit).toList();
  }

  static Future<List<BusinessModel>> getRecommendedBusinesses(
      {int limit = 10}) async {
    final response = await BackendApiService.getClient(
      '/client/recommendations',
      queryParameters: {'limit': limit},
    );
    final recommended = (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((doc) => BusinessModel.fromMap(
              Map<String, dynamic>.from(doc),
              (doc)['id']?.toString() ?? '',
            ))
        .toList();
    if (recommended.isNotEmpty) return recommended;

    final fallback = await getBusinesses(limit: limit * 3);
    fallback.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    return fallback.take(limit).toList();
  }

  static Future<BusinessModel?> getBusinessById(String businessId) async {
    if (isDevPreviewMode()) {
      final previewBusinesses = _previewBusinesses();
      return previewBusinesses.firstWhere(
        (item) => item.id == businessId,
        orElse: () => previewBusinesses.first,
      );
    }

    final response = await BackendApiService.getClient(
      '/client/businesses/$businessId',
    );
    final data = response['data'];
    if (data is! Map) return null;

    final business = BusinessModel.fromMap(
      Map<String, dynamic>.from(data),
      data['id']?.toString() ?? businessId,
    );

    if (business.availability == null || business.availability!.isEmpty) {
      final schedule =
          await AvailabilityService.getBusinessSchedule(businessId);
      return BusinessModel.fromMap(
        {
          ...business.toMap(),
          'id': business.id,
          'openingHours': schedule.map((item) => item.toMap()).toList(),
          'availability': AvailabilityService.formatScheduleSummary(schedule),
        },
        business.id ?? businessId,
      );
    }
    return business;
  }

  static Future<List<BusinessModel>> searchBusinesses(String query) {
    return getBusinesses(query: query, limit: 50);
  }

  static Future<List<BusinessModel>> getPartnershipBusinesses() async {
    if (isDevPreviewMode()) {
      return _previewBusinesses()
          .where((item) => item.ownerId != 'preview-owner')
          .toList();
    }

    final response =
        await BackendApiService.getBusiness('/business/partnerships');
    final items = (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((doc) => BusinessModel.fromMap(
              Map<String, dynamic>.from(doc),
              (doc)['id']?.toString() ?? '',
            ))
        .toList();
    items
        .sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return items;
  }

  static Future<List<BusinessModel>> getMyBusinesses() async {
    if (isDevPreviewMode()) {
      return _previewBusinesses()
          .where((item) => item.ownerId == 'preview-owner')
          .toList();
    }

    final response =
        await BackendApiService.getBusiness('/business/businesses');
    final items = (response['data'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((doc) => BusinessModel.fromMap(
              Map<String, dynamic>.from(doc),
              (doc)['id']?.toString() ?? '',
            ))
        .toList();
    items
        .sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return items;
  }

  static Future<BusinessModel?> createBusiness({
    required String title,
    required String category,
    String? description,
    String? address,
    String? phone,
    String? email,
    String? website,
    String? image,
    String? targetAudience,
    String? telegram,
    String? wechat,
    String? whatsapp,
    String? instagram,
    String? availability,
  }) async {
    final response = await BackendApiService.postBusiness(
      '/business/businesses',
      body: {
        'title': title,
        'category': category,
        if (description != null) 'description': description,
        if (address != null) 'address': address,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (website != null) 'website': website,
        if (image != null) 'image': image,
        if (image != null && image.isNotEmpty) 'photos': [image],
        if (targetAudience != null) 'targetAudience': targetAudience,
        if (telegram != null) 'telegram': telegram,
        if (wechat != null) 'wechat': wechat,
        if (whatsapp != null) 'whatsapp': whatsapp,
        if (instagram != null) 'instagram': instagram,
        if (availability != null) 'availability': availability,
      },
    );

    final data = response['data'];
    if (data is! Map) return null;
    return BusinessModel.fromMap(
      Map<String, dynamic>.from(data),
      data['id']?.toString() ?? '',
    );
  }

  static Future<Map<String, dynamic>> updateBusiness({
    required String businessId,
    String? title,
    String? category,
    String? subcategory,
    String? cuisine,
    String? description,
    String? address,
    String? phone,
    String? email,
    String? website,
    String? image,
    String? targetAudience,
    String? telegram,
    String? wechat,
    String? whatsapp,
    String? instagram,
    List<String>? companyPhotos,
    List<String>? amenities,
    List<String>? tags,
    String? availability,
    String? priceRange,
    double? latitude,
    double? longitude,
    bool? isVisible,
  }) async {
    final body = <String, dynamic>{
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (subcategory != null) 'subcategory': subcategory,
      if (cuisine != null) 'cuisine': cuisine,
      if (description != null) 'description': description,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (website != null) 'website': website,
      if (image != null) 'image': image,
      if (targetAudience != null) 'targetAudience': targetAudience,
      if (telegram != null) 'telegram': telegram,
      if (wechat != null) 'wechat': wechat,
      if (whatsapp != null) 'whatsapp': whatsapp,
      if (instagram != null) 'instagram': instagram,
      if (companyPhotos != null) 'photos': companyPhotos,
      if (amenities != null) 'amenities': amenities,
      if (tags != null) 'tags': tags,
      if (availability != null) 'availability': availability,
      if (priceRange != null) 'priceRange': priceRange,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (isVisible != null) 'isVisible': isVisible,
      'socialLinks': {
        if (telegram != null && telegram.isNotEmpty) 'telegram': telegram,
        if (wechat != null && wechat.isNotEmpty) 'wechat': wechat,
        if (whatsapp != null && whatsapp.isNotEmpty) 'whatsapp': whatsapp,
        if (instagram != null && instagram.isNotEmpty) 'instagram': instagram,
      },
    }..removeWhere((key, value) {
        if (value == null) return true;
        if (key == 'socialLinks' && (value as Map).isEmpty) return true;
        return false;
      });

    final response = await BackendApiService.patchBusiness(
      '/business/businesses/$businessId',
      body: body,
    );

    return {
      'success': true,
      'data': response['data'],
    };
  }
}
