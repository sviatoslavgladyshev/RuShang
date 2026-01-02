import 'package:flutter/material.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/category_model.dart';
import 'package:shop/route/screen_export.dart';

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
      route: onSaleScreenRoute,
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
      route: kidsScreenRoute,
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
  const Categories({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final homeCategories = getHomeCategories();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ...List.generate(
            homeCategories.length,
            (index) => Padding(
              padding: EdgeInsets.only(
                  left: index == 0 ? defaultPadding : defaultPadding / 2,
                  right:
                      index == homeCategories.length - 1 ? defaultPadding : 0),
              child: CategoryBtn(
                category: homeCategories[index].nameGetter(context),
                icon: homeCategories[index].icon,
                isActive: index == 0,
                press: () {
                  if (homeCategories[index].route != null) {
                    Navigator.pushNamed(context, homeCategories[index].route!);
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
  });

  final String category;
  final IconData icon;
  final bool isActive;
  final VoidCallback press;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: press,
      borderRadius: const BorderRadius.all(Radius.circular(30)),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
        decoration: BoxDecoration(
          color: isActive ? primaryColor : Colors.transparent,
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
              size: 20,
              color: isActive
                  ? Colors.white
                  : Theme.of(context).iconTheme.color,
            ),
            const SizedBox(width: defaultPadding / 2),
            Text(
              category,
              style: TextStyle(
                fontSize: 12,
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
