import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/category_model.dart';
import 'package:expandly/route/screen_export.dart';
import 'package:expandly/services/category_service.dart';

import '../../../../constants.dart';

// Category data with icons for home page
class HomeCategoryModel {
  final String Function(BuildContext) nameGetter;
  final IconData icon;
  final String? route;

  HomeCategoryModel({
    required this.nameGetter,
    required this.icon,
    this.route,
  });
}

List<HomeCategoryModel> getHomeCategories() {
  return [
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.allCategories,
      icon: Icons.apps,
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.entertainment,
      icon: Icons.music_note,
      route: discoverScreenRoute,
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.restaurants,
      icon: Icons.restaurant,
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.services,
      icon: Icons.build,
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.shops,
      icon: Icons.shopping_bag,
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.businesses,
      icon: Icons.business,
      route: discoverScreenRoute,
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.education,
      icon: Icons.school,
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.health,
      icon: Icons.local_hospital,
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.sports,
      icon: Icons.sports_soccer,
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.beauty,
      icon: Icons.face,
    ),
  ];
}

class Categories extends StatelessWidget {
  const Categories({super.key});

  @override
  Widget build(BuildContext context) {
    return const _DynamicCategories();
  }
}

class _DynamicCategories extends StatefulWidget {
  const _DynamicCategories();

  @override
  State<_DynamicCategories> createState() => _DynamicCategoriesState();
}

class _DynamicCategoriesState extends State<_DynamicCategories> {
  List<CategoryModel> _remoteCategories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final categories = await CategoryService.getCategories();
    if (!mounted) return;
    setState(() {
      _remoteCategories = categories;
      _isLoading = false;
    });
  }

  IconData _iconForCategory(String title) {
    final value = title.toLowerCase();
    if (value.contains('all')) return Icons.apps;
    if (value.contains('entertain')) return Icons.music_note;
    if (value.contains('restaurant') || value.contains('food')) {
      return Icons.restaurant;
    }
    if (value.contains('service')) return Icons.build;
    if (value.contains('shop') || value.contains('store')) {
      return Icons.shopping_bag;
    }
    if (value.contains('business')) return Icons.business;
    if (value.contains('education') || value.contains('school')) {
      return Icons.school;
    }
    if (value.contains('health') || value.contains('medical')) {
      return Icons.local_hospital;
    }
    if (value.contains('sport')) return Icons.sports_soccer;
    if (value.contains('beauty')) return Icons.face;
    return Icons.category;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final chipHeight = (screenWidth * 0.10).clamp(34.0, 42.0);
    final chipHorizontalPadding = (screenWidth * 0.04).clamp(12.0, 18.0);
    final iconSize = (chipHeight * 0.52).clamp(16.0, 22.0);
    final fontSize = (screenWidth * 0.032).clamp(11.0, 14.0);

    final fallbackCategories = getHomeCategories()
        .map(
          (item) => (
            label: item.nameGetter(context),
            icon: item.icon,
            route: item.route,
          ),
        )
        .toList();

    final hasRemote = _remoteCategories.isNotEmpty;
    final remoteCategories = <({String label, IconData icon, String? route})>[
      (
        label: AppLocalizations.of(context)!.allCategories,
        icon: Icons.apps,
        route: null,
      ),
      ..._remoteCategories.map(
        (item) => (
          label: item.title,
          icon: _iconForCategory(item.title),
          route: discoverScreenRoute,
        ),
      ),
    ];

    final categories = hasRemote ? remoteCategories : fallbackCategories;

    if (_isLoading && !hasRemote) {
      return SizedBox(
        height: chipHeight,
        child: Center(child: AppSpinner(size: 6)),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ...List.generate(
            categories.length,
            (index) => Padding(
              padding: EdgeInsets.only(
                  left: index == 0 ? defaultPadding : defaultPadding / 2,
                  right: index == categories.length - 1 ? defaultPadding : 0),
              child: CategoryBtn(
                category: categories[index].label,
                icon: categories[index].icon,
                isActive: index == 0,
                height: chipHeight,
                iconSize: iconSize,
                fontSize: fontSize,
                horizontalPadding: chipHorizontalPadding,
                press: () {
                  if (categories[index].route != null) {
                    Navigator.pushNamed(context, categories[index].route!);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryBtn extends StatelessWidget {
  const CategoryBtn({
    super.key,
    required this.category,
    required this.icon,
    required this.isActive,
    required this.press,
    required this.height,
    required this.iconSize,
    required this.fontSize,
    required this.horizontalPadding,
  });

  final String category;
  final IconData icon;
  final bool isActive;
  final VoidCallback press;
  final double height;
  final double iconSize;
  final double fontSize;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: press,
      child: Container(
        height: height,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        decoration: BoxDecoration(
          color: isActive
              ? (Theme.of(context).brightness == Brightness.light
                  ? Colors.black
                  : primaryColor)
              : Colors.transparent,
          border: Border.all(
              color: isActive
                  ? Colors.transparent
                  : Theme.of(context).dividerColor),
          borderRadius: const BorderRadius.all(Radius.circular(30)),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: iconSize,
              color:
                  isActive ? Colors.white : Theme.of(context).iconTheme.color,
            ),
            const SizedBox(width: defaultPadding / 2),
            Text(
              category,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
                color: isActive
                    ? Colors.white
                    : Theme.of(context).textTheme.bodyLarge!.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
