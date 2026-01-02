import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/components/business/business_card.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/product_model.dart';

class OnSaleScreen extends StatelessWidget {
  const OnSaleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.recommendedPlaces),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
              crossAxisSpacing: defaultPadding,
              mainAxisSpacing: defaultPadding,
            ),
            itemCount: demoFeaturedBusinesses.length,
            itemBuilder: (context, index) {
              return BusinessCard(
                image: demoFeaturedBusinesses[index].image,
                category: demoFeaturedBusinesses[index].category,
                title: demoFeaturedBusinesses[index].title,
                rating: demoFeaturedBusinesses[index].rating,
                reviewCount: demoFeaturedBusinesses[index].reviewCount,
                press: () {},
              );
            },
          ),
        ),
      ),
    );
  }
}
