import 'package:flutter/material.dart';
import 'package:shop/components/business/business_card.dart';
import 'package:shop/components/business/secondary_business_card.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/route/route_constants.dart';

import '../../../../constants.dart';

class LoadedBusinessSection extends StatelessWidget {
  const LoadedBusinessSection({
    super.key,
    required this.title,
    required this.businesses,
    this.isSecondary = false,
  });

  final String title;
  final List<BusinessModel> businesses;
  final bool isSecondary;

  @override
  Widget build(BuildContext context) {
    if (businesses.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: defaultPadding / 2),
        Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        SizedBox(
          height: isSecondary ? 114 : 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: businesses.length,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(
                left: defaultPadding,
                right: index == businesses.length - 1 ? defaultPadding : 0,
              ),
              child: isSecondary
                  ? SecondaryBusinessCard(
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
                    )
                  : BusinessCard(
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

