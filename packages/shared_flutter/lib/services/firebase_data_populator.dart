import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Service to populate Firebase with sample data
/// This should be run once to initialize the database
class FirebaseDataPopulator {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Populate all sample data (categories, businesses, offers)
  static Future<void> populateAllData() async {
    await populateCategories();
    await populateBusinesses();
    await populateOffers();
    debugPrint('✅ All sample data populated successfully!');
  }

  /// Populate categories collection
  static Future<void> populateCategories() async {
    final categories = [
      {
        'title': 'Entertainment',
        'title_en': 'Entertainment',
        'title_ru': 'Развлечения',
        'title_zh': '娱乐',
        'image': 'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=400&q=80',
        'hasImage': true,
        'order': 1,
      },
      {
        'title': 'Restaurants',
        'title_en': 'Restaurants',
        'title_ru': 'Рестораны',
        'title_zh': '餐厅',
        'image': 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400&q=80',
        'hasImage': true,
        'order': 2,
      },
      {
        'title': 'Services',
        'title_en': 'Services',
        'title_ru': 'Услуги',
        'title_zh': '服务',
        'image': 'https://images.unsplash.com/photo-1560253023-3ec5d502959f?w=400&q=80',
        'hasImage': true,
        'order': 3,
      },
      {
        'title': 'Shops',
        'title_en': 'Shops',
        'title_ru': 'Магазины',
        'title_zh': '商店',
        'image': 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=400&q=80',
        'hasImage': true,
        'order': 4,
      },
      {
        'title': 'Businesses',
        'title_en': 'Businesses',
        'title_ru': 'Бизнесы',
        'title_zh': '企业',
        'image': 'https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=400&q=80',
        'hasImage': true,
        'order': 5,
      },
      {
        'title': 'Education',
        'title_en': 'Education',
        'title_ru': 'Образование',
        'title_zh': '教育',
        'image': 'https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=400&q=80',
        'hasImage': true,
        'order': 6,
      },
      {
        'title': 'Health',
        'title_en': 'Health',
        'title_ru': 'Здоровье',
        'title_zh': '健康',
        'image': 'https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&q=80',
        'hasImage': true,
        'order': 7,
      },
      {
        'title': 'Sports',
        'title_en': 'Sports',
        'title_ru': 'Спорт',
        'title_zh': '运动',
        'image': 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80',
        'hasImage': true,
        'order': 8,
      },
      {
        'title': 'Beauty',
        'title_en': 'Beauty',
        'title_ru': 'Красота',
        'title_zh': '美容',
        'image': 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=400&q=80',
        'hasImage': true,
        'order': 9,
      },
    ];

    final batch = _firestore.batch();
    for (var category in categories) {
      final docRef = _firestore.collection('categories').doc();
      batch.set(docRef, category);
    }
    await batch.commit();
    debugPrint('✅ Categories populated');
  }

