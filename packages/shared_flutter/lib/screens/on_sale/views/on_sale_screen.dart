import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/components/business/business_card.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/services/business_service.dart';

class OnSaleScreen extends StatefulWidget {
  const OnSaleScreen({super.key});

  @override
  State<OnSaleScreen> createState() => _OnSaleScreenState();
}

class _OnSaleScreenState extends State<OnSaleScreen> {
  List<BusinessModel> _businesses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBusinesses();
  }

  Future<void> _loadBusinesses() async {
    try {
      final businesses = await BusinessService.getFeaturedBusinesses(limit: 20);
      if (mounted) {
        setState(() {
          _businesses = businesses;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading businesses: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(AppLocalizations.of(context)!.recommendedPlaces),
      ),
      useSafeArea: true,
      body: _isLoading
            ? const Center(child: AppSpinner())
            : _businesses.isEmpty
                ? Center(
                    child: Text(AppLocalizations.of(context)!.noResultsFound),
                  )
                : Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
              crossAxisSpacing: defaultPadding,
              mainAxisSpacing: defaultPadding,
            ),
                      itemCount: _businesses.length,
            itemBuilder: (context, index) {
              return BusinessCard(
                          image: _businesses[index].image,
                          category: _businesses[index].category,
                          title: _businesses[index].title,
                          rating: _businesses[index].rating,
                          reviewCount: _businesses[index].reviewCount,
                press: () {},
              );
            },
          ),
        ),
    );
  }
}
