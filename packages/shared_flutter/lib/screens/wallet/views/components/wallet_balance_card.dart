import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../constants.dart';

class WalletBalanceCard extends StatelessWidget {
  const WalletBalanceCard({
    super.key,
    required this.balance,
    required this.currency,
    required this.onTapRequestPayment,
  });

  final double balance;
  final String currency;
  final VoidCallback onTapRequestPayment;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final formattedBalance = NumberFormat.simpleCurrency(
      locale: locale,
      name: currency,
    ).format(balance);

    return AspectRatio(
      aspectRatio: 2,
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(defaultPadding),
              decoration: const BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(defaultBorderRadious),
                  topRight: Radius.circular(defaultBorderRadious),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppLocalizations.of(context)!.yourCurrentBalance,
                    style: const TextStyle(
                        color: whileColor80,
                        fontWeight: FontWeight.w500,
                        fontSize: 12),
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Text(
                    formattedBalance,
                    style: const TextStyle(
                      color: whiteColor,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                ],
              ),
            ),
          ),
          ShadcnPrimaryButton(
            onPressed: onTapRequestPayment,
            child: Text(AppLocalizations.of(context)!.requestPayment),
          )
        ],
      ),
    );
  }
}
