import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_back_button.dart';
import 'package:expandly/l10n/app_localizations.dart';

import '../../../constants.dart';

class ProductReturnsScreen extends StatelessWidget {
  const ProductReturnsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppScaffold(
      useSafeArea: true,
      body: Column(
        children: [
          const SizedBox(height: defaultPadding),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: defaultPadding / 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(
                  width: 40,
                  child: ShadcnBackButton(),
                ),
                Text(
                  l10n.returns,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(width: 40),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(defaultPadding),
            child: Text(
              l10n.returnPolicy,
            ),
          )
        ],
      ),
    );
  }
}
