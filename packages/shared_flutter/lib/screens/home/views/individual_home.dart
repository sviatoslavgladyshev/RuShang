import 'package:flutter/material.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/services/service_request_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop/components/Banner/S/banner_s_style_1.dart';
import 'package:shop/components/Banner/S/banner_s_style_5.dart';
import 'package:shop/route/screen_export.dart';
import 'components/offer_carousel_and_categories.dart';
import 'components/loaded_business_section.dart';
import 'components/loaded_flash_sale.dart';
import 'components/recent_requests_section.dart';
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
  bool _showRecommendations = false;

  @override
  void initState() {
    super.initState();
    _loadTargetAudience();
  }

  Future<void> _loadTargetAudience() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final target = prefs.getString('tutorial_targetAudience');
      if (mounted) {
        setState(() {
          _showRecommendations = target == 'b2b';
        });
      }
    } catch (e) {
      if (mounted) setState(() => _showRecommendations = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      useSafeArea: true,
      body: RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: CustomScrollView(
          slivers: [
              const SliverToBoxAdapter(child: OffersCarouselAndCategories()),

              // Show recent requests for individual users
              if (widget.recentRequests.isNotEmpty)
                SliverToBoxAdapter(
                  child: RecentRequestsSection(requests: widget.recentRequests),
                ),

              // Personalized recommendations for individual users (only when targetAudience == 'b2b')
              if (_showRecommendations)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: defaultPadding),
                    child: PersonalizedRecommendations(),
                  ),
                ),

              // Trending section for all users
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: defaultPadding),
                  child: TrendingSection(),
                ),
              ),

              // Popular Places
              SliverToBoxAdapter(
                child: LoadedBusinessSection(
                  title: AppLocalizations.of(context)!.popularPlaces,
                  businesses: widget.popularBusinesses,
                ),
              ),

              // Featured / Recommended
              SliverPadding(
                padding: const EdgeInsets.symmetric(vertical: defaultPadding * 1.5),
                sliver: SliverToBoxAdapter(
                  child: LoadedFlashSale(
                    businesses: widget.featuredBusinesses,
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Column(
                  children: [
                    BannerSStyle1(
                      title: AppLocalizations.of(context)!.newPlaces,
                      subtitle: AppLocalizations.of(context)!.recommended,
                      discountParcent: 50,
                      press: () {
                        Navigator.pushNamed(context, onSaleScreenRoute);
                      },
                    ),
                    const SizedBox(height: defaultPadding / 4),
                  ],
                ),
              ),

              // Best Places
              SliverToBoxAdapter(
                child: LoadedBusinessSection(
                  title: AppLocalizations.of(context)!.bestPlaces,
                  businesses: widget.recommendedBusinesses,
                ),
              ),

              // Most Popular
              SliverToBoxAdapter(
                child: LoadedBusinessSection(
                  title: AppLocalizations.of(context)!.mostPopular,
                  businesses: widget.mostPopularBusinesses,
                  isSecondary: true,
                ),
              ),

              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: defaultPadding * 1.5),
                    const SizedBox(height: defaultPadding / 4),
                    BannerSStyle5(
                      title: AppLocalizations.of(context)!.russianCommunity,
                      subtitle: AppLocalizations.of(context)!.shanghai,
                      bottomText: AppLocalizations.of(context)!.community.toUpperCase(),
                      press: () {
                        Navigator.pushNamed(context, onSaleScreenRoute);
                      },
                    ),
                    const SizedBox(height: defaultPadding / 4),
                  ],
                ),
              ),

              // Additional Best Sellers
              SliverToBoxAdapter(
                child: LoadedBusinessSection(
                  title: AppLocalizations.of(context)!.bestPlaces,
                  businesses: widget.recommendedBusinesses,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