  /// Populate businesses collection
  static Future<void> populateBusinesses() async {
    final businesses = [
      {
        'image': 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80',
        'title': "Русский Ресторан 'Москва'",
        'category': 'Рестораны',
        'description': 'Аутентичная русская кухня в центре Шанхая',
        'address': 'Нанкинская улица, 123',
        'phone': '+86 21 1234 5678',
        'rating': 4.8,
        'reviewCount': 127,
        'isPopular': true,
        'isFeatured': false,
        'isRecommended': false,
      },
      {
        'image': 'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=800&q=80',
        'title': "Русский Клуб 'Балтика'",
        'category': 'Развлечения',
        'description': 'Клуб для русскоязычного сообщества с живой музыкой',
        'address': 'Хуайхайская дорога, 456',
        'phone': '+86 21 2345 6789',
        'rating': 4.6,
        'reviewCount': 89,
        'isPopular': true,
        'isFeatured': false,
        'isRecommended': false,
      },
      {
        'image': 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800&q=80',
        'title': 'Русская Парикмахерская',
        'category': 'Услуги',
        'description': 'Стрижки и укладки в европейском стиле',
        'address': 'Улица Сычуань, 789',
        'phone': '+86 21 3456 7890',
        'rating': 4.7,
        'reviewCount': 56,
        'isPopular': true,
        'isFeatured': false,
        'isRecommended': false,
      },
      {
        'image': 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800&q=80',
        'title': "Магазин 'Русские Товары'",
        'category': 'Магазины',
        'description': 'Продукты и товары из России',
        'address': 'Улица Чаншу, 321',
        'phone': '+86 21 4567 8901',
        'rating': 4.9,
        'reviewCount': 203,
        'isPopular': true,
        'isFeatured': false,
        'isRecommended': false,
      },
      {
        'image': 'https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=800&q=80',
        'title': 'Русская Школа Шанхая',
        'category': 'Образование',
        'description': 'Обучение для детей и взрослых',
        'address': 'Улица Хэншань, 654',
        'phone': '+86 21 5678 9012',
        'rating': 4.8,
        'reviewCount': 145,
        'isPopular': true,
        'isFeatured': false,
        'isRecommended': false,
      },
      {
        'image': 'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=800&q=80',
        'title': 'Русский Медицинский Центр',
        'category': 'Здоровье',
        'description': 'Медицинские услуги на русском языке',
        'address': 'Улица Фусин, 987',
        'phone': '+86 21 6789 0123',
        'rating': 4.9,
        'reviewCount': 178,
        'isPopular': true,
        'isFeatured': false,
        'isRecommended': false,
      },
      {
        'image': 'https://images.unsplash.com/photo-1503095396549-807759245b35?w=800&q=80',
        'title': 'Русский Театр Шанхая',
        'category': 'Развлечения',
        'description': 'Театральные постановки и культурные мероприятия',
        'address': 'Улица Хуанпу, 111',
        'phone': '+86 21 7890 1234',
        'rating': 4.7,
        'reviewCount': 92,
        'isPopular': false,
        'isFeatured': true,
        'isRecommended': false,
      },
      {
        'image': 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800&q=80',
        'title': "Русское Кафе 'Самовар'",
        'category': 'Рестораны',
        'description': 'Уютное кафе с русской выпечкой и чаем',
        'address': 'Улица Тяньпин, 222',
        'phone': '+86 21 8901 2345',
        'rating': 4.6,
        'reviewCount': 134,
        'isPopular': false,
        'isFeatured': true,
        'isRecommended': false,
      },
      {
        'image': 'https://images.unsplash.com/photo-1450101499163-c8848c66ca85?w=800&q=80',
        'title': 'Русский Юридический Центр',
        'category': 'Услуги',
        'description': 'Юридические консультации на русском языке',
        'address': 'Улица Цзюлу, 333',
        'phone': '+86 21 9012 3456',
        'rating': 4.8,
        'reviewCount': 67,
        'isPopular': false,
        'isFeatured': true,
        'isRecommended': false,
      },
      {
        'image': 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=800&q=80',
        'title': 'Русский Фитнес Клуб',
        'category': 'Спорт',
        'description': 'Тренажерный зал и групповые занятия',
        'address': 'Улица Синхуа, 444',
        'phone': '+86 21 0123 4567',
        'rating': 4.5,
        'reviewCount': 78,
        'isPopular': false,
        'isFeatured': false,
        'isRecommended': true,
      },
      {
        'image': 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=800&q=80',
        'title': 'Русская Пекарня',
        'category': 'Еда',
        'description': 'Свежая выпечка и хлеб',
        'address': 'Улица Яньань, 555',
        'phone': '+86 21 1234 5678',
        'rating': 4.9,
        'reviewCount': 156,
        'isPopular': false,
        'isFeatured': false,
        'isRecommended': true,
      },
      {
        'image': 'https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=800&q=80',
        'title': 'Русский Переводчик',
        'category': 'Услуги',
        'description': 'Услуги перевода и нотариальные услуги',
        'address': 'Улица Цзянсу, 666',
        'phone': '+86 21 2345 6789',
        'rating': 4.7,
        'reviewCount': 112,
        'isPopular': false,
        'isFeatured': false,
        'isRecommended': true,
      },
    ];

    final batch = _firestore.batch();
    for (var business in businesses) {
      final docRef = _firestore.collection('businesses').doc();
      batch.set(docRef, business);
    }
    await batch.commit();
    debugPrint('✅ Businesses populated');
  }

  /// Populate offers collection
  static Future<void> populateOffers() async {
    final offers = [
      {
        'image': 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800&q=80',
        'style': 'style1',
        'isActive': true,
        'order': 1,
      },
      {
        'image': 'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=800&q=80',
        'discountPercent': 50,
        'style': 'style2',
        'isActive': true,
        'order': 2,
      },
      {
        'image': 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80',
        'discountPercent': 50,
        'style': 'style3',
        'isActive': true,
        'order': 3,
      },
      {
        'image': 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800&q=80',
        'discountPercent': 80,
        'style': 'style4',
        'isActive': true,
        'order': 4,
      },
    ];

    final batch = _firestore.batch();
    for (var offer in offers) {
      final docRef = _firestore.collection('offers').doc();
      batch.set(docRef, offer);
    }
    await batch.commit();
    debugPrint('✅ Offers populated');
  }
}

