import 'package:flutter/material.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/business/business_card.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/services/recommendation_service.dart';

class AllRecommendationsScreen extends StatefulWidget {
  const AllRecommendationsScreen({super.key});

  @override
  State<AllRecommendationsScreen> createState() =>
      _AllRecommendationsScreenState();
}

class _AllRecommendationsScreenState extends State<AllRecommendationsScreen> {
  bool _isLoading = true;
  List<RecommendedBusiness> _recommendations = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final recommendations =
          await RecommendationService.getForUser(limit: 100);
      if (mounted) {
        setState(() {
          _recommendations = recommendations;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading recommendations: $e');
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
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

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(l10n.recommendedForYou),
      ),
      body: _isLoading
          ? const Center(child: AppSpinner())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.noRecommendations,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: defaultPadding),
                      ShadcnPrimaryButton(
                        onPressed: _loadRecommendations,
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                )
              : _recommendations.isEmpty
                  ? Center(
                      child: Text(
                        l10n.noRecommendations,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadRecommendations,
                      child: GridView.builder(
                        padding: const EdgeInsets.all(defaultPadding),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.7,
                          crossAxisSpacing: defaultPadding,
                          mainAxisSpacing: defaultPadding,
                        ),
                        itemCount: _recommendations.length,
                        itemBuilder: (context, index) {
                          final recommendation = _recommendations[index];
                          final reasonText = recommendation.reasons.isNotEmpty
                              ? _getReasonText(
                                  l10n, recommendation.reasons.first)
                              : null;

                          return GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                productDetailsScreenRoute,
                                arguments: recommendation.id,
                              );
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: BusinessCard(
                                    image: recommendation.image ?? '',
                                    category: recommendation.category,
                                    title: recommendation.title,
                                    rating: recommendation.rating,
                                    reviewCount: recommendation.reviewCount,
                                    press: () {
                                      Navigator.pushNamed(
                                        context,
                                        productDetailsScreenRoute,
                                        arguments: recommendation.id,
                                      );
                                    },
                                  ),
                                ),
                                if (reasonText != null) ...[
                                  const SizedBox(height: defaultPadding / 2),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          primaryColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      reasonText,
                                      style: const TextStyle(
                                        color: primaryColor,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
