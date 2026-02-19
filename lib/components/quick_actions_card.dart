import 'package:flutter/material.dart';
import 'package:shop/components/custom_ui.dart';
import 'package:shop/components/shadcn_widgets.dart';
import 'package:shop/constants.dart';
import 'package:shop/core/text_styles.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/route/screen_export.dart';

Widget buildQuickActions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ShadcnPrimaryButton(
                onPressed: () {
                  Navigator.pushNamed(context, businessPublishScreenRoute);
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(l10n.createOffer ?? 'Create Offer'),
                  ],
                ),
              ),
            ),
            const SizedBox(width: defaultPadding / 2),
            Expanded(
              child: ShadcnGhostButton(
                onPressed: () {
                  Navigator.pushNamed(context, myOffersScreenRoute);
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.local_offer, size: 18),
                    const SizedBox(width: 8),
                    Text(l10n.myOffers),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: defaultPadding / 2),
        Row(
          children: [
            Expanded(
              child: ShadcnGhostButton(
                onPressed: () {
                  Navigator.pushNamed(context, ordersScreenRoute);
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.request_quote, size: 18),
                    const SizedBox(width: 8),
                    Text(l10n.serviceRequests),
                  ],
                ),
              ),
            ),
            const SizedBox(width: defaultPadding / 2),
            Expanded(
              child: ShadcnGhostButton(
                onPressed: () {
                  Navigator.pushNamed(context, conversationsScreenRoute);
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.message, size: 18),
                    const SizedBox(width: 8),
                    Text(l10n.messages),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

class QuickActionsCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String buttonText;
  final VoidCallback onPressed;
  const QuickActionsCard({super.key, required this.title, required this.icon, required this.buttonText, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return buildQuickActions(context);
  }
}