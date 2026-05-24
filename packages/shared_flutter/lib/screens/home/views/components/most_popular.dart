import 'package:flutter/material.dart';
import 'package:expandly/components/business/secondary_business_card.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/services/business_service.dart';

import '../../../../constants.dart';
import '../../../../route/route_constants.dart';

class MostPopular extends StatefulWidget {
  const MostPopular({
    super.key,
  });

  @override
  State<MostPopular> createState() => _MostPopularState();
}

class _MostPopularState extends State<MostPopular> {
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
        const SizedBox(height: defaultPadding / 2),
        Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Text(
            AppLocalizations.of(context)!.mostPopular,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        if (_isLoading)
          const SizedBox(
            height: 114,
            child: Center(child: AppSpinner()),
          )
        else if (_businesses.isEmpty)
          const SizedBox.shrink()
        else
          SizedBox(
            height: 114,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _businesses.length,
              itemBuilder: (context, index) => Padding(
                padding: EdgeInsets.only(
                  left: defaultPadding,
                  right: index == _businesses.length - 1 ? defaultPadding : 0,
                ),
                child: SecondaryBusinessCard(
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
