import 'package:flutter/material.dart';
import 'package:expandly/l10n/app_localizations.dart';

/// Translates category names from demo data to localized strings
String translateCategory(BuildContext context, String category) {
  final l10n = AppLocalizations.of(context);

  final categoryMap = {
    // Russian
    'Рестораны': l10n?.restaurants ?? 'Restaurants',
    'Развлечения': l10n?.entertainment ?? 'Entertainment',
    'Услуги': l10n?.services ?? 'Services',
    'Магазины': l10n?.shops ?? 'Shops',
    'Бизнесы': l10n?.businesses ?? 'Businesses',
    'Образование': l10n?.education ?? 'Education',
    'Здоровье': l10n?.health ?? 'Health',
    'Спорт': l10n?.sports ?? 'Sports',
    'Красота': l10n?.beauty ?? 'Beauty',
    'Еда': l10n?.restaurants ?? 'Food',
    'Юридические услуги': l10n?.legalServices ?? 'Legal Services',
    // English
    'Restaurants': l10n?.restaurants ?? 'Restaurants',
    'Entertainment': l10n?.entertainment ?? 'Entertainment',
    'Services': l10n?.services ?? 'Services',
    'Shops': l10n?.shops ?? 'Shops',
    'Businesses': l10n?.businesses ?? 'Businesses',
    'Business': l10n?.businesses ?? 'Business',
    'Education': l10n?.education ?? 'Education',
    'Health': l10n?.health ?? 'Health',
    'Sports': l10n?.sports ?? 'Sports',
    'Beauty': l10n?.beauty ?? 'Beauty',
    'Food': l10n?.restaurants ?? 'Food',
    'Legal Services': l10n?.legalServices ?? 'Legal Services',
    // Chinese
    '餐厅': l10n?.restaurants ?? 'Restaurants',
    '娱乐': l10n?.entertainment ?? 'Entertainment',
    '服务': l10n?.services ?? 'Services',
    '商店': l10n?.shops ?? 'Shops',
    '商业': l10n?.businesses ?? 'Businesses',
    '教育': l10n?.education ?? 'Education',
    '健康': l10n?.health ?? 'Health',
    '运动': l10n?.sports ?? 'Sports',
    '美容': l10n?.beauty ?? 'Beauty',
    '法律服务': l10n?.legalServices ?? 'Legal Services',
  };

  final categoryLower = category.toLowerCase();

  if (categoryLower.contains('юридич') || category.contains('法律')) {
    return l10n?.legalServices ?? 'Legal Services';
  }

  if (categoryLower.contains('restaurant') ||
      categoryLower.contains('food') ||
      categoryLower.contains('рестора') ||
      category.contains('餐')) {
    return l10n?.restaurants ?? 'Restaurants';
  }

  if (categoryLower.contains('entertain') ||
      categoryLower.contains('развлеч') ||
      category.contains('娱乐')) {
    return l10n?.entertainment ?? 'Entertainment';
  }

  if (categoryLower.contains('service') ||
      categoryLower.contains('услуг') ||
      category.contains('服务')) {
    return l10n?.services ?? 'Services';
  }

  if (categoryLower.contains('shop') ||
      categoryLower.contains('store') ||
      categoryLower.contains('магаз') ||
      category.contains('商店')) {
    return l10n?.shops ?? 'Shops';
  }

  if (categoryLower.contains('business') ||
      categoryLower.contains('бизнес') ||
      category.contains('商业')) {
    return l10n?.businesses ?? 'Businesses';
  }

  if (categoryLower.contains('education') ||
      categoryLower.contains('school') ||
      categoryLower.contains('образова') ||
      category.contains('教育')) {
    return l10n?.education ?? 'Education';
  }

  if (categoryLower.contains('health') ||
      categoryLower.contains('medical') ||
      categoryLower.contains('здоров') ||
      category.contains('健康')) {
    return l10n?.health ?? 'Health';
  }

  if (categoryLower.contains('sport') ||
      categoryLower.contains('спорт') ||
      category.contains('运动')) {
    return l10n?.sports ?? 'Sports';
  }

  if (categoryLower.contains('beauty') ||
      categoryLower.contains('красот') ||
      category.contains('美容')) {
    return l10n?.beauty ?? 'Beauty';
  }

  return categoryMap[category] ?? category;
}

