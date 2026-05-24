import 'package:flutter/material.dart';
import 'package:expandly/components/business/business_card.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/services/business_service.dart';

class PartnershipOpportunities extends StatefulWidget {
  const PartnershipOpportunities({super.key});

  @override
  State<PartnershipOpportunities> createState() =>
      _PartnershipOpportunitiesState();
}

class _PartnershipOpportunitiesState extends State<PartnershipOpportunities> {
  List<BusinessModel> _businesses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBusinesses();
  }

  Future<void> _loadBusinesses() async {
    try {
      final allBusinesses = await BusinessService.getBusinesses(limit: 20);
      final ownBusinesses = await BusinessService.getMyBusinesses();
      final ownBusinessIds = ownBusinesses
          .map((business) => business.id)
          .whereType<String>()
          .toSet();

      final otherBusinesses = allBusinesses
          .where((business) => !ownBusinessIds.contains(business.id))
          .toList();

      if (mounted) {
        setState(() {
          _businesses = otherBusinesses;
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
          child: Text(
            'Возможности для партнерства',
            style: Theme.of(context).textTheme.titleSmall,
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
