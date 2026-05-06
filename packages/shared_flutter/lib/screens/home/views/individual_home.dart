import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/services/service_request_service.dart';
import 'components/offer_carousel_and_categories.dart';
import 'components/personalized_recommendations.dart';
import 'package:flutter/material.dart';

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

  Widget _wrapSection(BuildContext context, Widget child,
      {EdgeInsetsGeometry? padding}) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final fg = isLight ? Colors.black : Colors.white;
    final baseTheme = Theme.of(context);
    final baseTextTheme = baseTheme.textTheme;

    final forcedTextTheme = baseTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge?.copyWith(color: fg),
      displayMedium: baseTextTheme.displayMedium?.copyWith(color: fg),
      displaySmall: baseTextTheme.displaySmall?.copyWith(color: fg),
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(color: fg),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(color: fg),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(color: fg),
      titleLarge: baseTextTheme.titleLarge?.copyWith(color: fg),
      titleMedium: baseTextTheme.titleMedium?.copyWith(color: fg),
      titleSmall: baseTextTheme.titleSmall?.copyWith(color: fg),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(color: fg),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(color: fg),
      bodySmall: baseTextTheme.bodySmall?.copyWith(color: fg),
      labelLarge: baseTextTheme.labelLarge?.copyWith(color: fg),
      labelMedium: baseTextTheme.labelMedium?.copyWith(color: fg),
      labelSmall: baseTextTheme.labelSmall?.copyWith(color: fg),
    );

    final themedChild = Theme(
      data: baseTheme.copyWith(
        textTheme: forcedTextTheme,
        primaryTextTheme: forcedTextTheme,
        iconTheme: IconThemeData(color: fg),
      ),
      child: child,
    );

    return Container(
      width: double.infinity,
      color: Colors.transparent,
      child: padding != null
          ? Padding(padding: padding, child: themedChild)
          : themedChild,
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
              child: Builder(
                builder: (context) => _wrapSection(
                  context,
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
            ),

            // Recommended for you
            SliverToBoxAdapter(
              child: Builder(
                builder: (context) => _wrapSection(
                  context,
                  PersonalizedRecommendations(category: _categoryFilter),
                  padding: const EdgeInsets.only(top: 15),
                ),
              ),
            ),

            // Trending now
            SliverToBoxAdapter(
              child: Builder(
                builder: (context) => _wrapSection(
                  context,
                  TrendingSection(category: _categoryFilter),
                  padding: const EdgeInsets.only(top: 15),
                ),
              ),
            ),

            // Related businesses vertical carousel
            SliverToBoxAdapter(
              child: Builder(
                builder: (context) => _wrapSection(
                  context,
                  RelatedBusinessesVerticalCarousel(category: _categoryFilter),
                  padding: const EdgeInsets.only(top: 15, bottom: 30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
