import 'package:flutter/material.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/route/screen_export.dart';

class AddedToCartMessageScreen extends StatelessWidget {
  const AddedToCartMessageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      useSafeArea: true,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
        child: Column(
          children: [
            const Spacer(),
            Image.asset(
              Theme.of(context).brightness == Brightness.light
                  ? "assets/Illustration/success.png"
                  : "assets/Illustration/success_dark.png",
              height: MediaQuery.of(context).size.height * 0.3,
            ),
            const Spacer(flex: 2),
            Text(
              AppLocalizations.of(context)!.addedToCart,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall!
                  .copyWith(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: defaultPadding / 2),
            Text(
              AppLocalizations.of(context)!.clickCheckoutToComplete,
              textAlign: TextAlign.center,
            ),
            const Spacer(flex: 2),
            ShadcnGhostButton(
              onPressed: () {
                Navigator.pushNamed(context, entryPointScreenRoute);
              },
              child: Text(AppLocalizations.of(context)!.continueShopping),
            ),
            const SizedBox(height: defaultPadding),
            ShadcnPrimaryButton(
              onPressed: () {},
              child: Text(AppLocalizations.of(context)!.checkout),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
