import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.favorites),
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.bookmark_border,
                size: 64,
                color: Theme.of(context).iconTheme.color?.withOpacity(0.3),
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
      ),
    );
  }
}
