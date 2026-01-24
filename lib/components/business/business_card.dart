import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/utils/category_translator.dart';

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
    return SizedBox(
      width: 140,
      height: 200,
      child: Card(
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        color: isDark ? Theme.of(context).cardColor : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(defaultBorderRadious),
          side: BorderSide(
            color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
            width: 1.0,
          ),
        ),
        child: OutlinedButton(
          onPressed: press,
          style: OutlinedButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              backgroundColor: isDark ? Theme.of(context).cardColor : Colors.white,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(defaultBorderRadious),
              )),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            Padding(
              padding: EdgeInsets.only(
                top: defaultPadding / 1.4,
                bottom: defaultPadding / 2,
              ),
              child: Center(
                child: SizedBox(
                  width: 80,
                  height: 80,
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
                    horizontal: defaultPadding / 4, vertical: 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min, // Use min to prevent overflow
                  children: [
                    SizedBox(
                      height: 20,
                      child: Center(
                        child: Text(
                          translateCategory(context, category).toUpperCase(),
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(
                                fontSize: 9,
                                color: _getCategoryColor(category),
                                fontWeight: FontWeight.bold,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(height: 0), // Reduced spacing - title closer to category
                    Container(
                      constraints: const BoxConstraints(
                        minHeight: 32, // Increased height to accommodate 2 lines properly
                        maxHeight: 34, // Reduced maxHeight slightly to prevent overflow
                      ),
                      width: double.infinity,
                      color: isDark ? Theme.of(context).cardColor : Colors.white, // Theme-aware background to prevent overlay
                      padding: EdgeInsets.only(
                        bottom: showConnectButton ? 4 : 0, // Increased padding for more space between title and button
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall!
                              .copyWith(
                                fontSize: 11,
                                height: 1.2, // Explicit line height to ensure proper spacing
                                color: Theme.of(context).textTheme.titleSmall?.color,
                              ),
                        ),
                      ),
                    ),
                    if (showConnectButton) ...[
                      const SizedBox(height: 4), // Increased spacing between title and button
                      Container(
                        width: 100,
                        height: 24, // Fixed height for button
                        margin: const EdgeInsets.only(bottom: 10), // Slightly reduced to prevent overflow
                          child: ElevatedButton(
                          onPressed: press,
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            backgroundColor: Theme.of(context).colorScheme.secondary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(defaultBorderRadious * 2),
                            ),
                          ),
                          child: Text(
                            'Connect',
                            style: TextStyle(fontSize: 10),
                          ),
                        ),
                      ),
                    ],
                    if (!showConnectButton) const Spacer(), // Only spacer when no button
                    if (!hideRating) ...[
                      if (showConnectButton) const SizedBox(height: 2) else const SizedBox(height: 2), // Reduced spacing when button exists
                      if (rating != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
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
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                          ],
                        )
                      else
                        Text(
                          AppLocalizations.of(context)?.noRatings ?? "No ratings",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .color,
                            fontSize: 9,
                          ),
                        ),
                    ],
                    if (showConnectButton && !hideRating) 
                      const SizedBox(height: 2), // Small spacing instead of Spacer to prevent overflow
                  ],
                ),
              ),
            ),
        ],
      ),
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    // Map categories to specific vibrant colors
    final categoryLower = category.toLowerCase();
    
    if (categoryLower.contains('restaurant') || categoryLower.contains('food') || categoryLower.contains('еда')) {
      return const Color(0xFFE63946); // Vibrant Red
    } else if (categoryLower.contains('entertainment') || categoryLower.contains('развлеч')) {
      return const Color(0xFF06FFA5); // Bright Teal
    } else if (categoryLower.contains('beauty') || categoryLower.contains('красот')) {
      return const Color(0xFFFF006E); // Hot Pink
    } else if (categoryLower.contains('health') || categoryLower.contains('здоров')) {
      return const Color(0xFF4A90E2); // Soft Blue
    } else if (categoryLower.contains('education') || categoryLower.contains('образован')) {
      return const Color(0xFF8338EC); // Bright Purple
    } else if (categoryLower.contains('sport') || categoryLower.contains('спорт')) {
      return const Color(0xFF06FF00); // Bright Green
    } else if (categoryLower.contains('shop') || categoryLower.contains('магазин')) {
      return const Color(0xFFFF8500); // Bright Orange
    } else if (categoryLower.contains('service') || categoryLower.contains('услуг')) {
      return const Color(0xFF3A86FF); // Bright Blue
    } else if (categoryLower.contains('business') || categoryLower.contains('бизнес')) {
      return const Color(0xFF8B5CF6); // Vibrant Purple
    } else if (categoryLower.contains('legal') || categoryLower.contains('юридич')) {
      return const Color(0xFF1A1A2E); // Dark Blue/Navy
    } else {
      return primaryColor; // Default primary color
    }
  }
}

