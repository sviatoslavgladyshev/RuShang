import 'package:flutter/material.dart';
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
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, businessPublishScreenRoute);
                },
                icon: const Icon(Icons.add),
                label: Text(l10n.createOffer ?? 'Create Offer'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: defaultPadding),
                ),
              ),
            ),
            const SizedBox(width: defaultPadding / 2),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, myOffersScreenRoute);
                },
                icon: const Icon(Icons.local_offer),
                label: Text(l10n.myOffers),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: defaultPadding),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: defaultPadding / 2),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, ordersScreenRoute);
                },
                icon: const Icon(Icons.request_quote),
                label: Text(l10n.serviceRequests),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: defaultPadding),
                ),
              ),
            ),
            const SizedBox(width: defaultPadding / 2),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, conversationsScreenRoute);
                },
                icon: const Icon(Icons.message),
                label: Text(l10n.messages),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: defaultPadding),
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