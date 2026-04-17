import 'package:flutter/widgets.dart';
import 'package:expandly/components/business/business_card.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/route/route_constants.dart';

Widget buildPartnershipSuggestions(BuildContext context) {
  return const PartnershipSuggestionsCards(businesses: []);
}

class PartnershipSuggestionsCards extends StatelessWidget {
  const PartnershipSuggestionsCards({
    super.key,
    required this.businesses,
  });

  final List<BusinessModel> businesses;

  @override
  Widget build(BuildContext context) {
    if (businesses.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: defaultPadding),
        child: AppCard(
          padding: EdgeInsets.all(defaultPadding),
          child: Text('No partner recommendations yet.'),
        ),
      );
    }

    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: businesses.length,
        itemBuilder: (context, index) {
          final isFirst = index == 0;
          final isLast = index == businesses.length - 1;

          return Padding(
            padding: EdgeInsets.only(
              left: isFirst ? defaultPadding : defaultPadding / 4,
              right: isLast ? defaultPadding : defaultPadding / 4,
            ),
            child: BusinessCard(
              image: businesses[index].image,
              category: businesses[index].category,
              title: businesses[index].title,
              rating: businesses[index].rating,
              reviewCount: businesses[index].reviewCount,
              hideRating: true,
              showConnectButton: true,
              press: () {
                if (businesses[index].id != null) {
                  Navigator.pushNamed(
                    context,
                    productDetailsScreenRoute,
                    arguments: businesses[index].id,
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}
