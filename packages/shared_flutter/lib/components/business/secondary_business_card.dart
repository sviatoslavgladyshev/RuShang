import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/utils/category_translator.dart';
import 'package:expandly/components/shadcn_widgets.dart';

import '../../constants.dart';
import '../network_image_with_loader.dart';

class SecondaryBusinessCard extends StatelessWidget {
  const SecondaryBusinessCard({
    super.key,
    required this.image,
    required this.category,
    required this.title,
    this.rating,
    this.reviewCount,
    this.press,
    this.style,
  });
  final String image, category, title;
  final double? rating;
  final int? reviewCount;
  final VoidCallback? press;

  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: 256, minHeight: 114,
        maxWidth: 256, maxHeight: 114,
      ),
      child: ShadcnGhostButton(
        onPressed: press ?? () {},
        padding: const EdgeInsets.all(8),
        child: Row(
        children: [
          AspectRatio(
            aspectRatio: 1.15,
            child: NetworkImageWithLoader(image, radius: defaultBorderRadious),
          ),
          const SizedBox(width: defaultPadding / 4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding / 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    translateCategory(context, category).toUpperCase(),
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .copyWith(fontSize: 10),
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall!
                        .copyWith(fontSize: 12),
                  ),
                  const Spacer(),
                  if (rating != null)
                    Row(
                      children: [
                        RatingBarIndicator(
                          rating: rating!,
                          itemBuilder: (context, index) => const Icon(
                            Icons.star,
                            color: Colors.amber,
                          ),
                          itemCount: 5,
                          itemSize: 12,
                        ),
                        const SizedBox(width: defaultPadding / 4),
                        if (reviewCount != null)
                          Text(
                            "($reviewCount)",
                            style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .color,
                              fontSize: 10,
                            ),
                          ),
                      ],
                    )
                  else
                    Text(
                      AppLocalizations.of(context)?.noRatings ?? "No ratings",
                      style: TextStyle(
                        color: Theme.of(context)
                            .textTheme
                            .bodyMedium!
                            .color,
                        fontSize: 10,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

