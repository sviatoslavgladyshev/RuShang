import 'package:flutter/material.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/business/business_card.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/utils/business_storage.dart';
import 'package:expandly/services/business_service.dart';

class AllPartnershipSuggestionsScreen extends StatefulWidget {
  const AllPartnershipSuggestionsScreen({super.key});

  @override
  State<AllPartnershipSuggestionsScreen> createState() => _AllPartnershipSuggestionsScreenState();
}

class _AllPartnershipSuggestionsScreenState extends State<AllPartnershipSuggestionsScreen> {
  bool _isLoading = true;
  List<BusinessModel> _businesses = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBusinesses();
  }

  Future<void> _loadBusinesses() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Get all businesses from Firebase
      final allBusinesses = await BusinessService.getBusinesses(limit: 100);
      
      // Get my businesses to filter out
      final myBusinessTitles = BusinessStorage.getPublishedBusinesses()
          .map((b) => b.title)
          .toSet();
      
      // Filter out own businesses
      final otherBusinesses = allBusinesses
          .where((b) => !myBusinessTitles.contains(b.title))
          .toList();
      
      if (mounted) {
        setState(() {
          _businesses = otherBusinesses;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading partnership suggestions: $e');
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(l10n.partnershipSuggestions),
      ),
      body: _isLoading
          ? const Center(child: AppSpinner())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.noRecommendations,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: defaultPadding),
                      ShadcnPrimaryButton(
                        onPressed: _loadBusinesses,
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                )
              : _businesses.isEmpty
                  ? Center(
                      child: Text(
                        l10n.noRecommendations,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadBusinesses,
                      child: GridView.builder(
                        padding: const EdgeInsets.all(defaultPadding),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.7,
                          crossAxisSpacing: defaultPadding,
                          mainAxisSpacing: defaultPadding,
                        ),
                        itemCount: _businesses.length,
                        itemBuilder: (context, index) {
                          final business = _businesses[index];

                          return BusinessCard(
                            image: business.image,
                            category: business.category,
                            title: business.title,
                            rating: business.rating,
                            reviewCount: business.reviewCount,
                            hideRating: true,
                            showConnectButton: true,
                            press: () {
                              Navigator.pushNamed(
                                context,
                                productDetailsScreenRoute,
                                arguments: business.id,
                              );
                            },
                          );
                        },
                      ),
                    ),
    );
  }
}

