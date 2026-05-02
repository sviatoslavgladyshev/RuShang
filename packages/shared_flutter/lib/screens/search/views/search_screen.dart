import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/business/business_card.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/route/screen_export.dart';
import 'package:expandly/screens/search/views/components/search_form.dart';
import 'package:expandly/services/business_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _searchQuery = '';
  List<BusinessModel> _searchResults = [];
  String? _selectedCategory;
  bool _isSearching = false;

  List<String> get _categories {
    final categories = _searchResults
        .map((item) => item.category)
        .where((item) => item.trim().isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return categories;
  }

  List<BusinessModel> get _visibleResults {
    if (_selectedCategory == null || _selectedCategory!.isEmpty) {
      return _searchResults;
    }
    return _searchResults
        .where((item) => item.category == _selectedCategory)
        .toList();
  }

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
        debugPrint('Error searching: $e');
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
        padding: const EdgeInsets.fromLTRB(
          defaultPadding,
          defaultPadding / 2,
          defaultPadding,
          defaultPadding,
        ),
        child: Column(
          children: [
            SearchForm(
              onChanged: _performSearch,
            ),
            if (_categories.isNotEmpty) ...[
              const SizedBox(height: defaultPadding),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(AppLocalizations.of(context)!.all),
                      selected: _selectedCategory == null,
                      onSelected: (_) {
                        setState(() => _selectedCategory = null);
                      },
                    ),
                    const SizedBox(width: defaultPadding / 2),
                    ..._categories.map((category) => Padding(
                          padding:
                              const EdgeInsets.only(right: defaultPadding / 2),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: _selectedCategory == category,
                            onSelected: (_) {
                              setState(() => _selectedCategory = category);
                            },
                          ),
                        )),
                  ],
                ),
              ),
            ],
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
                      : _visibleResults.isEmpty
                          ? Center(
                              child: Text(
                                AppLocalizations.of(context)!.noResultsFound,
                                style: Theme.of(context).textTheme.bodyLarge,
                                textAlign: TextAlign.center,
                              ),
                            )
                          : GridView.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                childAspectRatio: 0.7,
                                crossAxisSpacing: defaultPadding / 2,
                                mainAxisSpacing: defaultPadding / 2,
                              ),
                              itemCount: _visibleResults.length,
                              itemBuilder: (context, index) {
                                final business = _visibleResults[index];
                                return BusinessCard(
                                  image: business.image,
                                  category: business.category,
                                  title: business.title,
                                  rating: business.rating,
                                  reviewCount: business.reviewCount,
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
          ],
        ),
      ),
    );
  }
}
