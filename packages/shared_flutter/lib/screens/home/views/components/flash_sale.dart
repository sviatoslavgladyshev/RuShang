import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/services/business_service.dart';

import '/components/Banner/M/banner_m_with_counter.dart';
import '../../../../components/business/business_card.dart';
import '../../../../constants.dart';

class FlashSale extends StatefulWidget {
  const FlashSale({
    super.key,
  });

  @override
  State<FlashSale> createState() => _FlashSaleState();
}

class _FlashSaleState extends State<FlashSale> {
  List<BusinessModel> _businesses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBusinesses();
  }

  Future<void> _loadBusinesses() async {
    try {
      final businesses = await BusinessService.getFeaturedBusinesses(limit: 10);
      if (mounted) {
        setState(() {
          _businesses = businesses;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading featured businesses: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // While loading show 👇
        // const BannerMWithCounterSkelton(),
        BannerMWithCounter(
          duration: const Duration(hours: 8),
          text: AppLocalizations.of(context)!.recommendedForYou,
          press: () {
            Navigator.pushNamed(context, allRecommendationsScreenRoute);
          },
        ),
        const SizedBox(height: defaultPadding / 2),
        Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Text(
            AppLocalizations.of(context)!.recommendedPlaces,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        if (_isLoading)
          const SizedBox(
            height: 220,
            child: Center(child: AppSpinner()),
          )
        else if (_businesses.isEmpty)
          const SizedBox.shrink()
        else
          SizedBox(
            height: 220,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _businesses.length,
              itemBuilder: (context, index) => Padding(
                padding: EdgeInsets.only(
                  left: defaultPadding,
                  right: index == _businesses.length - 1 ? defaultPadding : 0,
                ),
                child: BusinessCard(
                  image: _businesses[index].image,
                  category: _businesses[index].category,
                  title: _businesses[index].title,
                  rating: _businesses[index].rating,
                  reviewCount: _businesses[index].reviewCount,
                  press: () {
                    Navigator.pushNamed(
                      context,
                      productDetailsScreenRoute,
                      arguments: _businesses[index].id,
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
