import 'package:flutter/material.dart';
import 'package:expandly/components/business/business_card.dart';
import 'package:expandly/components/business/secondary_business_card.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/core/text_styles.dart';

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
        SectionTitle(title: title),
        const SizedBox(height: defaultPadding / 2),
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
