import 'package:flutter/material.dart';
import 'package:expandly/l10n/app_localizations.dart';

/// Translates category names from demo data to localized strings
String translateCategory(BuildContext context, String category) {
  final l10n = AppLocalizations.of(context);
  
  // Map Russian category names to localization keys
  final categoryMap = {
    'Рестораны': l10n?.restaurants ?? 'Restaurants',
    'Развлечения': l10n?.entertainment ?? 'Entertainment',
    'Услуги': l10n?.services ?? 'Services',
    'Магазины': l10n?.shops ?? 'Shops',
    'Бизнесы': l10n?.businesses ?? 'Businesses',
    'Образование': l10n?.education ?? 'Education',
    'Здоровье': l10n?.health ?? 'Health',
    'Спорт': l10n?.sports ?? 'Sports',
    'Красота': l10n?.beauty ?? 'Beauty',
    'Еда': l10n?.restaurants ?? 'Food', // Fallback to restaurants for "Еда"
    'Юридические услуги': l10n?.legalServices ?? 'Legal Services',
  };
  
  // Also check if category contains Russian legal services text
  final categoryLower = category.toLowerCase();
  if (categoryLower.contains('юридич')) {
    return l10n?.legalServices ?? 'Legal Services';
  }
  
  return categoryMap[category] ?? category;
}

