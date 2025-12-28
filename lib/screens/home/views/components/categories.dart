import 'package:flutter/material.dart';
import 'package:shop/models/category_model.dart';
import 'package:shop/route/screen_export.dart';

import '../../../../constants.dart';

// Category data with icons for home page
class HomeCategoryModel {
  final String name;
  final IconData icon;
  final String? route;

  HomeCategoryModel({
    required this.name,
    required this.icon,
    this.route,
  });
}

final List<HomeCategoryModel> homeCategories = [
  HomeCategoryModel(name: "Все категории", icon: Icons.apps),
  HomeCategoryModel(name: "Развлечения", icon: Icons.music_note, route: onSaleScreenRoute),
  HomeCategoryModel(name: "Рестораны", icon: Icons.restaurant),
  HomeCategoryModel(name: "Услуги", icon: Icons.build),
  HomeCategoryModel(name: "Магазины", icon: Icons.shopping_bag),
  HomeCategoryModel(name: "Бизнесы", icon: Icons.business, route: kidsScreenRoute),
  HomeCategoryModel(name: "Образование", icon: Icons.school),
  HomeCategoryModel(name: "Здоровье", icon: Icons.local_hospital),
  HomeCategoryModel(name: "Спорт", icon: Icons.sports_soccer),
  HomeCategoryModel(name: "Красота", icon: Icons.face),
];

class Categories extends StatelessWidget {
  const Categories({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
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
                category: homeCategories[index].name,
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
