import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/network_image_with_loader.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/services/recommendation_service.dart';
import 'package:expandly/core/text_styles.dart';
import 'package:expandly/utils/category_translator.dart';

/// Returns a vibrant color for a given business category.
Color getCategoryColor(String category) {
  final c = category.toLowerCase();
  if (c.contains('restaurant') || c.contains('food') || c.contains('еда')) {
    return const Color(0xFFE63946);
  } else if (c.contains('entertainment') || c.contains('развлеч')) {
    return const Color(0xFF06FFA5);
  } else if (c.contains('beauty') || c.contains('красот')) {
    return const Color(0xFFFF006E);
  } else if (c.contains('health') || c.contains('здоров')) {
    return const Color(0xFF4A90E2);
  } else if (c.contains('education') || c.contains('образован')) {
    return const Color(0xFF8338EC);
  } else if (c.contains('sport') || c.contains('спорт')) {
    return const Color(0xFF16161E);
  } else if (c.contains('shop') || c.contains('магазин')) {
    return const Color(0xFFFF8500);
  } else if (c.contains('service') || c.contains('услуг')) {
    return const Color(0xFF3A86FF);
  } else if (c.contains('business') || c.contains('бизнес')) {
    return const Color(0xFF8B5CF6);
  } else if (c.contains('legal') || c.contains('юридич')) {
    return const Color(0xFF1A1A2E);
  } else {
    return primaryColor;
  }
}

TextStyle? dynamicSectionTitleStyle(BuildContext context) {
  final isLight = Theme.of(context).brightness == Brightness.light;
  final screenWidth = MediaQuery.of(context).size.width;
  final fontSize = (screenWidth * 0.05).clamp(18.0, 22.0);
  return Theme.of(context).textTheme.titleMedium?.copyWith(
        color: isLight ? Colors.black : Colors.white,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
      );
}

double _recommendationCardImageHeight(double cardWidth) => cardWidth * 10 / 16;

double _recommendationCardContentHeight(double cardWidth) {
  final vPad = (cardWidth * 0.026).clamp(3.0, 6.0);
  final catSize = (cardWidth * 0.062).clamp(9.0, 12.0);
  final titleSize = (cardWidth * 0.078).clamp(12.0, 15.0);
  final starSize = (cardWidth * 0.08).clamp(11.0, 15.0);
  final contentHeight = (vPad * 2) +
      (catSize * 1.2) +
      (vPad * 0.35) +
      (titleSize * 1.15 * 2) +
      (vPad * 0.35) +
      starSize +
      2;
  return contentHeight.clamp(76.0, 92.0);
}

double _recommendationBadgeHeight(double cardWidth) =>
    (cardWidth * 0.13).clamp(20.0, 26.0);

double _recommendationCardGap(double cardWidth) =>
    (cardWidth * 0.025).clamp(3.0, 5.0);

double _recommendationCardTotalHeight(double cardWidth,
    {bool hasBadge = true}) {
  final bodyHeight = _recommendationCardImageHeight(cardWidth) +
      _recommendationCardContentHeight(cardWidth);
  if (!hasBadge) return bodyHeight;
  return bodyHeight +
      _recommendationCardGap(cardWidth) +
      _recommendationBadgeHeight(cardWidth);
}

double _trendingCardContentHeight(double cardWidth) {
  final vPad = (cardWidth * 0.026).clamp(3.0, 6.0);
  final catSize = (cardWidth * 0.06).clamp(9.0, 11.5);
  final titleSize = (cardWidth * 0.075).clamp(11.5, 14.0);
  final starSize = (cardWidth * 0.078).clamp(10.5, 14.0);
  final contentHeight = (vPad * 2) +
      (catSize * 1.2) +
      (vPad * 0.35) +
      (titleSize * 1.2 * 2) +
      (vPad * 0.35) +
      starSize +
      2;
  return contentHeight.clamp(72.0, 86.0);
}

/// Personalized recommendations section for individual users
class PersonalizedRecommendations extends StatefulWidget {
  const PersonalizedRecommendations({super.key});

  @override
  State<PersonalizedRecommendations> createState() =>
      _PersonalizedRecommendationsState();
}

