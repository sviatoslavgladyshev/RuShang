import 'package:flutter/material.dart';
import 'package:expandly/l10n/app_localizations.dart';

import '../../../../constants.dart';
import 'categories.dart';
import 'offers_carousel.dart';

class OffersCarouselAndCategories extends StatelessWidget {
  const OffersCarouselAndCategories({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final titleSize = (screenWidth * 0.05).clamp(18.0, 22.0);
    final sectionSpacing = (screenWidth * 0.035).clamp(10.0, 16.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // While loading use 👇
        // const OffersSkelton(),
        const OffersCarousel(),
        SizedBox(height: sectionSpacing),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
          child: Text(
            AppLocalizations.of(context)!.categories,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.black
                      : Colors.white,
                  fontSize: titleSize,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        SizedBox(height: sectionSpacing / 2),
        // While loading use 👇
        // const CategoriesSkelton(),
        Categories(
          selectedCategory: selectedCategory,
          onCategorySelected: onCategorySelected,
        ),
        SizedBox(height: sectionSpacing / 2),
      ],
    );
  }
}
