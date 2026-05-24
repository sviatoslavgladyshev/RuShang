import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/category_model.dart';
import 'package:expandly/route/screen_export.dart';
import 'package:expandly/services/category_service.dart';
import 'package:expandly/utils/category_translator.dart';

import '../../../../constants.dart';

// Category data with icons for home page
class HomeCategoryModel {
  final String Function(BuildContext) nameGetter;
  final IconData icon;
  final String? route;
  final String value;

  HomeCategoryModel({
    required this.nameGetter,
    required this.icon,
    this.route,
    required this.value,
  });
}

List<HomeCategoryModel> getHomeCategories() {
  return [
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.allCategories,
      icon: Icons.apps,
      value: 'all',
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.entertainment,
      icon: Icons.music_note,
      route: discoverScreenRoute,
      value: 'entertainment',
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.restaurants,
      icon: Icons.restaurant,
      value: 'restaurants',
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.services,
      icon: Icons.build,
      value: 'services',
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.shops,
      icon: Icons.shopping_bag,
      value: 'shops',
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.businesses,
      icon: Icons.business,
      route: discoverScreenRoute,
      value: 'businesses',
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.education,
      icon: Icons.school,
      value: 'education',
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.health,
      icon: Icons.local_hospital,
      value: 'health',
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.sports,
      icon: Icons.sports_soccer,
      value: 'sports',
    ),
    HomeCategoryModel(
      nameGetter: (context) => AppLocalizations.of(context)!.beauty,
      icon: Icons.face,
      value: 'beauty',
    ),
  ];
}

class Categories extends StatelessWidget {
  const Categories({
    super.key,
    this.selectedCategory,
    this.onCategorySelected,
  });

  final String? selectedCategory;
  final ValueChanged<String>? onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return _DynamicCategories(
      selectedCategory: selectedCategory,
      onCategorySelected: onCategorySelected,
    );
  }
}

class _DynamicCategories extends StatefulWidget {
  const _DynamicCategories({
    this.selectedCategory,
    this.onCategorySelected,
  });

  final String? selectedCategory;
  final ValueChanged<String>? onCategorySelected;

  @override
  State<_DynamicCategories> createState() => _DynamicCategoriesState();
}

class _DynamicCategoriesState extends State<_DynamicCategories> {
  List<CategoryModel> _remoteCategories = [];
  bool _isLoading = true;
  String _selectedCategory = 'all';

  String _normalizedCategoryValue(String value) {
    final normalized = value.toLowerCase().trim();
    if (normalized == 'all' ||
        normalized == 'allcategories' ||
        normalized == 'all_categories') {
      return 'all';
    }
    return normalized;
  }

  Color _chipColorForCategory(String title) {
    final value = title.toLowerCase();

    if (value.contains('all') ||
        value.contains('все') ||
        value.contains('全部')) {
      return blackColor;
    }
    if (value.contains('entertain') ||
        value.contains('развлеч') ||
        value.contains('娱乐')) {
      return const Color(0xFF00B887);
    }
    if (value.contains('restaurant') ||
        value.contains('food') ||
        value.contains('рестора') ||
        value.contains('еда') ||
        value.contains('餐')) {
      return const Color(0xFFE63946);
    }
    if (value.contains('service') ||
        value.contains('услуг') ||
        value.contains('服务')) {
      return const Color(0xFF3A86FF);
    }
    if (value.contains('shop') ||
        value.contains('store') ||
        value.contains('магаз') ||
        value.contains('商店')) {
      return const Color(0xFFFF8500);
    }
    if (value.contains('business') ||
        value.contains('бизнес') ||
        value.contains('商业')) {
      return const Color(0xFF8B5CF6);
    }
    if (value.contains('education') ||
        value.contains('school') ||
        value.contains('образова') ||
        value.contains('教育')) {
      return const Color(0xFF8338EC);
    }
    if (value.contains('health') ||
        value.contains('medical') ||
        value.contains('здоров') ||
        value.contains('健康')) {
      return const Color(0xFF4A90E2);
    }
    if (value.contains('sport') ||
        value.contains('спорт') ||
        value.contains('运动')) {
      return const Color(0xFF1D3557);
    }
    if (value.contains('beauty') ||
        value.contains('красот') ||
        value.contains('美容')) {
      return const Color(0xFFFF006E);
    }

    return blackColor;
  }

  @override
  void initState() {
    super.initState();
    _selectedCategory = _normalizedCategoryValue(
      widget.selectedCategory?.trim().isNotEmpty == true
          ? widget.selectedCategory!.trim()
          : 'all',
    );
    _loadCategories();
  }

