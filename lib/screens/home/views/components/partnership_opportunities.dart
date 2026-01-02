import 'package:flutter/material.dart';
import 'package:shop/components/business/business_card.dart';
import 'package:shop/constants.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/utils/business_storage.dart';

class PartnershipOpportunities extends StatelessWidget {
  const PartnershipOpportunities({super.key});

  @override
  Widget build(BuildContext context) {
    // Get all businesses except the ones published by this business
    final myBusinessTitles = BusinessStorage.getPublishedBusinesses()
        .map((b) => b.title)
        .toSet();
    
    final allBusinesses = [
      ...demoPopularBusinesses,
      ...demoFeaturedBusinesses,
      ...demoRecommendedBusinesses,
    ];
    
    // Filter out own businesses
    final otherBusinesses = allBusinesses
        .where((b) => !myBusinessTitles.contains(b.title))
        .toList();
    
    if (otherBusinesses.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Text(
            'Возможности для партнерства',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: otherBusinesses.length,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(
                left: defaultPadding,
                right: index == otherBusinesses.length - 1 ? defaultPadding : 0,
              ),
              child: BusinessCard(
                image: otherBusinesses[index].image,
                category: otherBusinesses[index].category,
                title: otherBusinesses[index].title,
                rating: otherBusinesses[index].rating,
                reviewCount: otherBusinesses[index].reviewCount,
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





