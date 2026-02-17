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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Shadcn Color Palette Mappings
    final backgroundColor = isDark ? const Color(0xFF09090B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final foregroundColor = isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final mutedForeground = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
    final mutedBg = isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5);

    return Container(
      margin: const EdgeInsets.only(bottom: defaultPadding / 2),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12), // radius-lg
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              offset: const Offset(0, 2),
              blurRadius: 4,
            ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding / 1.5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section (Rounded Rectangle instead of Circle for Shadcn feel)
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                border: Border.all(color: borderColor),
                borderRadius: BorderRadius.circular(8), // radius-md
                color: mutedBg,
              ),
              clipBehavior: Clip.antiAlias,
              child: offer.image != null
                  ? Image.network(
                      offer.image!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _PlaceholderIcon(color: mutedForeground),
                    )
                  : _PlaceholderIcon(color: mutedForeground),
            ),
            const SizedBox(width: defaultPadding),

            // Content Section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: Title + Expiry Badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          offer.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: foregroundColor,
                            letterSpacing: -0.4,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (offer.expiresAt != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: offer.daysRemaining <= 3
                                ? (isDark ? Colors.red.withOpacity(0.2) : Colors.red[50])
                                : mutedBg,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: offer.daysRemaining <= 3
                                  ? Colors.red.withOpacity(0.5)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            '${offer.daysRemaining} ${l10n.daysLeft}',
                            style: TextStyle(
                              color: offer.daysRemaining <= 3
                                  ? Colors.red
                                  : mutedForeground,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Stats Row
                  Row(
                    children: [
                      _StatItem(
                        icon: Icons.visibility_outlined,
                        value: offer.views.toString(),
                        label: l10n.views,
                        color: mutedForeground,
                      ),
                      const SizedBox(width: 12),
                      _StatItem(
                        icon: Icons.ads_click_outlined, // More modern click icon
                        value: offer.clicks.toString(),
                        label: l10n.clicks,
                        color: mutedForeground,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF4F4F5)), // Separator
                  const SizedBox(height: 12),

                  // Actions Row
                  Row(
                    children: [
                      Expanded(
                        child: _ShadcnButton(
                          label: l10n.edit,
                          onPressed: onEdit,
                          isDark: isDark,
                          backgroundColor: backgroundColor,
                          borderColor: borderColor,
                          textColor: foregroundColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ShadcnButton(
                          label: offer.isActive ? l10n.pause : l10n.activate,
                          onPressed: onToggleStatus,
                          isDark: isDark,
                          // Active status gets a subtle tint
                          backgroundColor: offer.isActive
                              ? (isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5))
                              : backgroundColor,
                          borderColor: offer.isActive
                              ? (isDark ? const Color(0xFF059669) : const Color(0xFF10B981))
                              : borderColor,
                          textColor: offer.isActive
                              ? (isDark ? const Color(0xFF34D399) : const Color(0xFF047857))
                              : foregroundColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _ShadcnIconButton(
                        icon: Icons.delete_outline,
                        onPressed: onDelete,
                        color: errorColor, // Using imported constants
                        hoverBg: errorColor.withOpacity(0.1),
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

// -----------------------------------------------------------------------------
// Helper Components
// -----------------------------------------------------------------------------

class _PlaceholderIcon extends StatelessWidget {
  final Color color;
  const _PlaceholderIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(Icons.image_outlined, size: 24, color: color.withOpacity(0.5)),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: color,
          ),
        ),
        const SizedBox(width: 3),
        Text(
          label.toLowerCase(),
          style: TextStyle(
            color: color.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _ShadcnButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isDark;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;

  const _ShadcnButton({
    required this.label,
    required this.onPressed,
    required this.isDark,
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6), // radius-sm
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        hoverColor: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
        child: Container(
          height: 32, // h-8
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShadcnIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;
  final Color hoverBg;

  const _ShadcnIconButton({
    required this.icon,
    required this.onPressed,
    required this.color,
    required this.hoverBg,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        hoverColor: hoverBg,
        child: Container(
          height: 32,
          width: 32,
          alignment: Alignment.center,
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }
}