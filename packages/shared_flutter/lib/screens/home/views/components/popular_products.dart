import 'package:flutter/material.dart';
import 'package:expandly/components/business/business_card.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/route/screen_export.dart';
import 'package:expandly/services/business_service.dart';

import '../../../../constants.dart';

class PopularProducts extends StatefulWidget {
  const PopularProducts({
    super.key,
  });

  @override
  State<PopularProducts> createState() => _PopularProductsState();
}

class _PopularProductsState extends State<PopularProducts> {
  List<BusinessModel> _businesses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBusinesses();
  }

  Future<void> _loadBusinesses() async {
    try {
      final businesses = await BusinessService.getPopularBusinesses(limit: 10);
      if (mounted) {
        setState(() {
          _businesses = businesses;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading popular businesses: $e');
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
        Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Text(
            AppLocalizations.of(context)!.popularPlaces,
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
          )
      ],
    );
  }
}
