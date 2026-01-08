import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/business_offer_service.dart';

class OfferCard extends StatelessWidget {
  final BusinessOfferModel offer;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleStatus;

  const OfferCard({
    super.key,
    required this.offer,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isExpired = offer.isExpired;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(bottom: defaultPadding / 8),
      clipBehavior: Clip.antiAlias,
      color: isDark ? Theme.of(context).cardColor : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(defaultBorderRadious),
        side: BorderSide(
          color: isDark ? Colors.grey[700]! : Colors.grey.shade300,
          width: 1.0,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: defaultPadding / 2,
          right: defaultPadding / 2,
          top: defaultPadding / 2,
          bottom: defaultPadding / 8,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Image on the left
            if (offer.image != null)
              Transform.translate(
                offset: const Offset(0, -4),
                child: Padding(
                  padding: const EdgeInsets.only(right: defaultPadding),
                  child: ClipOval(
                    child: Image.network(
                      offer.image!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 60,
                        height: 60,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[700]
                            : Colors.grey[300],
                        child: Center(
                          child: Icon(
                            Icons.image,
                            size: 24,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              Transform.translate(
                offset: const Offset(0, -4),
                child: Padding(
                  padding: const EdgeInsets.only(right: defaultPadding),
                  child: ClipOval(
                    child: Container(
                      width: 60,
                      height: 60,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[700]
                          : Colors.grey[300],
                      child: Center(
                        child: Icon(
                          Icons.image,
                          size: 24,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            // Content on the right
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          offer.title,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).textTheme.titleSmall?.color,
                              ),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -2),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isExpired ? errorColor : successColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isExpired ? l10n.expired : l10n.active,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: defaultPadding / 4),

                  // Stats Row
                  Row(
                    children: [
                      _StatChip(
                        icon: Icons.visibility,
                        value: offer.views.toString(),
                        label: l10n.views,
                      ),
                      const SizedBox(width: defaultPadding / 2),
                      _StatChip(
                        icon: Icons.touch_app,
                        value: offer.clicks.toString(),
                        label: l10n.clicks,
                      ),
                      const Spacer(),
                      if (offer.expiresAt != null)
                        Text(
                          '${offer.daysRemaining} ${l10n.daysLeft}',
                          style: TextStyle(
                            color: offer.daysRemaining <= 3
                                ? errorColor
                                : Theme.of(context).textTheme.bodySmall?.color,
                            fontWeight: FontWeight.w500,
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit, size: 12),
                          label: Text(l10n.edit, style: const TextStyle(fontSize: 10)),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                            minimumSize: const Size(0, 24),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onToggleStatus,
                          icon: Icon(
                            offer.isActive ? Icons.pause : Icons.play_arrow,
                            size: 12,
                            color: offer.isActive ? successColor : null,
                          ),
                          label: Text(
                            offer.isActive ? l10n.pause : l10n.activate,
                            style: TextStyle(
                              fontSize: 10,
                              color: offer.isActive ? successColor : null,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                            minimumSize: const Size(0, 24),
                            backgroundColor: offer.isActive ? Colors.transparent : null,
                            side: BorderSide(
                              color: offer.isActive ? successColor : Colors.grey,
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete_outline, size: 16),
                        color: errorColor,
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(
                          minWidth: 24,
                          minHeight: 24,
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

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatChip({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Theme.of(context).textTheme.bodySmall?.color),
        const SizedBox(width: 3),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).textTheme.bodySmall?.color,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

