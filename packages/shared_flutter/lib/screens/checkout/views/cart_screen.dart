import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(AppLocalizations.of(context)!.favorites),
      ),
      useSafeArea: true,
      body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.bookmark_border,
                size: 64,
                color: Theme.of(context).iconTheme.color?.withValues(alpha: 0.3),
              ),
              const SizedBox(height: defaultPadding),
              Text(
                AppLocalizations.of(context)!.favoritesEmpty,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: defaultPadding / 2),
              Text(
                AppLocalizations.of(context)!.addToFavorites,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
      ],
          ),
        ),
    );
  }
}
