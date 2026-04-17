import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_back_button.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/l10n/app_localizations.dart';

import '../../../constants.dart';

class LocationPermissonStoreAvailabilityScreen extends StatelessWidget {
  const LocationPermissonStoreAvailabilityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      useSafeArea: true,
      body: Column(
        children: [
          const SizedBox(height: defaultPadding),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: defaultPadding / 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(
                  width: 40,
                  child: ShadcnBackButton(),
                ),
                Text(
                  AppLocalizations.of(context)!.storePickupAvailability,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(width: 40),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Form(
                    child: AppTextFormField(
                      hintText: "Find something...",
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(defaultPadding / 2),
                        child: SvgPicture.asset(
                          "assets/icons/Search.svg",
                          height: 24,
                          colorFilter: ColorFilter.mode(
                            Theme.of(context)
                                .inputDecorationTheme
                                .hintStyle!
                                .color!,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: defaultPadding * 1.5),
                      child: Image.asset(
                        Theme.of(context).brightness == Brightness.light
                            ? "assets/Illustration/Illustration-4.png"
                            : "assets/Illustration/Illustration_darkTheme_4.png",
                        height: MediaQuery.of(context).size.height * 0.3,
                      ),
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context)!.locationServicesTurnedOff,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).textTheme.bodyLarge!.color),
                  ),
                  const SizedBox(height: defaultPadding),
                  Text(
                    AppLocalizations.of(context)!.turnOnLocationServices,
                  ),
                  const SizedBox(height: defaultPadding * 1.5),
                  ShadcnPrimaryButton(
                    onPressed: () {},
                    child: Text(AppLocalizations.of(context)!.settings),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
