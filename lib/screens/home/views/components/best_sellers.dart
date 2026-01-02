import 'package:flutter/material.dart';
import 'package:shop/components/business/business_card.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/product_model.dart';

import '../../../../constants.dart';
import '../../../../route/route_constants.dart';

class BestSellers extends StatelessWidget {
  const BestSellers({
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
            AppLocalizations.of(context)!.bestPlaces,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        // While loading use 👇
        // const ProductsSkelton(),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            // Find demoRecommendedBusinesses on models/product_model.dart
            itemCount: demoRecommendedBusinesses.length,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(
                left: defaultPadding,
                right: index == demoRecommendedBusinesses.length - 1
                    ? defaultPadding
                    : 0,
              ),
              child: BusinessCard(
                image: demoRecommendedBusinesses[index].image,
                category: demoRecommendedBusinesses[index].category,
                title: demoRecommendedBusinesses[index].title,
                rating: demoRecommendedBusinesses[index].rating,
                reviewCount: demoRecommendedBusinesses[index].reviewCount,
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
