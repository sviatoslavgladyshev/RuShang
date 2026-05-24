import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/wallet_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'components/wallet_balance_card.dart';
import 'components/wallet_history_card.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(l10n.wallet),
      ),
      useSafeArea: true,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
        child: StreamBuilder<WalletSummary>(
          stream: WalletService.watchWalletSummary(),
          builder: (context, walletSnapshot) {
            if (walletSnapshot.hasError) {
              return _WalletMessage(message: l10n.walletLoadFailed);
            }
            if (!walletSnapshot.hasData) {
              return const Center(child: AppSpinner());
            }

            final wallet = walletSnapshot.data!;
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(vertical: defaultPadding),
                  sliver: SliverToBoxAdapter(
                    child: WalletBalanceCard(
                      balance: wallet.balance,
                      currency: wallet.currency,
                      onTapRequestPayment: _showPaymentRequestDialog,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.only(top: defaultPadding / 2),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      l10n.paymentRequests,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                StreamBuilder<List<PaymentRequest>>(
                  stream: WalletService.watchPaymentRequests(),
                  builder: (context, requestsSnapshot) {
                    if (requestsSnapshot.hasError) {
                      return SliverToBoxAdapter(
                        child: _WalletMessage(message: l10n.walletLoadFailed),
                      );
                    }
                    if (!requestsSnapshot.hasData) {
                      return const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(top: defaultPadding),
                          child: Center(child: AppSpinner()),
                        ),
                      );
                    }

                    final requests = requestsSnapshot.data!;
                    if (requests.isEmpty) {
                      return SliverToBoxAdapter(
                        child: _WalletMessage(message: l10n.noPaymentRequests),
                      );
                    }

                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => Padding(
                          padding: const EdgeInsets.only(top: defaultPadding),
                          child: WalletHistoryCard(
                            request: requests[index],
                          ),
                        ),
                        childCount: requests.length,
                      ),
                    );
                  },
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: defaultPadding),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _showPaymentRequestDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    var isSubmitting = false;
    String? errorText;

    await showAppDialog<void>(
      context: context,
      title: l10n.requestPayment,
      contentWidget: StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          Future<void> submit() async {
            final amount = double.tryParse(
              controller.text.trim().replaceAll(',', '.'),
            );
            if (amount == null || amount <= 0) {
              setDialogState(() => errorText = l10n.invalidPaymentAmount);
              return;
            }

            setDialogState(() {
              isSubmitting = true;
              errorText = null;
            });

            try {
              await WalletService.submitPaymentRequest(amount: amount);
              if (!mounted || !dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              await showAppDialog<void>(
                context: context,
                content: l10n.paymentRequestSubmitted,
                actions: [
                  AppDialogAction(
                    label: l10n.ok,
                    isPrimary: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              );
            } catch (_) {
              if (!mounted) return;
              setDialogState(() {
                isSubmitting = false;
                errorText = l10n.paymentRequestFailed;
              });
            }
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.paymentRequestAmount,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: defaultPadding / 2),
              AppTextField(
                controller: controller,
                hintText: l10n.paymentRequestAmountHint,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9\.,]')),
                ],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => isSubmitting ? null : submit(),
              ),
              if (errorText != null) ...[
                const SizedBox(height: defaultPadding / 2),
                Text(
                  errorText!,
                  style: const TextStyle(
                    color: errorColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: defaultPadding),
              Row(
                children: [
                  Expanded(
                    child: ShadcnGhostButton(
                      onPressed: isSubmitting
                          ? null
                          : () => Navigator.of(dialogContext).pop(),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: defaultPadding / 2),
                  Expanded(
                    child: ShadcnPrimaryButton(
                      onPressed: isSubmitting ? null : submit,
                      loading: isSubmitting,
                      child: Text(l10n.submitPaymentRequest),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    controller.dispose();
  }
}

class _WalletMessage extends StatelessWidget {
  const _WalletMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: defaultPadding * 2),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: blackColor60,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
