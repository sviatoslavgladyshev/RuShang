import 'package:flutter/material.dart';
import 'package:shop/components/business/business_card.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/route/screen_export.dart';

import '../../../../constants.dart';

class PopularProducts extends StatelessWidget {
  const PopularProducts({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Text(
            AppLocalizations.of(context)!.popularPlaces,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        // While loading use 👇
        // const ProductsSkelton(),
        SizedBox(
          height: 220,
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
              child: BusinessCard(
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