class _PersonalizedRecommendationsState
    extends State<PersonalizedRecommendations> {
  TextStyle? _sectionTitleStyle(BuildContext context) {
    return dynamicSectionTitleStyle(context);
  }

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
    final screenWidth = MediaQuery.of(context).size.width;

    final cardWidth = (screenWidth * 0.44).clamp(150.0, 190.0);
    final containerHeight = _recommendationCardTotalHeight(cardWidth);

    if (_isLoading) {
      return SizedBox(
        height: containerHeight,
        child: const Center(child: AppSpinner()),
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
          textStyle: _sectionTitleStyle(context),
          action: AppTextButton(
            onPressed: () {
              Navigator.pushNamed(context, allRecommendationsScreenRoute);
            },
            child: Text(l10n.viewAll),
          ),
        ),
        const SizedBox(height: defaultPadding / 2),
        SizedBox(
          height: containerHeight,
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
                  width: cardWidth,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        if (isPartnerCard) {
          Navigator.pushNamed(context, partnerDetailsScreenRoute,
              arguments: recommendation);
        } else {
          Navigator.pushNamed(context, productDetailsScreenRoute,
              arguments: recommendation.id);
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final imgHeight = _recommendationCardImageHeight(w);
          final contentHeight = _recommendationCardContentHeight(w);
          final hPad = (w * 0.06).clamp(8.0, 12.0);
          final vPad = (contentHeight * 0.10).clamp(3.0, 6.0);
          final contentGap = (contentHeight * 0.08).clamp(2.0, 4.0);
          final catSize = (w * 0.062).clamp(9.0, 12.0);
          final titleSize = (w * 0.078).clamp(12.0, 15.0);
          final ratingSize = (w * 0.06).clamp(9.0, 12.0);
          final starSize = (w * 0.075).clamp(10.0, 14.0);
          final badgeH = _recommendationBadgeHeight(w);
          final badgeGap = _recommendationCardGap(w);
          final bodyHeight = imgHeight + contentHeight;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: bodyHeight,
                decoration: BoxDecoration(
                  color: isDark ? Theme.of(context).cardColor : Colors.white,
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                  border: Border.all(
                    color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: imgHeight,
                      width: double.infinity,
                      child: NetworkImageWithLoader(
                        recommendation.image ?? '',
                        radius: 0,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: hPad, vertical: vPad),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              translateCategory(
                                      context, recommendation.category)
                                  .toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: catSize,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                                color:
                                    getCategoryColor(recommendation.category),
                              ),
                            ),
                            SizedBox(height: contentGap),
                            Expanded(
                              child: Text(
                                recommendation.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontSize: titleSize,
                                      height: 1.12,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                            if (recommendation.rating != null) ...[
                              SizedBox(height: contentGap * 0.5),
                              Row(
                                children: [
                                  RatingBarIndicator(
                                    rating: recommendation.rating!,
                                    itemBuilder: (_, __) => const Icon(
                                      Icons.star_rounded,
                                      color: Colors.amber,
                                    ),
                                    itemCount: 5,
                                    itemSize: starSize,
                                  ),
                                  SizedBox(width: w * 0.02),
                                  if (recommendation.reviewCount != null)
                                    Flexible(
                                      child: Text(
                                        '(${recommendation.reviewCount})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: ratingSize,
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.color,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (reasonText != null) ...[
                SizedBox(height: badgeGap),
                Container(
                  height: badgeH,
                  alignment: Alignment.centerLeft,
                  padding: EdgeInsets.symmetric(horizontal: w * 0.05),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    borderRadius:
                        BorderRadius.circular(defaultBorderRadious / 2),
                  ),
                  child: Text(
                    reasonText!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: catSize,
                      color: primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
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

  TextStyle? _sectionTitleStyle(BuildContext context) {
    return dynamicSectionTitleStyle(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screenWidth = MediaQuery.of(context).size.width;

    final cardWidth = (screenWidth * 0.40).clamp(140.0, 180.0);
    final imageHeight = cardWidth * 10 / 16;
    final containerHeight = imageHeight + _trendingCardContentHeight(cardWidth);

    if (_isLoading) {
      return SizedBox(
        height: containerHeight,
        child: const Center(child: AppSpinner()),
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
          textStyle: _sectionTitleStyle(context),
        ),
        const SizedBox(height: defaultPadding / 2),
        SizedBox(
          height: containerHeight,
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
                  width: cardWidth,
                  child: _TrendingCard(business: business),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TrendingCard extends StatelessWidget {
  const _TrendingCard({required this.business});

  final TrendingBusiness business;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          productDetailsScreenRoute,
          arguments: business.id,
        );
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final imgHeight = w * 10 / 16;
          final contentHeight = _trendingCardContentHeight(w);
          final hPad = (w * 0.06).clamp(8.0, 12.0);
          final vPad = (contentHeight * 0.10).clamp(3.0, 6.0);
          final contentGap = (contentHeight * 0.08).clamp(2.0, 4.0);
          final catSize = (w * 0.06).clamp(9.0, 11.5);
          final titleSize = (w * 0.075).clamp(11.5, 14.0);
          final ratingSize = (w * 0.058).clamp(9.0, 11.5);
          final starSize = (w * 0.073).clamp(10.0, 13.0);

          return Container(
            decoration: BoxDecoration(
              color: isDark ? Theme.of(context).cardColor : Colors.white,
              borderRadius: BorderRadius.circular(defaultBorderRadious),
              border: Border.all(
                color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: imgHeight,
                  width: double.infinity,
                  child: NetworkImageWithLoader(
                    business.image ?? '',
                    radius: 0,
                    fit: BoxFit.cover,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          translateCategory(context, business.category)
                              .toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: catSize,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                            color: getCategoryColor(business.category),
                          ),
                        ),
                        SizedBox(height: contentGap),
                        Expanded(
                          child: Text(
                            business.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontSize: titleSize,
                                  height: 1.12,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        if (business.rating != null) ...[
                          SizedBox(height: contentGap * 0.5),
                          Row(
                            children: [
                              RatingBarIndicator(
                                rating: business.rating!,
                                itemBuilder: (_, __) => const Icon(
                                  Icons.star_rounded,
                                  color: Colors.amber,
                                ),
                                itemCount: 5,
                                itemSize: starSize,
                              ),
                              SizedBox(width: w * 0.02),
                              if (business.reviewCount != null)
                                Flexible(
                                  child: Text(
                                    '(${business.reviewCount})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: ratingSize,
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.color,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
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

  TextStyle? _sectionTitleStyle(BuildContext context) {
    return dynamicSectionTitleStyle(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screenWidth = MediaQuery.of(context).size.width;

    final cardWidth = (screenWidth * 0.44).clamp(150.0, 190.0);
    final containerHeight = _recommendationCardTotalHeight(cardWidth);

    if (_isLoading) {
      return SizedBox(
        height: containerHeight,
        child: const Center(child: AppSpinner()),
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
          textStyle: _sectionTitleStyle(context),
        ),
        const SizedBox(height: defaultPadding / 2),
        SizedBox(
          height: containerHeight,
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
                  width: cardWidth,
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
