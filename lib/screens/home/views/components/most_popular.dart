import 'package:flutter/material.dart';
import 'package:shop/components/business/secondary_business_card.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/product_model.dart';

import '../../../../constants.dart';
import '../../../../route/route_constants.dart';

class MostPopular extends StatelessWidget {
  const MostPopular({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: defaultPadding / 2),
        Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Text(
            AppLocalizations.of(context)!.mostPopular,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        // While loading use 👇
        // SeconderyProductsSkelton(),
        SizedBox(
          height: 114,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            // Find demoPopularBusinesses on models/product_model.dart
            itemCount: demoPopularBusinesses.length,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(
                left: defaultPadding,
                right: index == demoPopularBusinesses.length - 1
                    ? defaultPadding
                    : 0,
              ),
              child: SecondaryBusinessCard(
                image: demoPopularBusinesses[index].image,
                category: demoPopularBusinesses[index].category,
                title: demoPopularBusinesses[index].title,
                rating: demoPopularBusinesses[index].rating,
                reviewCount: demoPopularBusinesses[index].reviewCount,
                press: () {
                  Navigator.pushNamed(context, productDetailsScreenRoute,
                      arguments: index.isEven);
                },
              ),
            ),
          ),
        )
      ],
    );
  }
}
