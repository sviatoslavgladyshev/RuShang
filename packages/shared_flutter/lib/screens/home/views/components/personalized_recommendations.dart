import 'package:flutter/material.dart';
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
    return const Color(0xFF00B887);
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

IconData getCategoryIcon(String category) {
  final c = category.toLowerCase();
  if (c.contains('restaurant') || c.contains('food') || c.contains('еда')) {
    return Icons.restaurant;
  } else if (c.contains('entertainment') || c.contains('развлеч')) {
    return Icons.music_note;
  } else if (c.contains('beauty') || c.contains('красот')) {
    return Icons.face;
  } else if (c.contains('health') || c.contains('здоров')) {
    return Icons.local_hospital;
  } else if (c.contains('education') || c.contains('образован')) {
    return Icons.school;
  } else if (c.contains('sport') || c.contains('спорт')) {
    return Icons.sports_soccer;
  } else if (c.contains('shop') || c.contains('магазин')) {
    return Icons.shopping_bag;
  } else if (c.contains('service') || c.contains('услуг')) {
    return Icons.build;
  } else if (c.contains('business') || c.contains('бизнес')) {
    return Icons.business;
  } else if (c.contains('legal') || c.contains('юридич')) {
    return Icons.gavel;
  }
  return Icons.category;
}

