import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/components/business/business_card.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/product_model.dart';

class KidsScreen extends StatelessWidget {
  const KidsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.businesses),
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
            itemCount: demoRecommendedBusinesses.length,
            itemBuilder: (context, index) {
              return BusinessCard(
                image: demoRecommendedBusinesses[index].image,
                category: demoRecommendedBusinesses[index].category,
                title: demoRecommendedBusinesses[index].title,
                rating: demoRecommendedBusinesses[index].rating,
                reviewCount: demoRecommendedBusinesses[index].reviewCount,
                press: () {},
              );
            },
          ),
        ),
      ),
    );
  }
}
