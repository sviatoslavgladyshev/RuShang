import 'package:flutter/material.dart';
import 'package:expandly/l10n/app_localizations.dart';

class CategoryModel {
  final String? id;
  final String title;
  final String? image, svgSrc;
  final List<CategoryModel>? subCategories;
  final String? parentId;
  final bool hasImage;
  final int order;

  CategoryModel({
    this.id,
    required this.title,
    this.image,
    this.svgSrc,
    this.subCategories,
    this.parentId,
    this.hasImage = false,
    this.order = 0,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map, String id) {
    return CategoryModel(
      id: id,
      title: map['title'] as String? ?? map['title_en'] as String? ?? '',
      image: map['image'] as String?,
      svgSrc: map['svgSrc'] as String?,
      parentId: map['parentId'] as String?,
      hasImage: map['hasImage'] as bool? ?? false,
      order: map['order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'title_en': title, // For backward compatibility
      'image': image,
      'svgSrc': svgSrc,
      'parentId': parentId,
      'hasImage': hasImage,
      'order': order,
    };
  }
}

List<CategoryModel> getDemoCategoriesWithImage(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return [
    CategoryModel(title: l10n.entertainment, image: "https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=400&q=80"),
    CategoryModel(title: l10n.restaurants, image: "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400&q=80"),
    CategoryModel(title: l10n.services, image: "https://images.unsplash.com/photo-1560253023-3ec5d502959f?w=400&q=80"),
    CategoryModel(title: l10n.shops, image: "https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=400&q=80"),
    CategoryModel(title: l10n.businesses, image: "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=400&q=80"),
    CategoryModel(title: l10n.education, image: "https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=400&q=80"),
    CategoryModel(title: l10n.health, image: "https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&q=80"),
    CategoryModel(title: l10n.sports, image: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80"),
    CategoryModel(title: l10n.beauty, image: "https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=400&q=80"),
  ];
}

// Keep old constant for backward compatibility, but it will use default locale
final List<CategoryModel> demoCategoriesWithImage = [
  CategoryModel(title: "Entertainment", image: "https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=400&q=80"),
  CategoryModel(title: "Restaurants", image: "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400&q=80"),
  CategoryModel(title: "Services", image: "https://images.unsplash.com/photo-1560253023-3ec5d502959f?w=400&q=80"),
  CategoryModel(title: "Shops", image: "https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=400&q=80"),
  CategoryModel(title: "Businesses", image: "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=400&q=80"),
  CategoryModel(title: "Education", image: "https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=400&q=80"),
  CategoryModel(title: "Health", image: "https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&q=80"),
  CategoryModel(title: "Sports", image: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80"),
  CategoryModel(title: "Beauty", image: "https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=400&q=80"),
];

final List<CategoryModel> demoCategories = [
  CategoryModel(
    title: "Развлечения",
    svgSrc: "assets/icons/Sale.svg",
    subCategories: [
      CategoryModel(title: "Все развлечения"),
      CategoryModel(title: "Клубы"),
      CategoryModel(title: "Театры"),
      CategoryModel(title: "Кинотеатры"),
      CategoryModel(title: "Концерты"),
    ],
  ),
  CategoryModel(
    title: "Рестораны и Кафе",
    svgSrc: "assets/icons/Man&Woman.svg",
    subCategories: [
      CategoryModel(title: "Все рестораны"),
      CategoryModel(title: "Русская кухня"),
      CategoryModel(title: "Европейская кухня"),
    ],
  ),
  CategoryModel(
    title: "Услуги",
    svgSrc: "assets/icons/Child.svg",
    subCategories: [
      CategoryModel(title: "Все услуги"),
      CategoryModel(title: "Медицина"),
      CategoryModel(title: "Юридические"),
      CategoryModel(title: "Образование"),
    ],
  ),
  CategoryModel(
    title: "Бизнесы",
    svgSrc: "assets/icons/Accessories.svg",
    subCategories: [
      CategoryModel(title: "Все бизнесы"),
      CategoryModel(title: "Магазины"),
      CategoryModel(title: "Сервисы"),
    ],
  ),
];
