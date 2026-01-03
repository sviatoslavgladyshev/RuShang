import 'package:flutter/material.dart';
import 'package:shop/components/Banner/S/banner_s_style_1.dart';
import 'package:shop/components/Banner/S/banner_s_style_5.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/route/screen_export.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/utils/account_type_manager.dart';

import 'components/home_skeleton.dart';
import 'components/offer_carousel_and_categories.dart';
import 'components/my_businesses_section.dart';
import 'components/partnership_opportunities.dart';
import 'components/loaded_business_section.dart';
import 'components/loaded_flash_sale.dart';
import 'components/recent_requests_section.dart';
import 'components/personalized_recommendations.dart';
import 'package:shop/services/service_request_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  List<BusinessModel> _popularBusinesses = [];
  List<BusinessModel> _featuredBusinesses = [];
  List<BusinessModel> _recommendedBusinesses = [];
  List<BusinessModel> _mostPopularBusinesses = [];
  List<ServiceRequestModel> _recentRequests = [];

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    try {
      // Load all data in parallel
      final results = await Future.wait([
        BusinessService.getPopularBusinesses(limit: 10),
        BusinessService.getFeaturedBusinesses(limit: 10),
        BusinessService.getRecommendedBusinesses(limit: 10),
        BusinessService.getPopularBusinesses(limit: 10),
        // Only load recent requests for individual users
        AccountTypeManager.isBusiness()
            ? Future.value(<ServiceRequestModel>[])
            : ServiceRequestService.getRecentUserRequests(limit: 5),
      ]);

      if (mounted) {
        setState(() {
          _popularBusinesses = results[0] as List<BusinessModel>;
          _featuredBusinesses = results[1] as List<BusinessModel>;
          _recommendedBusinesses = results[2] as List<BusinessModel>;
          _mostPopularBusinesses = results[3] as List<BusinessModel>;
          _recentRequests = results[4] as List<ServiceRequestModel>;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading home data: $e');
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
      return const Scaffold(
        body: SafeArea(
          child: HomeSkeleton(),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadAllData,
          child: CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: OffersCarouselAndCategories()),
              if (AccountTypeManager.isBusiness()) ...[
                const SliverToBoxAdapter(child: MyBusinessesSection()),
                const SliverPadding(
                  padding: EdgeInsets.symmetric(vertical: defaultPadding),
                  sliver: SliverToBoxAdapter(child: PartnershipOpportunities()),
                ),
              ] else ...[
                // Show recent requests for individual users
                if (_recentRequests.isNotEmpty)
                  SliverToBoxAdapter(
                    child: RecentRequestsSection(requests: _recentRequests),
                  ),
                // Personalized recommendations for individual users
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: defaultPadding),
                    child: PersonalizedRecommendations(),
                  ),
                ),
              ],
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
                  businesses: _popularBusinesses,
                ),
              ),
              // Featured / Recommended
              SliverPadding(
                padding: const EdgeInsets.symmetric(vertical: defaultPadding * 1.5),
                sliver: SliverToBoxAdapter(
                  child: LoadedFlashSale(
                    businesses: _featuredBusinesses,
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
                  businesses: _recommendedBusinesses,
                ),
              ),
              // Most Popular
              SliverToBoxAdapter(
                child: LoadedBusinessSection(
                  title: AppLocalizations.of(context)!.mostPopular,
                  businesses: _mostPopularBusinesses,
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
                  businesses: _recommendedBusinesses,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