  @override
  void didUpdateWidget(covariant _DynamicCategories oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.selectedCategory;
    if (next != null && next.trim().isNotEmpty) {
      final normalized = _normalizedCategoryValue(next);
      if (normalized != _selectedCategory) {
        setState(() {
          _selectedCategory = normalized;
        });
      }
    }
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

    if (value.contains('all') ||
        value.contains('все') ||
        value.contains('全部')) {
      return Icons.apps;
    }
    if (value.contains('entertain') ||
        value.contains('развлеч') ||
        value.contains('娱乐')) {
      return Icons.music_note;
    }
    if (value.contains('restaurant') ||
        value.contains('food') ||
        value.contains('рестора') ||
        value.contains('еда') ||
        value.contains('餐')) {
      return Icons.restaurant;
    }
    if (value.contains('service') ||
        value.contains('услуг') ||
        value.contains('服务')) {
      return Icons.build;
    }
    if (value.contains('shop') ||
        value.contains('store') ||
        value.contains('магаз') ||
        value.contains('商店')) {
      return Icons.shopping_bag;
    }
    if (value.contains('business') ||
        value.contains('бизнес') ||
        value.contains('商业')) {
      return Icons.business;
    }
    if (value.contains('education') ||
        value.contains('school') ||
        value.contains('образова') ||
        value.contains('教育')) {
      return Icons.school;
    }
    if (value.contains('health') ||
        value.contains('medical') ||
        value.contains('здоров') ||
        value.contains('健康')) {
      return Icons.local_hospital;
    }
    if (value.contains('sport') ||
        value.contains('спорт') ||
        value.contains('运动')) {
      return Icons.sports_soccer;
    }
    if (value.contains('beauty') ||
        value.contains('красот') ||
        value.contains('美容')) {
      return Icons.face;
    }

    return Icons.category;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final chipHeight = (screenWidth * 0.112).clamp(40.0, 48.0);
    final chipHorizontalPadding = (screenWidth * 0.042).clamp(14.0, 20.0);
    final iconSize = (chipHeight * 0.46).clamp(17.0, 21.0);
    final fontSize = (screenWidth * 0.033).clamp(12.0, 14.0);

    final fallbackCategories = getHomeCategories()
        .map(
          (item) => (
            label: item.nameGetter(context),
            icon: item.icon,
            route: item.route,
            value: item.value,
            accentColor: _chipColorForCategory(item.nameGetter(context)),
          ),
        )
        .toList();

    final hasRemote = _remoteCategories.isNotEmpty;
    final remoteCategories =
        <({
          String label,
          IconData icon,
          String? route,
          String value,
          Color accentColor,
        })>[
      (
        label: AppLocalizations.of(context)!.allCategories,
        icon: Icons.apps,
        route: null,
        value: 'all',
        accentColor:
            _chipColorForCategory(AppLocalizations.of(context)!.allCategories),
      ),
      ..._remoteCategories.map(
        (item) => (
          label: translateCategory(context, item.title),
          icon: _iconForCategory(item.title),
          route: discoverScreenRoute,
          value: _normalizedCategoryValue(item.title),
          accentColor: _chipColorForCategory(item.title),
        ),
      ),
    ];

    final categories = hasRemote ? remoteCategories : fallbackCategories;

    if (_isLoading && !hasRemote) {
      return SizedBox(
        height: chipHeight,
        child: const Center(child: AppSpinner(size: 6)),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      clipBehavior: Clip.none,
      child: Row(
        children: [
          ...List.generate(
            categories.length,
            (index) => Padding(
              padding: EdgeInsets.only(
                left: index == 0 ? defaultPadding : 10,
                right: index == categories.length - 1 ? defaultPadding : 0,
              ),
              child: CategoryBtn(
                category: categories[index].label,
                icon: categories[index].icon,
                isActive:
                    _normalizedCategoryValue(categories[index].value) ==
                    _selectedCategory,
                height: chipHeight,
                iconSize: iconSize,
                fontSize: fontSize,
                horizontalPadding: chipHorizontalPadding,
                accentColor: categories[index].accentColor,
                press: () {
                  final selectedValue =
                      _normalizedCategoryValue(categories[index].value);
                  setState(() {
                    _selectedCategory = selectedValue;
                  });
                  widget.onCategorySelected?.call(selectedValue);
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
    required this.accentColor,
  });

  final String category;
  final IconData icon;
  final bool isActive;
  final VoidCallback press;
  final double height;
  final double iconSize;
  final double fontSize;
  final double horizontalPadding;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = accentColor;

    final inactiveBackground = isDark
        ? Colors.white.withValues(alpha: 0.06)
      : whiteColor;

    final inactiveBorder = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.07);

    final inactiveText = isDark ? whiteColor : blackColor80;

    final inactiveIconBackground = accentColor.withValues(
      alpha: isDark ? 0.18 : 0.12,
    );

    return AnimatedScale(
      scale: isActive ? 1.02 : 1,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        onTap: press,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          height: height,
          decoration: BoxDecoration(
            color: isActive ? activeColor : inactiveBackground,
            border: Border.all(
              color: isActive ? Colors.transparent : inactiveBorder,
            ),
            borderRadius: const BorderRadius.all(Radius.circular(999)),
            boxShadow: [
              if (isActive)
                BoxShadow(
                  color: activeColor.withValues(alpha: isDark ? 0.30 : 0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              if (!isActive && !isDark)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: isActive ? iconSize + 4 : iconSize + 10,
                  height: isActive ? iconSize + 4 : iconSize + 10,
                  decoration: BoxDecoration(
                    color: isActive
                        ? Colors.white.withValues(alpha: 0.18)
                        : inactiveIconBackground,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: iconSize,
                    color: isActive ? Colors.white : accentColor,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  category,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: fontSize,
                    height: 1,
                    letterSpacing: -0.1,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                    color: isActive ? Colors.white : inactiveText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}