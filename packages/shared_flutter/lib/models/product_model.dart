class BusinessModel {
  final String? id;
  final String image, category, title, description;
  final String? address, phone, website, ownerId;
  final String? targetAudience,
      telegram,
      wechat,
      whatsapp,
      instagram,
      availability;
  final double? rating;
  final int? reviewCount;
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
    this.targetAudience,
    this.telegram,
    this.wechat,
    this.whatsapp,
    this.instagram,
    this.availability,
    this.rating,
    this.reviewCount,
    this.isPopular = false,
    this.isFeatured = false,
    this.isRecommended = false,
  });

  factory BusinessModel.fromMap(Map<String, dynamic> map, String id) {
    return BusinessModel(
      id: id,
      image: map['image'] as String? ?? '',
      category: map['category'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      address: map['address'] as String?,
      phone: map['phone'] as String?,
      website: map['website'] as String?,
      ownerId: map['ownerId'] as String?,
      targetAudience: map['targetAudience'] as String?,
      telegram: map['telegram'] as String?,
      wechat: map['wechat'] as String?,
      whatsapp: map['whatsapp'] as String?,
      instagram: map['instagram'] as String?,
      availability: map['availability'] as String?,
      rating: (map['rating'] as num?)?.toDouble(),
      reviewCount: map['reviewCount'] as int?,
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
      'website': website,
      'ownerId': ownerId,
      'targetAudience': targetAudience,
      'telegram': telegram,
      'wechat': wechat,
      'whatsapp': whatsapp,
      'instagram': instagram,
      'availability': availability,
      'rating': rating,
      'reviewCount': reviewCount,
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
