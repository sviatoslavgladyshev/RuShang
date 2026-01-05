import 'package:flutter/material.dart';
import 'package:shop/components/Banner/S/banner_s_style_1.dart';
import 'package:shop/components/Banner/S/banner_s_style_5.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/route/screen_export.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/utils/account_type_manager.dart';
import 'package:shop/services/auth_api_service.dart';
import 'package:shop/services/service_request_service.dart';
import 'package:shop/services/business_offer_service.dart';
import 'package:shop/models/offer_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shop/core/text_styles.dart';

import 'components/home_skeleton.dart';
import 'components/business_home_skeleton.dart';
import 'components/offer_carousel_and_categories.dart';
import 'components/my_businesses_section.dart';
import 'components/partnership_opportunities.dart';
import 'components/loaded_business_section.dart';
import 'components/loaded_flash_sale.dart';
import 'components/recent_requests_section.dart';
import 'components/personalized_recommendations.dart';
import 'package:shop/components/stats_card.dart';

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
  
  // Business-specific data
  Map<String, dynamic>? _businessStats;
  List<ServiceRequestModel> _businessRequests = [];
  List<BusinessOfferModel> _myOffers = [];

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    final isBusiness = AccountTypeManager.isBusiness();
    
    try {
      if (isBusiness) {
        // Load business-specific data
        final results = await Future.wait([
          AuthApiService.getStats(type: 'business'),
          ServiceRequestService.getBusinessRequests(status: 'pending'),
          BusinessOfferService.getMyOffers(),
        ]);
        
        if (mounted) {
          setState(() {
            _businessStats = results[0] as Map<String, dynamic>?;
            _businessRequests = results[1] as List<ServiceRequestModel>;
            _myOffers = results[2] as List<BusinessOfferModel>;
            _isLoading = false;
          });
        }
      } else {
        // Load individual user data
        final results = await Future.wait([
          BusinessService.getPopularBusinesses(limit: 10),
          BusinessService.getFeaturedBusinesses(limit: 10),
          BusinessService.getRecommendedBusinesses(limit: 10),
          BusinessService.getPopularBusinesses(limit: 10),
          ServiceRequestService.getRecentUserRequests(limit: 5),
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
    final isBusiness = AccountTypeManager.isBusiness();
    
    if (_isLoading) {
      return Scaffold(
        body: SafeArea(
          child: isBusiness 
              ? const BusinessHomeSkeleton()
              : const HomeSkeleton(),
        ),
      );
    }
    
    if (isBusiness) {
      return _buildBusinessHomeScreen(context);
    } else {
      return _buildIndividualHomeScreen(context);
    }
  }

  Widget _buildBusinessHomeScreen(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stats = _businessStats?['data'] as Map<String, dynamic>? ?? {};
    
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadAllData,
          child: CustomScrollView(
            slivers: [
              // Add space between header and stats cards
              SliverToBoxAdapter(
                child: SizedBox(height: defaultPadding * 1.5),
              ),
              // Stats cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                  child: _buildStatsGrid(context, stats),
                ),
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),
              
              // Quick actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                  child: _buildQuickActions(context),
                ),
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),
              
              // Pending requests
              if (_businessRequests.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(title: l10n.pendingRequests),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                        child: Column(
                          children: _businessRequests.take(5).map((request) => 
                            _buildRequestCard(context, request)
                          ).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              
              // My offers section
              if (_myOffers.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(
                        title: l10n.myOffers,
                        action: TextButton(
                          onPressed: () {
                            Navigator.pushNamed(context, myOffersScreenRoute);
                          },
                          child: Text(l10n.viewAll),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                        child: SizedBox(
                          height: 200,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _myOffers.length,
                            itemBuilder: (context, index) {
                              final offer = _myOffers[index];
                              return Container(
                                width: 280,
                                margin: const EdgeInsets.only(right: defaultPadding / 2),
                                child: Card(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (offer.image != null)
                                        Expanded(
                                          child: Image.network(
                                            offer.image!,
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                          ),
                                        ),
                                      Padding(
                                        padding: const EdgeInsets.all(defaultPadding / 2),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              offer.title,
                                              style: AppTextStyles.cardTitle(context),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            if (offer.discountPercent != null)
                                              Text(
                                                '${offer.discountPercent}% ${l10n.off}',
                                                style: AppTextStyles.cardSubtitle(context).copyWith(
                                                  color: primaryColor,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              
              const SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIndividualHomeScreen(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadAllData,
          child: CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: OffersCarouselAndCategories()),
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

  Widget _buildStatsGrid(BuildContext context, Map<String, dynamic> stats) {
    final l10n = AppLocalizations.of(context)!;
    
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: defaultPadding / 2,
      mainAxisSpacing: defaultPadding / 2,
      childAspectRatio: 1.5,
      children: [
        buildStatCard(
          context,
          l10n.activeOffers,
          '${stats['activeOffers'] ?? 0}',
          Icons.local_offer,
          primaryColor,
        ),
        buildStatCard(
          context,
          l10n.pendingRequests,
          '${stats['pendingRequests'] ?? 0}',
          Icons.pending_actions,
          Colors.orange,
        ),
        buildStatCard(
          context,
          l10n.totalRequests,
          '${stats['totalRequests'] ?? 0}',
          Icons.request_quote,
          Colors.blue,
        ),
        buildStatCard(
          context,
          l10n.rating,
          '${stats['averageRating'] ?? '0.0'}',
          Icons.star,
          Colors.amber,
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.quickActions,
          style: AppTextStyles.sectionTitle(context),
        ),
        const SizedBox(height: defaultPadding / 2),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, businessPublishScreenRoute);
                },
                icon: const Icon(Icons.add),
                label: Text(l10n.createOffer ?? 'Create Offer'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: defaultPadding),
                ),
              ),
            ),
            const SizedBox(width: defaultPadding / 2),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, myOffersScreenRoute);
                },
                icon: const Icon(Icons.local_offer),
                label: Text(l10n.myOffers),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: defaultPadding),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: defaultPadding / 2),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, ordersScreenRoute);
                },
                icon: const Icon(Icons.request_quote),
                label: Text(l10n.serviceRequests),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: defaultPadding),
                ),
              ),
            ),
            const SizedBox(width: defaultPadding / 2),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, conversationsScreenRoute);
                },
                icon: const Icon(Icons.message),
                label: Text(l10n.messages),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: defaultPadding),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRequestCard(BuildContext context, ServiceRequestModel request) {
    final l10n = AppLocalizations.of(context)!;
    
    return Card(
      margin: const EdgeInsets.only(bottom: defaultPadding / 2),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: request.userImage != null 
              ? NetworkImage(request.userImage!) 
              : null,
          child: request.userImage == null 
              ? const Icon(Icons.person) 
              : null,
        ),
        title: Text(request.userName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (request.serviceName != null)
              Text(request.serviceName!),
            if (request.description != null)
              Text(
                request.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        trailing: TextButton(
          onPressed: () {
            Navigator.pushNamed(context, ordersScreenRoute);
          },
          child: Text(l10n.viewAll),
        ),
      ),
    );
  }
}
