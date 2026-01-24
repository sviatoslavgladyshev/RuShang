import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/recommendation_service.dart';
import 'package:shop/components/network_image_with_loader.dart';

class PartnerDetailsScreen extends StatelessWidget {
  final RecommendedBusiness partner;

  const PartnerDetailsScreen({
    super.key,
    required this.partner,
  });

  Color _getScoreColor(double score) {
    if (score >= 0.8) return successColor;
    if (score >= 0.6) return primaryColor;
    if (score >= 0.4) return Colors.orange;
    return Colors.grey;
  }

  String _getScoreLabel(double score) {
    if (score >= 0.8) return 'Excellent Match';
    if (score >= 0.6) return 'Good Match';
    if (score >= 0.4) return 'Potential Match';
    return 'Low Match';
  }

  String _getReasonText(AppLocalizations l10n, String reason) {
    switch (reason) {
      case 'complementary_services':
        return l10n.complementaryServices;
      case 'similar_target_market':
        return l10n.similarTargetMarket;
      case 'geographic_proximity':
        return l10n.geographicProximity;
      case 'successful_past_collaborations':
        return l10n.successfulPastCollaborations;
      case 'industry_leader':
        return l10n.industryLeader;
      case 'growth_potential':
        return l10n.growthPotential;
      case 'highly_rated':
        return l10n.highlyRated;
      case 'popular':
        return l10n.popular;
      default:
        return reason.replaceAll('_', ' ').toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scoreColor = _getScoreColor(partner.score);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.partnerDetails,
          style: TextStyle(color: Theme.of(context).textTheme.titleLarge?.color),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Match Score Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(defaultPadding),
              decoration: BoxDecoration(
                color: scoreColor.withOpacity(0.1),
                border: Border(
                  bottom: BorderSide(
                    color: scoreColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: scoreColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, color: Colors.white, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${(partner.score * 100).toInt()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: defaultPadding / 2),
                  Text(
                    _getScoreLabel(partner.score),
                    style: TextStyle(
                      color: scoreColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // Content Section
            Container(
              color: Theme.of(context).cardColor,
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Business Info
                  Row(
                    children: [
                      if (partner.image != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(defaultBorderRadious),
                          child: SizedBox(
                            width: 80,
                            height: 80,
                            child: NetworkImageWithLoader(
                              partner.image!,
                              fit: BoxFit.cover,
                            ),
                          ),
                        )
                      else
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey[700]
                                : Colors.grey[300],
                            borderRadius: BorderRadius.circular(defaultBorderRadious),
                          ),
                          child: Icon(
                            Icons.business,
                            size: 40,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                        ),
                      const SizedBox(width: defaultPadding),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              partner.title,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(defaultBorderRadious / 2),
                              ),
                              child: Text(
                                partner.category.toUpperCase(),
                                style: TextStyle(
                                  color: primaryColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: defaultPadding),

                  // Business ID
                  Row(
                    children: [
                      Icon(Icons.tag, size: 16, color: Theme.of(context).textTheme.bodySmall?.color),
                      const SizedBox(width: 8),
                      Text(
                        '${l10n.businessId}: ${partner.id}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).textTheme.bodySmall?.color,
                            ),
                      ),
                    ],
                  ),

                  // Rating Section
                  if (partner.rating != null) ...[
                    const SizedBox(height: defaultPadding),
                    Container(
                      padding: const EdgeInsets.all(defaultPadding),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[800]
                            : Colors.grey[50],
                        borderRadius: BorderRadius.circular(defaultBorderRadious),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber[700], size: 20),
                          const SizedBox(width: 8),
                          Text(
                            partner.rating!.toStringAsFixed(1),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '(${partner.reviewCount ?? 0} ${l10n.reviews})',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).textTheme.bodySmall?.color,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Address
                  if (partner.address != null) ...[
                    const SizedBox(height: defaultPadding),
                    Container(
                      padding: const EdgeInsets.all(defaultPadding),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[800]
                            : Colors.grey[50],
                        borderRadius: BorderRadius.circular(defaultBorderRadious),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.location_on, size: 20, color: Theme.of(context).textTheme.bodySmall?.color),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              partner.address!,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).textTheme.bodyMedium?.color,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Why Recommended Section
                  if (partner.reasons.isNotEmpty) ...[
                    const SizedBox(height: defaultPadding * 1.5),
                    Text(
                      l10n.whyRecommended,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: defaultPadding / 2),
                    ...partner.reasons.map((reason) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.all(defaultPadding),
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(defaultBorderRadious),
                            border: Border.all(
                              color: primaryColor.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, size: 20, color: primaryColor),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _getReasonText(l10n, reason),
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ],

                  // Partnership Suggestion
                  const SizedBox(height: defaultPadding * 1.5),
                  Container(
                    padding: const EdgeInsets.all(defaultPadding),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryColor.withOpacity(0.1), primaryColor.withOpacity(0.05)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                      border: Border.all(
                        color: primaryColor.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.handshake, size: 24, color: primaryColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.partnershipOpportunity,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.considerCollaboration,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).textTheme.bodyMedium?.color,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Action Buttons
                  const SizedBox(height: defaultPadding * 1.5),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            // Navigate to business profile/details
                            // Navigator.pushNamed(context, productDetailsScreenRoute, arguments: partner.id);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Theme.of(context).colorScheme.secondary,
                            side: BorderSide(color: Theme.of(context).colorScheme.secondary),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            minimumSize: const Size(0, 48),
                          ),
                          icon: const Icon(Icons.visibility),
                          label: Text(l10n.viewProfile),
                        ),
                      ),
                      const SizedBox(width: defaultPadding),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // Navigate to create B2B offer with this partner pre-selected
                            // Navigator.pushNamed(context, createB2BOfferScreenRoute, arguments: partner.id);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.secondary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            minimumSize: const Size(0, 48),
                          ),
                          icon: const Icon(Icons.handshake),
                          label: Text(l10n.connect),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
