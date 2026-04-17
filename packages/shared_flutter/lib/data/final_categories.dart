import 'package:flutter/widgets.dart';
import 'package:expandly/models/category_model.dart';
import 'package:expandly/l10n/app_localizations.dart';

List<CategoryModel> getFinalCategories(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return [
    CategoryModel(title: l10n.restaurants, image: "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400&q=80"),
    CategoryModel(title: l10n.entertainment, image: "https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=400&q=80"),
    CategoryModel(title: l10n.food, image: "https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400&q=80"),
    CategoryModel(title: l10n.business, image: "https://images.unsplash.com/photo-1454165804606-4c7edcad34c4?w=400&q=80"),
    CategoryModel(title: l10n.beauty, image: "https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=400&q=80"),
  ];
}
