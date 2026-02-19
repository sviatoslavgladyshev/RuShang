import 'package:flutter/material.dart';
import 'package:shop/components/business/business_card.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/utils/business_storage.dart';

class MyBusinessesSection extends StatelessWidget {
  const MyBusinessesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final businesses = BusinessStorage.getPublishedBusinesses();
    
    if (businesses.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.myBusinesses,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              AppTextButton(
                onPressed: () {
                  Navigator.pushNamed(context, myBusinessesScreenRoute);
                },
                child: Text(AppLocalizations.of(context)!.all),
              ),
            ],
          ),
        ),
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
                  Navigator.pushNamed(context, productDetailsScreenRoute);
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

