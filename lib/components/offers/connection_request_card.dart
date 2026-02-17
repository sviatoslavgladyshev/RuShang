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

    // --- Shadcn Color Palette (Zinc/Slate feel) ---
    final bgPrimary = isDark ? const Color(0xFF09090B) : Colors.white;
    final bgSecondary = isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5);
    final border = isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final textMain = isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final textMuted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

    Widget card = Container(
      // Shadcn cards usually have no margin by default, handled by parent, 
      // but we keep zero here as requested.
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: bgPrimary,
        borderRadius: BorderRadius.circular(12), // radius-xl
        border: Border.all(color: border, width: 1),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16), // p-4
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- Avatar Section ---
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: border),
                    color: bgSecondary,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: request.senderBusinessImage != null
                      ? NetworkImageWithLoader(
                          request.senderBusinessImage!,
                          fit: BoxFit.cover,
                        )
                      : Center(
                          child: Icon(
                            Icons.business,
                            size: 20,
                            color: textMuted,
                          ),
                        ),
                ),
                
                const SizedBox(width: 12), // gap-3
                
                // --- Info Section ---
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row with Title and Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  request.senderBusinessName,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600, // font-semibold
                                    color: textMain,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(Icons.location_on, 
                                      size: 12, color: textMuted),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Shanghai, China', // Placeholder
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: textMuted,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Actions (moved to top-right for cleaner alignment, 
                          // or keep inline. Here we keep them compact).
                          Row(
                            children: [
                              _ShadcnIconButton(
                                icon: Icons.close,
                                color: textMain, // Standard foreground
                                hoverColor: errorColor.withOpacity(0.1),
                                iconColor: errorColor, // Destructive accent
                                borderColor: border,
                                onPressed: onReject,
                              ),
                              const SizedBox(width: 8),
                              _ShadcnIconButton(
                                icon: Icons.check,
                                // Using the app's purpleColor for the primary action
                                color: isDark ? purpleColor.withOpacity(0.2) : purpleColor.withOpacity(0.1),
                                hoverColor: purpleColor.withOpacity(0.2),
                                iconColor: purpleColor, 
                                borderColor: purpleColor.withOpacity(0.3),
                                onPressed: onAccept,
                              ),
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // --- Description / Note Section ---
            if (request.description != null && request.description!.isNotEmpty) ...[
              const SizedBox(height: 12),
              // Indented to align with text start (40px avatar + 12px gap)
              Padding(
                padding: const EdgeInsets.only(left: 52), 
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: bgSecondary, // muted background
                    borderRadius: BorderRadius.circular(6), // radius-md
                    border: Border.all(color: border.withOpacity(0.5)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(Icons.info_outline, size: 14, color: textMuted),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          request.description!,
                          style: TextStyle(
                            fontSize: 12, // text-xs/sm
                            color: textMain.withOpacity(0.8),
                            height: 1.4,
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

    // Overlap Logic
    if (overlapPrevious) {
      return Transform.translate(
        offset: const Offset(0, -80),
        child: card,
      );
    }

    return card;
  }
}

// Helper Component for Shadcn-style Square Icon Buttons
class _ShadcnIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;
  final Color hoverColor;
  final Color iconColor;
  final Color borderColor;

  const _ShadcnIconButton({
    required this.icon,
    required this.onPressed,
    required this.color,
    required this.hoverColor,
    required this.iconColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent, // Outline/Ghost style
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6), // radius-md
        splashColor: hoverColor,
        highlightColor: hoverColor.withOpacity(0.5),
        child: Container(
          width: 32, // h-8
          height: 32, // w-8
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: borderColor),
            color: color.withOpacity(0.05), // Subtle tint
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 16,
          ),
        ),
      ),
    );
  }
}