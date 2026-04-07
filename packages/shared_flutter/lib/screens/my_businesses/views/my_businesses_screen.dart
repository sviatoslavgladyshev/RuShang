import 'package:flutter/material.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:shop/components/business/business_card.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/utils/business_storage.dart';

class MyBusinessesScreen extends StatelessWidget {
  const MyBusinessesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final businesses = BusinessStorage.getPublishedBusinesses();
    
    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(AppLocalizations.of(context)!.myBusinesses),
      ),
      body: businesses.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.business_center,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: defaultPadding),
                  Text(
                    AppLocalizations.of(context)!.noPublishedBusinesses,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: defaultPadding),
                  ShadcnPrimaryButton(
                    onPressed: () {
                      Navigator.pushNamed(context, businessPublishScreenRoute);
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.add, size: 18, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(AppLocalizations.of(context)!.publishBusiness),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(defaultPadding),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200.0,
                mainAxisSpacing: defaultPadding,
                crossAxisSpacing: defaultPadding,
                childAspectRatio: 0.66,
              ),
              itemCount: businesses.length,
              itemBuilder: (context, index) {
                final business = businesses[index];
                return BusinessCard(
                  image: business.image,
                  category: business.category,
                  title: business.title,
                  rating: business.rating,
                  reviewCount: business.reviewCount,
                  press: () {
                    Navigator.pushNamed(context, productDetailsScreenRoute);
                  },
                );
              },
            ),
    );
  }
}

