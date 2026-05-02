import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_widgets.dart';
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
  final String image, category, title;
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
                : 140.0;
        final cardHeight =
            constraints.maxHeight.isFinite && constraints.maxHeight > 0
                ? constraints.maxHeight
                : 200.0;
        final imageSize = (cardWidth * 0.62).clamp(56.0, 80.0);
        final topPadding = (cardHeight * 0.06).clamp(8.0, 12.0);
        final imageBottomPadding = (cardHeight * 0.03).clamp(4.0, 8.0);
        final contentGap = (cardHeight * 0.018).clamp(2.0, 4.0);
        final titleFontSize = (cardWidth * 0.1).clamp(10.0, 11.5);
        final categoryFontSize = (cardWidth * 0.083).clamp(8.0, 9.5);
        final ratingFontSize = (cardWidth * 0.083).clamp(8.0, 9.0);
        final titleHeight = showConnectButton ? 30.0 : 34.0;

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: topPadding,
                    bottom: imageBottomPadding,
                  ),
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
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding / 4,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 18,
                          child: Center(
                            child: Text(
                              translateCategory(context, category)
                                  .toUpperCase(),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(
                                    fontSize: categoryFontSize,
                                    color: _getCategoryColor(category),
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        ),
                        SizedBox(height: contentGap),
                        SizedBox(
                          height: titleHeight,
                          width: double.infinity,
                          child: Center(
                            child: Text(
                              title,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall!
                                  .copyWith(
                                    fontSize: titleFontSize,
                                    height: 1.15,
                                    color: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.color,
                                  ),
                            ),
                          ),
                        ),
                        if (showConnectButton) ...[
                          SizedBox(height: contentGap),
                          SizedBox(
                            width: (cardWidth * 0.82).clamp(84.0, 100.0),
                            height: 24,
                            child: ShadcnPrimaryButton(
                              onPressed: press,
                              color: Colors.black,
                              child: const Text(
                                'Connect',
                                style: TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                        ] else
                          const Spacer(),
                        if (!hideRating) ...[
                          SizedBox(height: contentGap),
                          if (rating != null)
                            Row(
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
                                      "($reviewCount)",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyMedium!
                                            .color,
                                        fontSize: ratingFontSize,
                                      ),
                                    ),
                                  ),
                              ],
                            )
                          else
                            Text(
                              AppLocalizations.of(context)?.noRatings ??
                                  "No ratings",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyMedium!
                                    .color,
                                fontSize: ratingFontSize,
                              ),
                            ),
                        ],
                        SizedBox(height: contentGap),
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

  Color _getCategoryColor(String category) {
    // Map categories to specific vibrant colors
    final categoryLower = category.toLowerCase();

    if (categoryLower.contains('restaurant') ||
        categoryLower.contains('food') ||
        categoryLower.contains('еда')) {
      return const Color(0xFFE63946); // Vibrant Red
    } else if (categoryLower.contains('entertainment') ||
        categoryLower.contains('развлеч')) {
      return const Color(0xFF06FFA5); // Bright Teal
    } else if (categoryLower.contains('beauty') ||
        categoryLower.contains('красот')) {
      return const Color(0xFFFF006E); // Hot Pink
    } else if (categoryLower.contains('health') ||
        categoryLower.contains('здоров')) {
      return const Color(0xFF4A90E2); // Soft Blue
    } else if (categoryLower.contains('education') ||
        categoryLower.contains('образован')) {
      return const Color(0xFF8338EC); // Bright Purple
    } else if (categoryLower.contains('sport') ||
        categoryLower.contains('спорт')) {
      return const Color(0xFF16161E); // Black theme accent
    } else if (categoryLower.contains('shop') ||
        categoryLower.contains('магазин')) {
      return const Color(0xFFFF8500); // Bright Orange
    } else if (categoryLower.contains('service') ||
        categoryLower.contains('услуг')) {
      return const Color(0xFF3A86FF); // Bright Blue
    } else if (categoryLower.contains('business') ||
        categoryLower.contains('бизнес')) {
      return const Color(0xFF8B5CF6); // Vibrant Purple
    } else if (categoryLower.contains('legal') ||
        categoryLower.contains('юридич')) {
      return const Color(0xFF1A1A2E); // Dark Blue/Navy
    } else {
      return primaryColor; // Default primary color
    }
  }
}
