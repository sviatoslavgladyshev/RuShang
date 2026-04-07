import 'package:flutter/material.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/components/business/business_card.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/route/screen_export.dart';
import 'package:shop/screens/search/views/components/search_form.dart';
import 'package:shop/services/business_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _searchQuery = '';
  List<BusinessModel> _searchResults = [];
  bool _isSearching = false;

  Future<void> _performSearch(String? query) async {
    final searchQuery = query ?? '';

    setState(() {
      _searchQuery = searchQuery;
      if (searchQuery.isEmpty) {
        _searchResults = [];
        _isSearching = false;
      } else {
        _isSearching = true;
      }
    });

    if (searchQuery.isNotEmpty) {
      try {
        final results = await BusinessService.searchBusinesses(searchQuery);
        if (mounted) {
          setState(() {
            _searchResults = results;
            _isSearching = false;
          });
        }
      } catch (e) {
        print('Error searching: $e');
        if (mounted) {
          setState(() {
            _isSearching = false;
          });
      }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(AppLocalizations.of(context)!.search),
      ),
      useSafeArea: true,
      body: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Column(
            children: [
              SearchForm(
                onChanged: _performSearch,
              ),
              const SizedBox(height: defaultPadding * 2),
              Expanded(
                child: _searchQuery.isEmpty
                    ? Center(
                        child: Text(
                          AppLocalizations.of(context)!.search,
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      )
                    : _isSearching
                        ? const Center(child: AppSpinner())
                    : _searchResults.isEmpty
                        ? Center(
                            child: Text(
                              AppLocalizations.of(context)!.noResultsFound,
                              style: Theme.of(context).textTheme.bodyLarge,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : GridView.builder(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              childAspectRatio: 0.7,
                              crossAxisSpacing: defaultPadding / 2,
                              mainAxisSpacing: defaultPadding / 2,
                            ),
                            itemCount: _searchResults.length,
                            itemBuilder: (context, index) {
                              final business = _searchResults[index];
                              return BusinessCard(
                                image: business.image,
                                category: business.category,
                                title: business.title,
                                rating: business.rating,
                                reviewCount: business.reviewCount,
                                press: () {
                                  Navigator.pushNamed(
                                      context, productDetailsScreenRoute,
                                      arguments: index.isEven);
                                },
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
    );
  }
}
