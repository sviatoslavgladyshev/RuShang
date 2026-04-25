import 'package:flutter/material.dart';
import 'package:expandly/components/business/business_card.dart';
import 'package:expandly/components/category/category_card.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/category_model.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/screens/search/views/components/search_form.dart';
import 'package:expandly/services/business_service.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  List<BusinessModel> _businesses = [];
  bool _isLoading = true;
  String? _selectedCategory;
  String _searchQuery = '';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBusinesses();
  }

  Future<void> _loadBusinesses() async {
    setState(() => _isLoading = true);
    try {
      final businesses = await BusinessService.getBusinesses(limit: 60);
      if (!mounted) return;
      setState(() {
        _businesses = businesses;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.toString();
      });
    }
  }

  List<_DiscoverCategory> get _categories {
    final fallbackImages = {
      for (final item in demoCategoriesWithImage) item.title: item.image ?? '',
    };
    final byCategory = <String, BusinessModel>{};
    for (final business in _businesses) {
      final category = business.category.trim();
      if (category.isEmpty || byCategory.containsKey(category)) continue;
      byCategory[category] = business;
    }

    return byCategory.entries
        .map(
          (entry) => _DiscoverCategory(
            title: entry.key,
            image: entry.value.image.isNotEmpty
                ? entry.value.image
                : (fallbackImages[entry.key] ??
                    'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400&q=80'),
          ),
        )
        .toList()
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  }

  List<BusinessModel> get _visibleBusinesses {
    return _businesses.where((business) {
      final matchesCategory = _selectedCategory == null ||
          _selectedCategory!.isEmpty ||
          business.category == _selectedCategory;
      final query = _searchQuery.trim().toLowerCase();
      final searchableValues = <String>[
        business.title,
        business.category,
        business.description,
        if (business.address != null) business.address!,
      ];
      final matchesQuery = query.isEmpty ||
          searchableValues.any(
                (value) => value.trim().isNotEmpty &&
                    value.toLowerCase().contains(query),
              );
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      useSafeArea: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(defaultPadding),
            child: SearchForm(
              onChanged: (value) {
                setState(() => _searchQuery = value?.trim() ?? '');
              },
            ),
          ),
          if (_categories.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: defaultPadding,
                vertical: defaultPadding / 2,
              ),
              child: Text(
                l10n.categories,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            SizedBox(
              height: 120,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  return SizedBox(
                    width: 96,
                    child: CategoryCard(
                      image: category.image,
                      title: category.title,
                      press: () {
                        setState(() {
                          _selectedCategory =
                              category.title == _selectedCategory
                                  ? null
                                  : category.title;
                        });
                      },
                    ),
                  );
                },
                separatorBuilder: (_, __) =>
                    const SizedBox(width: defaultPadding / 2),
                itemCount: _categories.length,
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(
              defaultPadding,
              defaultPadding,
              defaultPadding,
              defaultPadding / 2,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _selectedCategory == null
                        ? (_searchQuery.isEmpty
                            ? 'All businesses'
                            : 'Results for "$_searchQuery"')
                        : _selectedCategory!,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                if (_selectedCategory != null || _searchQuery.isNotEmpty)
                  AppTextButton(
                    onPressed: () {
                      setState(() {
                        _selectedCategory = null;
                        _searchQuery = '';
                      });
                    },
                    child: const Text('Clear filter'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: AppSpinner())
                : _errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(defaultPadding * 2),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Unable to load businesses right now.',
                                style: Theme.of(context).textTheme.titleMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: defaultPadding / 2),
                              Text(
                                _errorMessage!,
                                style: Theme.of(context).textTheme.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: defaultPadding),
                              AppTextButton(
                                onPressed: _loadBusinesses,
                                child: const Text('Try again'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _visibleBusinesses.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(defaultPadding * 2),
                              child: Text(
                                'No businesses match your filters yet.',
                                style: Theme.of(context).textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadBusinesses,
                            child: GridView.builder(
                              padding: const EdgeInsets.all(defaultPadding),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                childAspectRatio: 0.7,
                                crossAxisSpacing: defaultPadding / 2,
                                mainAxisSpacing: defaultPadding / 2,
                              ),
                              itemCount: _visibleBusinesses.length,
                              itemBuilder: (context, index) {
                                final business = _visibleBusinesses[index];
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
          ),
        ],
      ),
    );
  }
}

class _DiscoverCategory {
  const _DiscoverCategory({
    required this.title,
    required this.image,
  });

  final String title;
  final String image;
}
