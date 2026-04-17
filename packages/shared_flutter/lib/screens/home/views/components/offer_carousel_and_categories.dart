import 'package:flutter/material.dart';
import 'package:expandly/l10n/app_localizations.dart';

import '../../../../constants.dart';
import 'categories.dart';
import 'offers_carousel.dart';

class OffersCarouselAndCategories extends StatelessWidget {
  const OffersCarouselAndCategories({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // While loading use 👇
        // const OffersSkelton(),
        const OffersCarousel(),
        const SizedBox(height: defaultPadding),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
          child: Text(
            AppLocalizations.of(context)!.categories,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        const SizedBox(height: defaultPadding / 2),
        // While loading use 👇
        // const CategoriesSkelton(),
        const Categories(),
        const SizedBox(height: defaultPadding / 2),
      ],
    );
  }
}
