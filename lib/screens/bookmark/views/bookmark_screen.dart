import 'package:flutter/material.dart';
import 'package:shop/components/business/business_card.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/utils/account_type_manager.dart';
import 'package:shop/utils/business_storage.dart';
import 'package:shop/services/business_service.dart';

import '../../../constants.dart';

class BookmarkScreen extends StatefulWidget {
  const BookmarkScreen({super.key});

  @override
  State<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends State<BookmarkScreen> {
  String? _selectedCategory;
  String? _selectedLocation;
  String? _sortBy;
  List<BusinessModel> _firebaseBusinesses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBusinesses();
  }

  Future<void> _loadBusinesses() async {
    try {
      final businesses = await BusinessService.getBusinesses(limit: 50);
      if (mounted) {
        setState(() {
          _firebaseBusinesses = businesses;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading businesses: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  List<BusinessModel> get _allBusinesses {
    if (AccountTypeManager.isBusiness()) {
      // For business accounts, show their published businesses + other businesses for partnerships
      final myBusinessTitles = BusinessStorage.getPublishedBusinesses()
          .map((b) => b.title)
          .toSet();
      
      final allBusinesses = [
        ...BusinessStorage.getPublishedBusinesses(),
        ..._firebaseBusinesses,
      ];
      
      // Remove duplicates (in case a published business matches a demo one)
      final seen = <String>{};
      return allBusinesses.where((business) {
        if (seen.contains(business.title)) {
          return false;
        }
        seen.add(business.title);
        return true;
      }).toList();
    } else {
      // For individual accounts, show all businesses from Firebase
      return _firebaseBusinesses;
    }
  }

  List<BusinessModel> get _filteredMyBusinesses {
    var filtered = _myBusinesses;

    // Filter by category
    if (_selectedCategory != null && _selectedCategory!.isNotEmpty) {
      filtered = filtered
          .where((b) => b.category == _selectedCategory)
          .toList();
    }

    // Filter by location
    if (_selectedLocation != null && _selectedLocation!.isNotEmpty) {
      filtered = filtered
          .where((b) =>
              b.address != null &&
              b.address!.contains(_selectedLocation!))
          .toList();
    }

    // Sort
    if (_sortBy != null) {
      switch (_sortBy) {
        case 'rating':
          filtered.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
          break;
        case 'reviews':
          filtered.sort((a, b) => (b.reviewCount ?? 0).compareTo(a.reviewCount ?? 0));
          break;
        case 'name':
          filtered.sort((a, b) => a.title.compareTo(b.title));
          break;
      }
    }

    return filtered;
  }

  List<BusinessModel> get _filteredOtherBusinesses {
    var filtered = _otherBusinesses;

    // Filter by category
    if (_selectedCategory != null && _selectedCategory!.isNotEmpty) {
      filtered = filtered
          .where((b) => b.category == _selectedCategory)
          .toList();
    }

    // Filter by location
    if (_selectedLocation != null && _selectedLocation!.isNotEmpty) {
      filtered = filtered
          .where((b) =>
              b.address != null &&
              b.address!.contains(_selectedLocation!))
          .toList();
    }

    // Sort
    if (_sortBy != null) {
      switch (_sortBy) {
        case 'rating':
          filtered.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
          break;
        case 'reviews':
          filtered.sort((a, b) => (b.reviewCount ?? 0).compareTo(a.reviewCount ?? 0));
          break;
        case 'name':
          filtered.sort((a, b) => a.title.compareTo(b.title));
          break;
      }
    }

    return filtered;
  }

  List<String> get _availableCategories {
    final categories = _allBusinesses.map((b) => b.category).toSet().toList();
    categories.sort();
    return categories;
  }

  List<String> get _availableLocations {
    final locations = _allBusinesses
        .where((b) => b.address != null)
        .map((b) => b.address!.split(',').first.trim())
        .toSet()
        .toList();
    locations.sort();
    return locations;
  }

  List<BusinessModel> get _filteredBusinesses {
    var filtered = _allBusinesses;

    // Filter by category
    if (_selectedCategory != null && _selectedCategory!.isNotEmpty) {
      filtered = filtered
          .where((b) => b.category == _selectedCategory)
          .toList();
    }

    // Filter by location
    if (_selectedLocation != null && _selectedLocation!.isNotEmpty) {
      filtered = filtered
          .where((b) =>
              b.address != null &&
              b.address!.contains(_selectedLocation!))
          .toList();
    }

    // Sort
    if (_sortBy != null) {
      switch (_sortBy) {
        case 'rating':
          filtered.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
          break;
        case 'reviews':
          filtered.sort((a, b) => (b.reviewCount ?? 0).compareTo(a.reviewCount ?? 0));
          break;
        case 'name':
          filtered.sort((a, b) => a.title.compareTo(b.title));
          break;
      }
    }

    return filtered;
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            left: defaultPadding,
            right: defaultPadding,
            top: defaultPadding,
            bottom: MediaQuery.of(context).viewInsets.bottom + defaultPadding,
          ),
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: defaultPadding),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Фильтры и сортировка',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setModalState(() {
                        _selectedCategory = null;
                        _selectedLocation = null;
                        _sortBy = null;
                      });
                      setState(() {});
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(AppLocalizations.of(context)!.reset),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: defaultPadding),
              _buildFilterSection(
                context,
                AppLocalizations.of(context)!.category,
                Icons.category,
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).dividerColor,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).dividerColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: primaryColor, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding,
                      vertical: defaultPadding,
                    ),
                  ),
                  hint: Text(AppLocalizations.of(context)!.allCategories),
                  items: [
                    DropdownMenuItem<String>(
                      value: null,
                      child: Text(AppLocalizations.of(context)!.allCategories),
                    ),
                    ..._availableCategories.map((category) =>
                        DropdownMenuItem<String>(
                          value: category,
                          child: Text(category),
                        )),
                  ],
                  onChanged: (value) {
                    setModalState(() {
                      _selectedCategory = value;
                    });
                  },
                ),
              ),
              const SizedBox(height: defaultPadding),
              _buildFilterSection(
                context,
                AppLocalizations.of(context)!.location,
                Icons.location_on,
                DropdownButtonFormField<String>(
                  value: _selectedLocation,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).dividerColor,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).dividerColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: primaryColor, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding,
                      vertical: defaultPadding,
                    ),
                  ),
                  hint: Text(AppLocalizations.of(context)!.allLocations),
                  items: [
                    DropdownMenuItem<String>(
                      value: null,
                      child: Text(AppLocalizations.of(context)!.allLocations),
                    ),
                    ..._availableLocations.map((location) =>
                        DropdownMenuItem<String>(
                          value: location,
                          child: Text(location),
                        )),
                  ],
                  onChanged: (value) {
                    setModalState(() {
                      _selectedLocation = value;
                    });
                  },
                ),
              ),
              const SizedBox(height: defaultPadding),
              _buildFilterSection(
                context,
                AppLocalizations.of(context)!.sortBy,
                Icons.sort,
                DropdownButtonFormField<String>(
                  value: _sortBy,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).dividerColor,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).dividerColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: primaryColor, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding,
                      vertical: defaultPadding,
                    ),
                  ),
                  hint: Text(AppLocalizations.of(context)!.noSort),
                  items: [
                    DropdownMenuItem<String>(
                      value: null,
                      child: Text(AppLocalizations.of(context)!.noSort),
                    ),
                    DropdownMenuItem<String>(
                      value: 'rating',
                      child: Row(
                        children: [
                          const Icon(Icons.star, size: 18, color: Colors.amber),
                          const SizedBox(width: 8),
                          Text(AppLocalizations.of(context)!.sortByRating),
                        ],
                      ),
                    ),
                    DropdownMenuItem<String>(
                      value: 'reviews',
                      child: Row(
                        children: [
                          const Icon(Icons.comment, size: 18),
                          const SizedBox(width: 8),
                          Text(AppLocalizations.of(context)!.sortByReviews),
                        ],
                      ),
                    ),
                    DropdownMenuItem<String>(
                      value: 'name',
                      child: Row(
                        children: [
                          const Icon(Icons.sort_by_alpha, size: 18),
                          const SizedBox(width: 8),
                          Text(AppLocalizations.of(context)!.sortByName),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setModalState(() {
                      _sortBy = value;
                    });
                  },
                ),
              ),
              const SizedBox(height: defaultPadding * 2),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    setState(() {});
                    Navigator.pop(context);
                  },
                  child: Text(
                    AppLocalizations.of(context)!.applyFilters,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSection(
    BuildContext context,
    String title,
    IconData icon,
    Widget dropdown,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: primaryColor),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: defaultPadding / 2),
        dropdown,
      ],
    );
  }

  List<BusinessModel> get _myBusinesses {
    return BusinessStorage.getPublishedBusinesses();
  }

  List<BusinessModel> get _otherBusinesses {
    final myBusinessTitles = _myBusinesses.map((b) => b.title).toSet();
    return _firebaseBusinesses
        .where((b) => !myBusinessTitles.contains(b.title))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final filtered = _filteredBusinesses;
    final myBusinesses = AccountTypeManager.isBusiness() 
        ? _filteredMyBusinesses 
        : <BusinessModel>[];
    final otherBusinesses = AccountTypeManager.isBusiness() 
        ? _filteredOtherBusinesses 
        : <BusinessModel>[];
    
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            pinned: false,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AccountTypeManager.isBusiness() 
                      ? AppLocalizations.of(context)!.myBusinesses 
                      : AppLocalizations.of(context)!.favorites,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: _showFilterDialog,
                  tooltip: AppLocalizations.of(context)!.filters,
                ),
              ],
            ),
          ),
          if (AccountTypeManager.isBusiness()) ...[
            // My Businesses Section
            if (myBusinesses.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                    defaultPadding, defaultPadding, defaultPadding, defaultPadding / 2),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    AppLocalizations.of(context)!.myPublishedBusinesses,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200.0,
                    mainAxisSpacing: defaultPadding,
                    crossAxisSpacing: defaultPadding,
                    childAspectRatio: 0.66,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (BuildContext context, int index) {
                      return BusinessCard(
                        image: myBusinesses[index].image,
                        category: myBusinesses[index].category,
                        title: myBusinesses[index].title,
                        rating: myBusinesses[index].rating,
                        reviewCount: myBusinesses[index].reviewCount,
                        press: () {
                          Navigator.pushNamed(context, productDetailsScreenRoute);
                        },
                      );
                    },
                    childCount: myBusinesses.length,
                  ),
                ),
              ),
            ],
            // Partnership Opportunities Section
            if (otherBusinesses.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                    defaultPadding, defaultPadding * 1.5, defaultPadding, defaultPadding / 2),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Возможности для партнерства',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200.0,
                    mainAxisSpacing: defaultPadding,
                    crossAxisSpacing: defaultPadding,
                    childAspectRatio: 0.66,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (BuildContext context, int index) {
                      return BusinessCard(
                        image: otherBusinesses[index].image,
                        category: otherBusinesses[index].category,
                        title: otherBusinesses[index].title,
                        rating: otherBusinesses[index].rating,
                        reviewCount: otherBusinesses[index].reviewCount,
                        press: () {
                          Navigator.pushNamed(context, productDetailsScreenRoute);
                        },
                      );
                    },
                    childCount: otherBusinesses.length,
                  ),
                ),
              ),
            ],
            if (myBusinesses.isEmpty && otherBusinesses.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Text(AppLocalizations.of(context)!.noResults),
                ),
              ),
          ] else ...[
            // Individual account view
            if (filtered.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Text(AppLocalizations.of(context)!.noResults),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                    horizontal: defaultPadding, vertical: defaultPadding),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200.0,
                    mainAxisSpacing: defaultPadding,
                    crossAxisSpacing: defaultPadding,
                    childAspectRatio: 0.66,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (BuildContext context, int index) {
                      return BusinessCard(
                        image: filtered[index].image,
                        category: filtered[index].category,
                        title: filtered[index].title,
                        rating: filtered[index].rating,
                        reviewCount: filtered[index].reviewCount,
                        press: () {
                          Navigator.pushNamed(context, productDetailsScreenRoute);
                        },
                      );
                    },
                    childCount: filtered.length,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
