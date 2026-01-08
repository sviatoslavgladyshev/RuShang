import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/service_request_service.dart';
import 'package:shop/services/business_offer_service.dart';
import 'package:shop/models/offer_model.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/core/text_styles.dart';
import 'package:shop/components/stats_card.dart';
import 'package:shop/core/colors.dart';
import 'package:shop/components/quick_actions_card.dart';
import 'package:shop/route/screen_export.dart';
import 'components/partnership_suggestions_cards.dart';
import 'package:shop/components/messages_display_home.dart';
import 'package:shop/entry_point.dart';

class BusinessHomeScreen extends StatelessWidget {
  const BusinessHomeScreen({
    super.key,
    required this.stats,
    required this.businessRequests,
    required this.myOffers,
    required this.partnershipSuggestions,
    required this.onRefresh,
  });

  final Map<String, dynamic>? stats;
  final List<ServiceRequestModel> businessRequests;
  final List<BusinessOfferModel> myOffers;
  final List<BusinessModel> partnershipSuggestions;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final statsData = stats?['data'] as Map<String, dynamic>? ?? {};
    
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: onRefresh,
          child: CustomScrollView(
            slivers: [
              // Add space between header and stats cards
              SliverToBoxAdapter(
                child: SizedBox(height: defaultPadding),
              ),
              // Stats section title
              SliverToBoxAdapter(
                child: SectionTitle(title: l10n.statistics),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: defaultPadding / 2)),
              // Stats cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                  child: _buildStatsGrid(context, statsData),
                ),
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),

              // Partnership suggestions section title
              SliverToBoxAdapter(
                child: SectionTitle(
                  title: l10n.partnershipSuggestions,
                  action: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, allPartnershipSuggestionsScreenRoute);
                    },
                    child: Text(l10n.viewAll),
                  ),
                ),
              ),
              
              // Partnership suggestions
              SliverToBoxAdapter(
                child: PartnershipSuggestionsCards(
                  businesses: partnershipSuggestions,
                ),
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),

              // Messages section title
              SliverToBoxAdapter(
                child: SectionTitle(
                  title: l10n.messages,
                  action: TextButton(
                    onPressed: () {
                      // Navigate to messages tab (index 1 for business users)
                      final entryPointState = EntryPoint.of(context);
                      if (entryPointState != null) {
                        entryPointState.setCurrentIndex(1);
                      } else {
                        // Fallback: navigate to conversations screen
                        Navigator.pushNamed(context, conversationsScreenRoute);
                      }
                    },
                    child: Text(l10n.viewAll),
                  ),
                ),
              ),

              // Messages section
              SliverToBoxAdapter(
                child: MessagesDisplayHome(),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),

              // Pending requests
              if (businessRequests.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(title: l10n.pendingRequests),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                        child: Column(
                          children: businessRequests.take(5).map((request) => 
                            _buildRequestCard(context, request)
                          ).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              
              // My offers section
              if (myOffers.isNotEmpty)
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
                            itemCount: myOffers.length,
                            itemBuilder: (context, index) {
                              final offer = myOffers[index];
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

  Widget _buildStatsGrid(BuildContext context, Map<String, dynamic> stats) {
    final l10n = AppLocalizations.of(context)!;
    
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: defaultPadding / 2,
      mainAxisSpacing: defaultPadding / 2,
      childAspectRatio: 2.05,
      children: [
        buildStatCard(
          context,
          l10n.activeOffers,
          '${stats['activeOffers'] ?? 0}',
          Icons.local_offer,
          statCardPrimaryColor,
        ),
        buildStatCard(
          context,
          l10n.pendingRequests,
          '${stats['pendingRequests'] ?? 0}',
          Icons.pending_actions,
          statCardOrangeColor,
        ),
        buildStatCard(
          context,
          l10n.totalRequests,
          '${stats['totalRequests'] ?? 0}',
          Icons.request_quote,
          statCardBlueColor,
        ),
        buildStatCard(
          context,
          l10n.rating,
          '${stats['averageRating'] ?? '0.0'}',
          Icons.star,
          statCardAmberColor,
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
