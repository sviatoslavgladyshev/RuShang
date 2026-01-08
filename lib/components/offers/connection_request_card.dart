import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/services/b2b_offer_service.dart';
import 'package:shop/components/network_image_with_loader.dart';

class ConnectionRequestCard extends StatelessWidget {
  final B2BOfferModel request;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final bool overlapPrevious;

  const ConnectionRequestCard({
    super.key,
    required this.request,
    required this.onAccept,
    required this.onReject,
    this.overlapPrevious = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Widget card = Container(
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: isDark ? Theme.of(context).cardColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding / 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Column 1: Icon (circular)
                ClipOval(
                  child: request.senderBusinessImage != null
                      ? SizedBox(
                          width: 40,
                          height: 40,
                          child: NetworkImageWithLoader(
                            request.senderBusinessImage!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Container(
                          width: 40,
                          height: 40,
                          color: isDark ? Colors.grey[700] : Colors.grey[300],
                          child: Icon(
                            Icons.business,
                            size: 24,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                        ),
                ),
                const SizedBox(width: defaultPadding / 2),
                // Column 2: Company title and label
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Company title
                      Text(
                        request.senderBusinessName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).textTheme.titleSmall?.color,
                            ),
                      ),
                      // Location
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 12,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Shanghai, China', // TODO: Replace with actual location from sender business
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context).textTheme.bodySmall?.color,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: defaultPadding / 2),
                // Column 3: Reject/Accept buttons
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Reject button (circular) - on the left
                    Material(
                      color: isDark ? Theme.of(context).cardColor : Colors.white,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: onReject,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: errorColor,
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.close,
                            color: errorColor,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: defaultPadding / 2),
                    // Accept button (circular) - on the right
                    Material(
                      color: isDark ? Theme.of(context).cardColor : Colors.white,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: onAccept,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: purpleColor,
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.check,
                            color: purpleColor,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            // Note under the buttons (aligned with company title column, not under icon)
            if (request.description != null && request.description!.isNotEmpty) ...[
              const SizedBox(height: 1),
              Padding(
                padding: EdgeInsets.only(
                  left: 40 + defaultPadding / 2, // Align with company title column
                  bottom: defaultPadding / 8,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.grey[800]
                        : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark
                          ? Colors.grey[700]!
                          : Colors.grey[200]!,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.note_outlined, size: 20, color: Theme.of(context).textTheme.bodySmall?.color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          request.description!,
                          style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Theme.of(context).textTheme.bodyLarge?.color
                                : Colors.grey[800],
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (overlapPrevious) {
      return Transform.translate(
        offset: const Offset(0, -80),
        child: card,
      );
    }

    return card;
  }
}

