import 'package:flutter/material.dart';
import 'package:expandly/components/business/business_card.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/services/business_service.dart';

class MyBusinessesSection extends StatefulWidget {
  const MyBusinessesSection({super.key});

  @override
  State<MyBusinessesSection> createState() => _MyBusinessesSectionState();
}

class _MyBusinessesSectionState extends State<MyBusinessesSection> {
  List<BusinessModel> _businesses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBusinesses();
  }

  Future<void> _loadBusinesses() async {
    try {
      final businesses = await BusinessService.getMyBusinesses();
      if (!mounted) return;
      setState(() {
        _businesses = businesses;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 220,
        child: Center(child: AppSpinner()),
      );
    }

    if (_businesses.isEmpty) {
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
