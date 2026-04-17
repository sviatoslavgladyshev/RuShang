import 'package:flutter/material.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/core/text_styles.dart';

import '/components/Banner/M/banner_m_with_counter.dart';
import '../../../../components/business/business_card.dart';
import '../../../../constants.dart';

class LoadedFlashSale extends StatelessWidget {
  const LoadedFlashSale({
    super.key,
    required this.businesses,
  });

  final List<BusinessModel> businesses;

  @override
  Widget build(BuildContext context) {
    if (businesses.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BannerMWithCounter(
          duration: const Duration(hours: 8),
          text: AppLocalizations.of(context)!.recommendedForYou,
          press: () {},
        ),
        const SizedBox(height: defaultPadding / 2),
        SectionTitle(
          title: AppLocalizations.of(context)!.recommendedPlaces,
          textStyle: Theme.of(context).textTheme.titleSmall,
          padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
        ),
        const SizedBox(height: defaultPadding / 2),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: businesses.length,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(
                left: defaultPadding,
                right: index == businesses.length - 1 ? defaultPadding : 0,
              ),
              child: BusinessCard(
                image: businesses[index].image,
                category: businesses[index].category,
                title: businesses[index].title,
                rating: businesses[index].rating,
                reviewCount: businesses[index].reviewCount,
                press: () {
                  Navigator.pushNamed(
                    context,
                    productDetailsScreenRoute,
                    arguments: businesses[index].id,
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
