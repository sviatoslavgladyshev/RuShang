class BusinessModel {
  final String? id;
  final String image, category, title, description;
  final String? address,
      phone,
      website,
      ownerId,
      subcategory,
      cuisine,
      email,
      priceRange,
      status;
  final double? latitude, longitude;
  final Map<String, dynamic> socialLinks;
  final List<Map<String, dynamic>> openingHours;
  final List<String> photos;
  final List<String> amenities;
  final List<String> tags;
  final List<String> servicePreview;
  final String? targetAudience,
      telegram,
      wechat,
      whatsapp,
      instagram,
      availability;
  final double? rating, ratingAverage;
  final int? reviewCount, ratingCount;
  final bool isVerified;
  final bool isVisible;
  final bool isPopular;
  final bool isFeatured;
  final bool isRecommended;

  BusinessModel({
    this.id,
    required this.image,
    required this.category,
    required this.title,
    required this.description,
    this.address,
    this.phone,
    this.website,
    this.ownerId,
    this.subcategory,
    this.cuisine,
    this.email,
    this.priceRange,
    this.status,
    this.latitude,
    this.longitude,
    this.socialLinks = const <String, dynamic>{},
    this.openingHours = const <Map<String, dynamic>>[],
    this.photos = const <String>[],
    this.amenities = const <String>[],
    this.tags = const <String>[],
    this.servicePreview = const <String>[],
    this.targetAudience,
    this.telegram,
    this.wechat,
    this.whatsapp,
    this.instagram,
    this.availability,
    this.rating,
    this.ratingAverage,
    this.reviewCount,
    this.ratingCount,
    this.isVerified = false,
    this.isVisible = true,
    this.isPopular = false,
    this.isFeatured = false,
    this.isRecommended = false,
  });

  static List<Map<String, dynamic>> _parseOpeningHours(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((entry) => Map<String, dynamic>.from(entry))
          .toList();
    }
    return const <Map<String, dynamic>>[];
  }

  static List<String> _parseStringList(dynamic raw) {
    if (raw is List) {
      return raw
          .where((item) => item != null)
          .map((item) => item.toString())
          .where((item) => item.trim().isNotEmpty)
          .toList();
    }
    return const <String>[];
  }

  static Map<String, dynamic> _parseSocialLinks(Map<String, dynamic> map) {
    final raw = map['socialLinks'];
    final links = raw is Map<String, dynamic>
        ? Map<String, dynamic>.from(raw)
        : <String, dynamic>{};
    if ((map['telegram'] as String?)?.isNotEmpty == true) {
      links['telegram'] = map['telegram'];
    }
    if ((map['wechat'] as String?)?.isNotEmpty == true) {
      links['wechat'] = map['wechat'];
    }
    if ((map['whatsapp'] as String?)?.isNotEmpty == true) {
      links['whatsapp'] = map['whatsapp'];
    }
    if ((map['instagram'] as String?)?.isNotEmpty == true) {
      links['instagram'] = map['instagram'];
    }
    return links;
  }

  static String? _buildAvailabilityText(
      List<Map<String, dynamic>> openingHours) {
    if (openingHours.isEmpty) return null;
    final openEntries = openingHours.where((entry) => entry['isOpen'] == true);
    if (openEntries.isEmpty) return null;
    return openEntries.map((entry) {
      final weekday = entry['weekday'];
      final openTime = entry['openTime'];
      final closeTime = entry['closeTime'];
      return '$weekday: $openTime-$closeTime';
    }).join(' | ');
  }

  factory BusinessModel.fromMap(Map<String, dynamic> map, String id) {
    final openingHours = _parseOpeningHours(map['openingHours']);
    final photos = _parseStringList(map['photos']);
    final fallbackImage = map['image'] as String? ?? '';
    final socialLinks = _parseSocialLinks(map);

    return BusinessModel(
      id: id,
      image: fallbackImage.isNotEmpty
          ? fallbackImage
          : (photos.isNotEmpty ? photos.first : ''),
      category: map['category'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      address: map['address'] as String?,
      phone: map['phone'] as String?,
      website: map['website'] as String?,
      ownerId: map['ownerId'] as String?,
      subcategory: map['subcategory'] as String?,
      cuisine: map['cuisine'] as String?,
      email: map['email'] as String?,
      priceRange: map['priceRange'] as String?,
      status: map['status'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      socialLinks: socialLinks,
      openingHours: openingHours,
      photos: photos.isNotEmpty
          ? photos
          : (fallbackImage.isNotEmpty ? <String>[fallbackImage] : const []),
      amenities: _parseStringList(map['amenities']),
      tags: _parseStringList(map['tags']),
      servicePreview: _parseStringList(map['servicePreview']),
      targetAudience: map['targetAudience'] as String?,
      telegram:
          socialLinks['telegram'] as String? ?? map['telegram'] as String?,
      wechat: socialLinks['wechat'] as String? ?? map['wechat'] as String?,
      whatsapp:
          socialLinks['whatsapp'] as String? ?? map['whatsapp'] as String?,
      instagram:
          socialLinks['instagram'] as String? ?? map['instagram'] as String?,
      availability: map['availability'] as String? ??
          _buildAvailabilityText(openingHours),
      rating: (map['rating'] as num?)?.toDouble() ??
          (map['ratingAverage'] as num?)?.toDouble(),
      ratingAverage: (map['ratingAverage'] as num?)?.toDouble() ??
          (map['rating'] as num?)?.toDouble(),
      reviewCount: map['reviewCount'] as int? ?? map['ratingCount'] as int?,
      ratingCount: map['ratingCount'] as int? ?? map['reviewCount'] as int?,
      isVerified: map['isVerified'] as bool? ?? false,
      isVisible: map['isVisible'] as bool? ?? true,
      isPopular: map['isPopular'] as bool? ?? false,
      isFeatured: map['isFeatured'] as bool? ?? false,
      isRecommended: map['isRecommended'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'image': image,
      'category': category,
      'title': title,
      'description': description,
      'address': address,
      'phone': phone,
      'email': email,
      'website': website,
      'ownerId': ownerId,
      'subcategory': subcategory,
      'cuisine': cuisine,
      'priceRange': priceRange,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'socialLinks': socialLinks,
      'openingHours': openingHours,
      'photos': photos,
      'amenities': amenities,
      'tags': tags,
      'servicePreview': servicePreview,
      'targetAudience': targetAudience,
      'telegram': telegram,
      'wechat': wechat,
      'whatsapp': whatsapp,
      'instagram': instagram,
      'availability': availability,
      'rating': rating,
      'ratingAverage': ratingAverage ?? rating,
      'reviewCount': reviewCount,
      'ratingCount': ratingCount ?? reviewCount,
      'isVerified': isVerified,
      'isVisible': isVisible,
      'isPopular': isPopular,
      'isFeatured': isFeatured,
      'isRecommended': isRecommended,
    };
  }
}

List<BusinessModel> demoPopularBusinesses = [
  BusinessModel(
    image:
        "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80",
    title: "Русский Ресторан 'Москва'",
    category: "Рестораны",
    description: "Аутентичная русская кухня в центре Шанхая",
    address: "Нанкинская улица, 123",
    phone: "+86 21 1234 5678",
    rating: 4.8,
    reviewCount: 127,
  ),
  BusinessModel(
    image:
        "https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=800&q=80",
    title: "Русский Клуб 'Балтика'",
    category: "Развлечения",
    description: "Клуб для русскоязычного сообщества с живой музыкой",
    address: "Хуайхайская дорога, 456",
    phone: "+86 21 2345 6789",
    rating: 4.6,
    reviewCount: 89,
  ),
  BusinessModel(
    image:
        "https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800&q=80",
    title: "Русская Парикмахерская",
    category: "Услуги",
    description: "Стрижки и укладки в европейском стиле",
    address: "Улица Сычуань, 789",
    phone: "+86 21 3456 7890",
    rating: 4.7,
    reviewCount: 56,
  ),
  BusinessModel(
    image:
        "https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800&q=80",
    title: "Магазин 'Русские Товары'",
    category: "Магазины",
    description: "Продукты и товары из России",
    address: "Улица Чаншу, 321",
    phone: "+86 21 4567 8901",
    rating: 4.9,
    reviewCount: 203,
  ),
  BusinessModel(
    image:
        "https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=800&q=80",
    title: "Русская Школа Шанхая",
    category: "Образование",
    description: "Обучение для детей и взрослых",
    address: "Улица Хэншань, 654",
    phone: "+86 21 5678 9012",
    rating: 4.8,
    reviewCount: 145,
  ),
  BusinessModel(
    image:
        "https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=800&q=80",
    title: "Русский Медицинский Центр",
    category: "Здоровье",
    description: "Медицинские услуги на русском языке",
    address: "Улица Фусин, 987",
    phone: "+86 21 6789 0123",
    rating: 4.9,
    reviewCount: 178,
  ),
];
List<BusinessModel> demoFeaturedBusinesses = [
  BusinessModel(
    image:
        "https://images.unsplash.com/photo-1503095396549-807759245b35?w=800&q=80",
    title: "Русский Театр Шанхая",
    category: "Развлечения",
    description: "Театральные постановки и культурные мероприятия",
    address: "Улица Хуанпу, 111",
    phone: "+86 21 7890 1234",
    rating: 4.7,
    reviewCount: 92,
  ),
  BusinessModel(
    image:
        "https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800&q=80",
    title: "Русское Кафе 'Самовар'",
    category: "Рестораны",
    description: "Уютное кафе с русской выпечкой и чаем",
    address: "Улица Тяньпин, 222",
    phone: "+86 21 8901 2345",
    rating: 4.6,
    reviewCount: 134,
  ),
  BusinessModel(
    image:
        "https://images.unsplash.com/photo-1450101499163-c8848c66ca85?w=800&q=80",
    title: "Русский Юридический Центр",
    category: "Услуги",
    description: "Юридические консультации на русском языке",
    address: "Улица Цзюлу, 333",
    phone: "+86 21 9012 3456",
    rating: 4.8,
    reviewCount: 67,
  ),
];
List<BusinessModel> demoRecommendedBusinesses = [
  BusinessModel(
    image:
        "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=800&q=80",
    title: "Русский Фитнес Клуб",
    category: "Спорт",
    description: "Тренажерный зал и групповые занятия",
    address: "Улица Синхуа, 444",
    phone: "+86 21 0123 4567",
    rating: 4.5,
    reviewCount: 78,
  ),
  BusinessModel(
    image:
        "https://images.unsplash.com/photo-1509440159596-0249088772ff?w=800&q=80",
    title: "Русская Пекарня",
    category: "Еда",
    description: "Свежая выпечка и хлеб",
    address: "Улица Яньань, 555",
    phone: "+86 21 1234 5678",
    rating: 4.9,
    reviewCount: 156,
  ),
  BusinessModel(
    image:
        "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=800&q=80",
    title: "Русский Переводчик",
    category: "Услуги",
    description: "Услуги перевода и нотариальные услуги",
    address: "Улица Цзянсу, 666",
    phone: "+86 21 2345 6789",
    rating: 4.7,
    reviewCount: 112,
  ),
];
