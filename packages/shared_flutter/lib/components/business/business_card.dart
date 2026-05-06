import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/utils/category_translator.dart';

import '../../constants.dart';
import '../network_image_with_loader.dart';

class BusinessCard extends StatelessWidget {
  const BusinessCard({
    super.key,
    required this.image,
    required this.category,
    required this.title,
    this.rating,
    this.reviewCount,
    required this.press,
    this.hideRating = false,
    this.showConnectButton = false,
  });

  final String image;
  final String category;
  final String title;
  final double? rating;
  final int? reviewCount;
  final VoidCallback press;
  final bool hideRating;
  final bool showConnectButton;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth =
            constraints.maxWidth.isFinite && constraints.maxWidth > 0
                ? constraints.maxWidth
                : 156.0;
        final cardHeight =
            constraints.maxHeight.isFinite && constraints.maxHeight > 0
                ? constraints.maxHeight
                : 200.0;

        final imageSize = (cardWidth * 0.56).clamp(58.0, 84.0);
        final topPadding = (cardHeight * 0.06).clamp(8.0, 12.0);
        final sectionGap = (cardHeight * 0.018).clamp(3.0, 6.0);
        final categoryFontSize = (cardWidth * 0.08).clamp(8.0, 10.0);
        final titleFontSize = (cardWidth * 0.095).clamp(10.0, 12.5);
        final ratingFontSize = (cardWidth * 0.078).clamp(8.0, 10.0);

        return SizedBox(
          width: cardWidth,
          height: cardHeight,
          child: AppCard(
            color: isDark ? Theme.of(context).cardColor : Colors.white,
            borderRadius: defaultBorderRadious,
            border: Border.all(
              color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
              width: 1.0,
            ),
            padding: EdgeInsets.zero,
            onTap: press,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: topPadding),
                  child: Center(
                    child: SizedBox(
                      width: imageSize,
                      height: imageSize,
                      child: ClipOval(
                        child: NetworkImageWithLoader(
                          image,
                          radius: 0,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: sectionGap),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding / 2,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getCategoryIcon(category),
                              size: categoryFontSize + 3,
                              color: _getCategoryColor(category),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                translateCategory(context, category).toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.left,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontSize: categoryFontSize,
                                      fontWeight: FontWeight.w700,
                                      color: _getCategoryColor(category),
                                      letterSpacing: 0.3,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontSize: titleFontSize,
                                height: 1.15,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        if (showConnectButton)
                          GestureDetector(
                            onTap: press,
                            child: Container(
                              width: (cardWidth * 0.84).clamp(92.0, 118.0),
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: blackColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  AppLocalizations.of(context)!.connect,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          )
                        else if (!hideRating)
                          _buildRating(context, ratingFontSize)
                        else
                          const SizedBox(height: 1),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRating(BuildContext context, double ratingFontSize) {
    if (rating != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          RatingBarIndicator(
            rating: rating!,
            itemBuilder: (context, index) => const Icon(
              Icons.star,
              color: Colors.amber,
            ),
            itemCount: 5,
            itemSize: 10,
          ),
          const SizedBox(width: defaultPadding / 4),
          if (reviewCount != null)
            Flexible(
              child: Text(
                '($reviewCount)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                  fontSize: ratingFontSize,
                ),
              ),
            ),
        ],
      );
    }

    return Text(
      AppLocalizations.of(context)?.noRatings ?? 'No ratings',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: Theme.of(context).textTheme.bodyMedium?.color,
        fontSize: ratingFontSize,
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    final categoryLower = category.toLowerCase();

    if (categoryLower.contains('restaurant') ||
        categoryLower.contains('food') ||
        categoryLower.contains('еда')) {
      return Icons.restaurant;
    }
    if (categoryLower.contains('entertainment') ||
        categoryLower.contains('развлеч')) {
      return Icons.music_note;
    }
    if (categoryLower.contains('beauty') || categoryLower.contains('красот')) {
      return Icons.face;
    }
    if (categoryLower.contains('health') || categoryLower.contains('здоров')) {
      return Icons.local_hospital;
    }
    if (categoryLower.contains('education') ||
        categoryLower.contains('образован')) {
      return Icons.school;
    }
    if (categoryLower.contains('sport') || categoryLower.contains('спорт')) {
      return Icons.sports_soccer;
    }
    if (categoryLower.contains('shop') || categoryLower.contains('магазин')) {
      return Icons.shopping_bag;
    }
    if (categoryLower.contains('service') || categoryLower.contains('услуг')) {
      return Icons.build;
    }
    if (categoryLower.contains('business') || categoryLower.contains('бизнес')) {
      return Icons.business;
    }
    if (categoryLower.contains('legal') || categoryLower.contains('юридич')) {
      return Icons.gavel;
    }
    return Icons.category;
  }

  Color _getCategoryColor(String category) {
    final categoryLower = category.toLowerCase();

    if (categoryLower.contains('restaurant') ||
        categoryLower.contains('food') ||
        categoryLower.contains('еда')) {
      return const Color(0xFFE63946);
    }
    if (categoryLower.contains('entertainment') ||
        categoryLower.contains('развлеч')) {
      return const Color(0xFF00B887);
    }
    if (categoryLower.contains('beauty') || categoryLower.contains('красот')) {
      return const Color(0xFFFF006E);
    }
    if (categoryLower.contains('health') || categoryLower.contains('здоров')) {
      return const Color(0xFF4A90E2);
    }
    if (categoryLower.contains('education') ||
        categoryLower.contains('образован')) {
      return const Color(0xFF8338EC);
    }
    if (categoryLower.contains('sport') || categoryLower.contains('спорт')) {
      return const Color(0xFF16161E);
    }
    if (categoryLower.contains('shop') || categoryLower.contains('магазин')) {
      return const Color(0xFFFF8500);
    }
    if (categoryLower.contains('service') || categoryLower.contains('услуг')) {
      return const Color(0xFF3A86FF);
    }
    if (categoryLower.contains('business') || categoryLower.contains('бизнес')) {
      return const Color(0xFF8B5CF6);
    }
    if (categoryLower.contains('legal') || categoryLower.contains('юридич')) {
      return const Color(0xFF1A1A2E);
    }

    return primaryColor;
  }
}
