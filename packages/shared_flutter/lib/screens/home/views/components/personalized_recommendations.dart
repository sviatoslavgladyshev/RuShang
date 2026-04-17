import 'package:flutter/material.dart';
import 'package:expandly/components/business/business_card.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/services/recommendation_service.dart';
import 'package:expandly/core/text_styles.dart';

/// Personalized recommendations section for individual users
class PersonalizedRecommendations extends StatefulWidget {
  const PersonalizedRecommendations({super.key});

  @override
  State<PersonalizedRecommendations> createState() =>
      _PersonalizedRecommendationsState();
}

class _PersonalizedRecommendationsState
    extends State<PersonalizedRecommendations> {
  List<RecommendedBusiness> _recommendations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    try {
      final recommendations = await RecommendationService.getForUser(limit: 6);
      if (mounted) {
        setState(() {
          _recommendations = recommendations;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading recommendations: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getReasonText(AppLocalizations l10n, String reason) {
    switch (reason) {
      case 'matches_preferences':
        return l10n.matchesYourPreferences;
      case 'highly_rated':
        return l10n.highlyRated;
      case 'popular':
        return l10n.popular;
      case 'nearby':
        return l10n.nearYou;
      case 'in_your_area':
        return l10n.inYourArea;
      case 'featured':
        return l10n.featured;
      case 'new':
        return l10n.newBusiness;
      case 'has_offers':
        return l10n.hasOffers;
      default:
        return reason;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return const SizedBox(
        height: 200,
        child: Center(child: AppSpinner()),
      );
    }

    if (_recommendations.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
        child: AppCard(
          padding: const EdgeInsets.all(defaultPadding),
          child: Text(
            'No recommendations available yet.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: l10n.recommendedForYou,
          textStyle: Theme.of(context).textTheme.titleSmall,
          action: AppTextButton(
            onPressed: () {
              Navigator.pushNamed(context, allRecommendationsScreenRoute);
            },
            child: Text(l10n.viewAll),
          ),
        ),
        const SizedBox(height: defaultPadding / 2),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _recommendations.length,
            itemBuilder: (context, index) {
              final rec = _recommendations[index];
              return Padding(
                padding: EdgeInsets.only(
                  left: defaultPadding,
                  right:
                      index == _recommendations.length - 1 ? defaultPadding : 0,
                ),
                child: SizedBox(
                  width: 180,
                  child: _RecommendationCard(
                    recommendation: rec,
                    reasonText: rec.reasons.isNotEmpty
                        ? _getReasonText(l10n, rec.reasons.first)
                        : null,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({
    required this.recommendation,
    this.reasonText,
    this.isPartnerCard = false,
  });

  final RecommendedBusiness recommendation;
  final String? reasonText;
  final bool isPartnerCard;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (isPartnerCard) {
          Navigator.pushNamed(
            context,
            partnerDetailsScreenRoute,
            arguments: recommendation,
          );
        } else {
          Navigator.pushNamed(
            context,
            productDetailsScreenRoute,
            arguments: recommendation.id,
          );
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Business card
          Expanded(
            child: BusinessCard(
              image: recommendation.image ?? '',
              category: recommendation.category,
              title: recommendation.title,
              rating: recommendation.rating,
              reviewCount: recommendation.reviewCount,
              press: () {
                if (isPartnerCard) {
                  Navigator.pushNamed(
                    context,
                    partnerDetailsScreenRoute,
                    arguments: recommendation,
                  );
                } else {
                  Navigator.pushNamed(
                    context,
                    productDetailsScreenRoute,
                    arguments: recommendation.id,
                  );
                }
              },
            ),
          ),
          // Recommendation reason badge
          if (reasonText != null) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(defaultBorderRadious / 2),
              ),
              child: Text(
                reasonText!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Trending businesses section
class TrendingSection extends StatefulWidget {
  const TrendingSection({super.key, this.category});

  final String? category;

  @override
  State<TrendingSection> createState() => _TrendingSectionState();
}

class _TrendingSectionState extends State<TrendingSection> {
  List<TrendingBusiness> _trending = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTrending();
  }

  Future<void> _loadTrending() async {
    try {
      final trending = await RecommendationService.getTrending(
        category: widget.category,
        limit: 6,
      );
      if (mounted) {
        setState(() {
          _trending = trending;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading trending: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return const SizedBox(
        height: 200,
        child: Center(child: AppSpinner()),
      );
    }

    if (_trending.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: l10n.trendingNow,
          icon: Icons.trending_up,
          textStyle: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: defaultPadding / 2),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _trending.length,
            itemBuilder: (context, index) {
              final business = _trending[index];
              return Padding(
                padding: EdgeInsets.only(
                  left: defaultPadding,
                  right: index == _trending.length - 1 ? defaultPadding : 0,
                ),
                child: SizedBox(
                  width: 160,
                  child: BusinessCard(
                    image: business.image ?? '',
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
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// B2B Partner Recommendations for business users
class B2BPartnerRecommendations extends StatefulWidget {
  const B2BPartnerRecommendations({super.key, required this.businessId});

  final String businessId;

  @override
  State<B2BPartnerRecommendations> createState() =>
      _B2BPartnerRecommendationsState();
}

class _B2BPartnerRecommendationsState extends State<B2BPartnerRecommendations> {
  List<RecommendedBusiness> _partners = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPartners();
  }

  Future<void> _loadPartners() async {
    try {
      final partners = await RecommendationService.getForBusiness(
        widget.businessId,
        limit: 6,
      );
      if (mounted) {
        setState(() {
          _partners = partners;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading B2B partners: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getPartnerReasonText(AppLocalizations l10n, String reason) {
    switch (reason) {
      case 'complementary_services':
        return l10n.complementaryServices;
      case 'same_industry':
        return l10n.sameIndustry;
      case 'nearby':
        return l10n.nearYou;
      case 'same_area':
        return l10n.inYourArea;
      case 'highly_rated':
        return l10n.highlyRated;
      case 'popular':
        return l10n.popular;
      case 'similar_scale':
        return l10n.similarScale;
      default:
        return reason;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return const SizedBox(
        height: 200,
        child: Center(child: AppSpinner()),
      );
    }

    if (_partners.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: l10n.potentialPartners,
          icon: Icons.handshake_outlined,
          textStyle: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: defaultPadding / 2),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _partners.length,
            itemBuilder: (context, index) {
              final partner = _partners[index];
              return Padding(
                padding: EdgeInsets.only(
                  left: defaultPadding,
                  right: index == _partners.length - 1 ? defaultPadding : 0,
                ),
                child: SizedBox(
                  width: 180,
                  child: _RecommendationCard(
                    recommendation: partner,
                    reasonText: partner.reasons.isNotEmpty
                        ? _getPartnerReasonText(l10n, partner.reasons.first)
                        : null,
                    isPartnerCard: true,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
