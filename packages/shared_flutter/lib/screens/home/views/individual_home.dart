import 'package:flutter/widgets.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/services/service_request_service.dart';
import 'components/offer_carousel_and_categories.dart';
import 'components/personalized_recommendations.dart';

class IndividualHomeScreen extends StatefulWidget {
  const IndividualHomeScreen({
    super.key,
    required this.popularBusinesses,
    required this.featuredBusinesses,
    required this.recommendedBusinesses,
    required this.mostPopularBusinesses,
    required this.recentRequests,
    required this.onRefresh,
  });

  final List<BusinessModel> popularBusinesses;
  final List<BusinessModel> featuredBusinesses;
  final List<BusinessModel> recommendedBusinesses;
  final List<BusinessModel> mostPopularBusinesses;
  final List<ServiceRequestModel> recentRequests;
  final Future<void> Function() onRefresh;

  @override
  State<IndividualHomeScreen> createState() => _IndividualHomeScreenState();
}

class _IndividualHomeScreenState extends State<IndividualHomeScreen> {
  String _selectedCategory = 'all';

  String? get _categoryFilter {
    final normalized = _selectedCategory.trim().toLowerCase();
    if (normalized.isEmpty || normalized == 'all') return null;
    return normalized;
  }

  Widget _wrapSection(Widget child, {EdgeInsetsGeometry? padding}) {
    return SizedBox(
      width: double.infinity,
      child: padding != null ? Padding(padding: padding, child: child) : child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      useSafeArea: false,
      body: AppPullToRefresh(
        onRefresh: widget.onRefresh,
        child: CustomScrollView(
          slivers: [
            // Banner + Categories
            SliverToBoxAdapter(
              child: _wrapSection(
                OffersCarouselAndCategories(
                  selectedCategory: _selectedCategory,
                  onCategorySelected: (category) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                ),
              ),
            ),

            // Recommended for you
            SliverToBoxAdapter(
              child: _wrapSection(
                PersonalizedRecommendations(category: _categoryFilter),
                padding: const EdgeInsets.only(top: 15),
              ),
            ),

            // Trending now
            SliverToBoxAdapter(
              child: _wrapSection(
                TrendingSection(category: _categoryFilter),
                padding: const EdgeInsets.only(top: 15),
              ),
            ),

            // Related businesses vertical carousel
            SliverToBoxAdapter(
              child: _wrapSection(
                RelatedBusinessesVerticalCarousel(category: _categoryFilter),
                padding: const EdgeInsets.only(top: 15, bottom: 30),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
