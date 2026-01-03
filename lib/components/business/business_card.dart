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
  });
  final String image, category, title;
  final double? rating;
  final int? reviewCount;
  final VoidCallback press;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: press,
      style: OutlinedButton.styleFrom(
          minimumSize: const Size(140, 220),
          maximumSize: const Size(140, 220),
          padding: const EdgeInsets.all(8)),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 1.15,
            child: NetworkImageWithLoader(image, radius: defaultBorderRadious),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: defaultPadding / 2, vertical: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    translateCategory(context, category).toUpperCase(),
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .copyWith(fontSize: 9),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall!
                          .copyWith(fontSize: 11),
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (rating != null)
                    Row(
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}

