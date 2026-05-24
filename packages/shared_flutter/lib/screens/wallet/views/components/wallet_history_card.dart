import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/wallet_service.dart';
import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';

class WalletHistoryCard extends StatelessWidget {
  const WalletHistoryCard({
    super.key,
    required this.request,
  });

  final PaymentRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final amount = NumberFormat.simpleCurrency(
      locale: locale,
      name: request.currency,
    ).format(request.amount);
    final date = request.createdAt == null
        ? null
        : DateFormat.yMMMd(locale).format(request.createdAt!);

    return AppCard(
      borderRadius: defaultBorderRadious,
      boxShadow: const [],
      padding: EdgeInsets.zero,
      child: AppListTile(
        minLeadingWidth: 36,
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _statusColor(request.status).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: HugeIcon(
              icon: _statusIcon(request.status),
              color: _statusColor(request.status),
              size: 20,
            ),
          ),
        ),
        title: Text(amount),
        subtitle: date == null ? null : Text(l10n.requestedOn(date)),
        trailing: Text(
          _statusLabel(l10n, request.status),
          style: TextStyle(
            color: _statusColor(request.status),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, String status) {
    return switch (status) {
      PaymentRequestStatus.approved => l10n.approved,
      PaymentRequestStatus.rejected => l10n.rejected,
      _ => l10n.pending,
    };
  }

  List<List<dynamic>> _statusIcon(String status) {
    return switch (status) {
      PaymentRequestStatus.approved => HugeIcons.strokeRoundedTick02,
      PaymentRequestStatus.rejected => HugeIcons.strokeRoundedCancel01,
      _ => HugeIcons.strokeRoundedClock01,
    };
  }

  Color _statusColor(String status) {
    return switch (status) {
      PaymentRequestStatus.approved => successColor,
      PaymentRequestStatus.rejected => errorColor,
      _ => warningColor,
    };
  }
}