String _normalizeCategoryToken(String? value) {
  if (value == null) return '';
  final normalized = value
      .toLowerCase()
      .trim()
      .replaceAll('&', 'and')
      .replaceAll(RegExp(r'[^a-z0-9а-яё]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (normalized.isEmpty) return '';

  if (normalized == 'all' ||
      normalized == 'all categories' ||
      normalized == 'all category') {
    return 'all';
  }
  if (normalized.contains('entertain') || normalized.contains('развлеч')) {
    return 'entertainment';
  }
  if (normalized.contains('restaurant') ||
      normalized.contains('food') ||
      normalized.contains('еда') ||
      normalized.contains('restoran')) {
    return 'restaurants';
  }
  if (normalized.contains('service') || normalized.contains('услуг')) {
    return 'services';
  }
  if (normalized.contains('shop') ||
      normalized.contains('store') ||
      normalized.contains('магаз')) {
    return 'shops';
  }
  if (normalized.contains('business') || normalized.contains('бизнес')) {
    return 'businesses';
  }
  if (normalized.contains('education') || normalized.contains('образова')) {
    return 'education';
  }
  if (normalized.contains('health') || normalized.contains('medical') || normalized.contains('здоров')) {
    return 'health';
  }
  if (normalized.contains('sport') || normalized.contains('спорт')) {
    return 'sports';
  }
  if (normalized.contains('beauty') || normalized.contains('красот')) {
    return 'beauty';
  }
  if (normalized.contains('legal') || normalized.contains('юрид')) {
    return 'legal services';
  }

  return normalized;
}

bool _matchesCategory(String sourceCategory, String? selectedCategory) {
  final selected = _normalizeCategoryToken(selectedCategory);
  if (selected.isEmpty || selected == 'all') return true;
  return _normalizeCategoryToken(sourceCategory) == selected;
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
  final contentHeight = (vPad * 2) +
      (catSize * 1.2) +
      (vPad * 0.35) +
      (titleSize * 1.15 * 2) +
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

/// Personalized recommendations section for individual users
class PersonalizedRecommendations extends StatefulWidget {
  const PersonalizedRecommendations({super.key, this.category});

  final String? category;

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

  @override
  void didUpdateWidget(covariant PersonalizedRecommendations oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_normalizeCategoryToken(oldWidget.category) !=
        _normalizeCategoryToken(widget.category)) {
      _loadRecommendations();
    }
  }

  Future<void> _loadRecommendations() async {
    if (mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final recommendations = await RecommendationService.getForUser(limit: 12);
      final filtered = recommendations
          .where((item) => _matchesCategory(item.category, widget.category))
          .take(6)
          .toList();
      if (mounted) {
        setState(() {
          _recommendations = filtered;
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
    final containerHeight =
      _recommendationCardTotalHeight(cardWidth, hasBadge: false);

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
        const SizedBox(height: 4),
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
                    reasonText: null,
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
          final badgeH = _recommendationBadgeHeight(w);
          final badgeGap = _recommendationCardGap(w);
          final bodyHeight = imgHeight + contentHeight;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: bodyHeight,
                child: Stack(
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
                                  Row(
                                    children: [
                                      Icon(
                                        getCategoryIcon(recommendation.category),
                                        size: catSize + 1,
                                        color: getCategoryColor(
                                            recommendation.category),
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          translateCategory(
                                                  context,
                                                  recommendation.category)
                                              .toUpperCase(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: catSize,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.4,
                                            color: getCategoryColor(
                                                recommendation.category),
                                          ),
                                        ),
                                      ),
                                    ],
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
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (recommendation.rating != null)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: _TopRightRatingBadge(
                          rating: recommendation.rating!,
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

  @override
  void didUpdateWidget(covariant TrendingSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_normalizeCategoryToken(oldWidget.category) !=
        _normalizeCategoryToken(widget.category)) {
      _loadTrending();
    }
  }

  Future<void> _loadTrending() async {
    if (mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final trending = await RecommendationService.getTrending(
        limit: 14,
      );
      final filtered = trending
          .where((item) => _matchesCategory(item.category, widget.category))
          .take(6)
          .toList();
      if (mounted) {
        setState(() {
          _trending = filtered;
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

    final cardWidth = (screenWidth * 0.44).clamp(150.0, 190.0);
    final containerHeight =
      _recommendationCardTotalHeight(cardWidth, hasBadge: false);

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
          action: AppTextButton(
            onPressed: () {
              Navigator.pushNamed(context, allTrendingScreenRoute);
            },
            child: Text(l10n.viewAll),
          ),
        ),
        const SizedBox(height: 4),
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
                  child: _RecommendationCard(
                    recommendation: RecommendedBusiness(
                      id: business.id,
                      title: business.title,
                      image: business.image,
                      category: business.category,
                      rating: business.rating,
                      reviewCount: business.reviewCount,
                      score: 0,
                      reasons: const [],
                    ),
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

class RelatedBusinessesVerticalCarousel extends StatelessWidget {
  const RelatedBusinessesVerticalCarousel({super.key, this.category});

  final String? category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allItems = _mockRelatedBusinesses;
    final related = category == null || category!.trim().isEmpty
        ? allItems.take(6).toList()
        : allItems
        .where((item) => _matchesCategory(item.category, category))
            .take(6)
            .toList();

    final items = related.isEmpty ? allItems.take(6).toList() : related;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: l10n.businesses,
          textStyle: dynamicSectionTitleStyle(context),
        ),
        const SizedBox(height: 6),
        ListView.separated(
          itemCount: items.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            return _RelatedBusinessTile(item: items[index]);
          },
        ),
      ],
    );
  }
}

class _RelatedBusinessTile extends StatelessWidget {
  const _RelatedBusinessTile({required this.item});

  final _RelatedBusinessItem item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          productDetailsScreenRoute,
          arguments: item.id,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? Theme.of(context).cardColor
              : whiteColor,
          borderRadius: BorderRadius.circular(defaultBorderRadious),
          border: Border.all(color: blackColor10),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            SizedBox(
              width: 92,
              height: 92,
              child: NetworkImageWithLoader(
                item.image,
                radius: 0,
                fit: BoxFit.cover,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          getCategoryIcon(item.category),
                          size: 13,
                          color: getCategoryColor(item.category),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            translateCategory(context, item.category)
                                .toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.labelSmall?.copyWith(
                                      fontSize: 12,
                                      color: getCategoryColor(item.category),
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 13.5,
                            color: blackColor60,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _TopRightRatingBadge(rating: item.rating),
            ),
          ],
        ),
      ),
    );
  }
}

class _RelatedBusinessItem {
  const _RelatedBusinessItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.category,
    required this.rating,
  });

  final String id;
  final String title;
  final String subtitle;
  final String image;
  final String category;
  final double rating;
}

const List<_RelatedBusinessItem> _mockRelatedBusinesses = [
  _RelatedBusinessItem(
    id: 'company-1',
    title: 'Aria Pasta House',
    subtitle: 'Italian kitchen and brunch',
    image:
        'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=1200&q=80',
    category: 'Restaurants',
    rating: 4.8,
  ),
  _RelatedBusinessItem(
    id: 'company-2',
    title: 'Neon Arcade Club',
    subtitle: 'Retro games and night events',
    image:
        'https://images.unsplash.com/photo-1511512578047-dfb367046420?w=1200&q=80',
    category: 'Entertainment',
    rating: 4.6,
  ),
  _RelatedBusinessItem(
    id: 'company-3',
    title: 'Lotus Care Clinic',
    subtitle: 'General health and diagnostics',
    image:
        'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=1200&q=80',
    category: 'Health',
    rating: 4.7,
  ),
  _RelatedBusinessItem(
    id: 'company-4',
    title: 'Peak Motion Gym',
    subtitle: 'Strength and functional classes',
    image:
        'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=1200&q=80',
    category: 'Sports',
    rating: 4.5,
  ),
  _RelatedBusinessItem(
    id: 'company-5',
    title: 'Sora Beauty Lab',
    subtitle: 'Skincare and hair styling',
    image:
        'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=1200&q=80',
    category: 'Beauty',
    rating: 4.9,
  ),
  _RelatedBusinessItem(
    id: 'company-6',
    title: 'Northbridge School',
    subtitle: 'Language and coding workshops',
    image:
        'https://images.unsplash.com/photo-1509062522246-3755977927d7?w=1200&q=80',
    category: 'Education',
    rating: 4.6,
  ),
  _RelatedBusinessItem(
    id: 'company-7',
    title: 'Pulse Entertainment Hall',
    subtitle: 'Live events and immersive shows',
    image:
        'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=1200&q=80',
    category: 'Entertainment',
    rating: 4.7,
  ),
  _RelatedBusinessItem(
    id: 'company-8',
    title: 'Harbor Gadget Store',
    subtitle: 'Electronics and accessories',
    image:
        'https://images.unsplash.com/photo-1518770660439-4636190af475?w=1200&q=80',
    category: 'Shops',
    rating: 4.5,
  ),
  _RelatedBusinessItem(
    id: 'company-9',
    title: 'Zenith Services Group',
    subtitle: 'Maintenance and home support',
    image:
        'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=1200&q=80',
    category: 'Services',
    rating: 4.4,
  ),
  _RelatedBusinessItem(
    id: 'company-10',
    title: 'Downtown Co-working Hub',
    subtitle: 'Private offices and meeting rooms',
    image:
        'https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=1200&q=80',
    category: 'Businesses',
    rating: 4.6,
  ),
  _RelatedBusinessItem(
    id: 'company-11',
    title: 'Riverfront Bistro',
    subtitle: 'Seasonal cuisine and wine',
    image:
        'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=1200&q=80',
    category: 'Restaurants',
    rating: 4.8,
  ),
  _RelatedBusinessItem(
    id: 'company-12',
    title: 'Atlas Sports Lab',
    subtitle: 'Training programs and coaching',
    image:
        'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=1200&q=80',
    category: 'Sports',
    rating: 4.7,
  ),
];

class _TopRightRatingBadge extends StatelessWidget {
  const _TopRightRatingBadge({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            color: Colors.amber,
            size: 14,
          ),
          const SizedBox(width: 2),
          Text(
            rating.toStringAsFixed(1),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: whiteColor,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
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
