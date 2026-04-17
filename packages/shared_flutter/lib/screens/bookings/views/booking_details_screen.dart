import 'package:flutter/material.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/service_request_service.dart';
import 'package:intl/intl.dart';
import 'package:expandly/utils/account_type_manager.dart';
import 'package:qr_flutter/qr_flutter.dart';

class BookingDetailsScreen extends StatelessWidget {
  final ServiceRequestModel request;

  const BookingDetailsScreen({
    super.key,
    required this.request,
  });

  String _getStatusText(BuildContext context, ServiceRequestStatus status) {
    final l10n = AppLocalizations.of(context)!;
    switch (status) {
      case ServiceRequestStatus.pending:
        return l10n.pending;
      case ServiceRequestStatus.accepted:
        return l10n.accepted;
      case ServiceRequestStatus.inProgress:
        return l10n.inProgress;
      case ServiceRequestStatus.completed:
        return l10n.completed;
      case ServiceRequestStatus.rejected:
        return l10n.rejected;
      case ServiceRequestStatus.cancelled:
        return l10n.cancelled;
    }
  }

  Color _getStatusColor(ServiceRequestStatus status) {
    switch (status) {
      case ServiceRequestStatus.pending:
        return Colors.orange;
      case ServiceRequestStatus.accepted:
        return Colors.blue;
      case ServiceRequestStatus.inProgress:
        return Colors.purple;
      case ServiceRequestStatus.completed:
        return Colors.black;
      case ServiceRequestStatus.rejected:
        return Colors.red;
      case ServiceRequestStatus.cancelled:
        return Colors.grey;
    }
  }

  String _getLocaleString(BuildContext context) {
    final locale = Localizations.localeOf(context);
    if (locale.countryCode != null) {
      return '${locale.languageCode}_${locale.countryCode}';
    }
    return locale.languageCode;
  }

  String _formatMoney(double value, String currency) {
    final hasDecimals = value.truncateToDouble() != value;
    return '${value.toStringAsFixed(hasDecimals ? 2 : 0)} $currency';
  }

  bool _canDisplayClientQr() {
    return request.status == ServiceRequestStatus.accepted &&
        request.checkIn.isPending &&
        (request.checkIn.token?.isNotEmpty ?? false);
  }

  String _checkInStatusText() {
    if (request.checkIn.isCheckedIn) {
      return 'Checked in';
    }
    if (request.checkIn.isInvalidated) {
      return 'Check-in unavailable';
    }
    if (request.status == ServiceRequestStatus.accepted) {
      return 'Ready for check-in';
    }
    if (request.status == ServiceRequestStatus.pending) {
      return 'Available after business confirmation';
    }
    if (request.status == ServiceRequestStatus.cancelled) {
      return 'Cancelled bookings cannot be checked in';
    }
    if (request.status == ServiceRequestStatus.rejected) {
      return 'Rejected bookings cannot be checked in';
    }
    if (request.status == ServiceRequestStatus.completed) {
      return 'Completed bookings cannot be checked in';
    }
    return 'Check-in unavailable';
  }

  Future<void> _handleStatusAction(
    BuildContext context, {
    required Future<bool> Function() action,
    required String successMessage,
  }) async {
    try {
      final success = await action();
      if (!context.mounted) return;
      if (success) {
        AppToast.show(context, message: successMessage);
        Navigator.pop(context, true);
      } else {
        AppToast.show(context,
            message: AppLocalizations.of(context)!.errorOccurred);
      }
    } catch (error) {
      if (!context.mounted) return;
      AppToast.show(context, message: error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeStr = _getLocaleString(context);
    final dateTimeFormat = DateFormat.yMMMMd(localeStr);
    final isBusiness = AccountTypeManager.isBusiness();
    final qrPayload = (_canDisplayClientQr() &&
            request.checkIn.token != null &&
            request.checkIn.token!.isNotEmpty)
        ? BookingCheckInPayload(
            type: 'booking_checkin',
            bookingId: request.id,
            token: request.checkIn.token!,
          ).toJsonString()
        : null;

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(l10n.bookingDetails),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color:
                        _getStatusColor(request.status).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _getStatusText(context, request.status),
                    style: TextStyle(
                      color: _getStatusColor(request.status),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(l10n.created,
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      dateTimeFormat.format(request.createdAt!),
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: defaultPadding),
            Row(
              children: [
                const Icon(Icons.event_available, color: primaryColor),
                const SizedBox(width: defaultPadding / 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.selectDate,
                          style: Theme.of(context).textTheme.bodySmall),
                      Text(
                        request.scheduledDate ?? request.preferredDate ?? '- -',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.schedule, color: primaryColor),
                const SizedBox(width: defaultPadding / 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.selectTime,
                          style: Theme.of(context).textTheme.bodySmall),
                      Text(
                        request.scheduledTime ??
                            request.preferredTime ??
                            '--:--',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: defaultPadding),
            const AppDivider(),
            const SizedBox(height: defaultPadding),
            Row(
              children: [
                if (isBusiness && request.userImage != null)
                  CircleAvatar(
                      radius: 28,
                      backgroundImage: NetworkImage(request.userImage!))
                else if (!isBusiness && request.businessImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(request.businessImage!,
                        width: 56, height: 56, fit: BoxFit.cover),
                  )
                else
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.person, color: primaryColor),
                  ),
                const SizedBox(width: defaultPadding),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isBusiness ? request.userName : request.businessName,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      if (isBusiness && request.userEmail != null)
                        Text(request.userEmail!,
                            style: Theme.of(context).textTheme.bodySmall)
                      else if (!isBusiness && request.serviceName.isNotEmpty)
                        Text(request.serviceName,
                            style: Theme.of(context).textTheme.bodySmall),
                      if (isBusiness &&
                          request.userPhone != null &&
                          request.userPhone!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.phone_outlined,
                                size: 16, color: primaryColor),
                            const SizedBox(width: 6),
                            Text(request.userPhone!,
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: defaultPadding),
            const AppDivider(),
            const SizedBox(height: defaultPadding),
            Text(l10n.serviceDetails,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: defaultPadding / 1.5),
            _DetailRow(
                icon: Icons.work_outline,
                label: l10n.service,
                value: request.serviceName),
            const SizedBox(height: defaultPadding / 1.2),
            _DetailRow(
              icon: Icons.group_outlined,
              label: 'Party size',
              value:
                  '${request.partySize} ${request.partySize == 1 ? 'guest' : 'guests'}',
            ),
            if (request.preferredDate != null &&
                request.preferredTime != null) ...[
              const SizedBox(height: defaultPadding / 1.2),
              _DetailRow(
                  icon: Icons.calendar_today,
                  label: l10n.selectDate,
                  value: request.preferredDate!),
              const SizedBox(height: defaultPadding / 1.5),
              _DetailRow(
                  icon: Icons.access_time,
                  label: l10n.selectTime,
                  value: request.preferredTime!),
            ],
            if (request.scheduledDate != null &&
                request.scheduledTime != null) ...[
              const SizedBox(height: defaultPadding / 1.2),
              _DetailRow(
                  icon: Icons.event_available,
                  label: l10n.scheduledDate,
                  value: request.scheduledDate!),
              const SizedBox(height: defaultPadding / 1.5),
              _DetailRow(
                  icon: Icons.schedule,
                  label: l10n.scheduledTime,
                  value: request.scheduledTime!),
            ],
            if (request.couponCode != null &&
                request.couponCode!.isNotEmpty) ...[
              const SizedBox(height: defaultPadding / 1.2),
              _DetailRow(
                icon: Icons.local_offer_outlined,
                label: 'Coupon',
                value: request.couponTitle != null &&
                        request.couponTitle!.trim().isNotEmpty
                    ? '${request.couponCode} · ${request.couponTitle}'
                    : request.couponCode!,
              ),
            ],
            if (request.description != null &&
                request.description!.isNotEmpty) ...[
              const SizedBox(height: defaultPadding),
              const AppDivider(),
              const SizedBox(height: defaultPadding),
              Text(l10n.description,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: defaultPadding / 1.5),
              Text(request.description!,
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
            if (isBusiness &&
                (request.userEmail != null || request.userPhone != null)) ...[
              const SizedBox(height: defaultPadding),
              const AppDivider(),
              const SizedBox(height: defaultPadding),
              Text(l10n.contactInformation,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: defaultPadding / 1.5),
              if (request.userEmail != null)
                _DetailRow(
                    icon: Icons.email_outlined,
                    label: l10n.emailAddress,
                    value: request.userEmail!),
              if (request.userPhone != null &&
                  request.userPhone!.isNotEmpty) ...[
                const SizedBox(height: defaultPadding / 1.5),
                _DetailRow(
                    icon: Icons.phone_outlined,
                    label: l10n.phoneNumber,
                    value: request.userPhone!),
              ],
            ],
            if (request.originalSubtotal > 0 || request.totalPrice > 0) ...[
              const SizedBox(height: defaultPadding),
              const AppDivider(),
              const SizedBox(height: defaultPadding),
              Text(l10n.pricing,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: defaultPadding / 1.5),
              _DetailRow(
                icon: Icons.receipt_long_outlined,
                label: 'Original subtotal',
                value: _formatMoney(request.originalSubtotal, request.currency),
              ),
              const SizedBox(height: defaultPadding / 1.5),
              _DetailRow(
                icon: Icons.discount_outlined,
                label: 'Discount',
                value: _formatMoney(request.discountAmount, request.currency),
              ),
              const SizedBox(height: defaultPadding / 1.5),
              _DetailRow(
                icon: Icons.payments,
                label: l10n.finalPrice,
                value: _formatMoney(request.totalPrice, request.currency),
              ),
            ],
            const SizedBox(height: defaultPadding),
            const AppDivider(),
            const SizedBox(height: defaultPadding),
            Text('Check-in',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: defaultPadding / 1.5),
            _DetailRow(
              icon: Icons.qr_code_2_outlined,
              label: 'Status',
              value: _checkInStatusText(),
            ),
            const SizedBox(height: defaultPadding / 1.5),
            _DetailRow(
              icon: Icons.tag_outlined,
              label: 'Booking ID',
              value: request.id,
            ),
            if (request.checkIn.isCheckedIn &&
                request.checkIn.checkedInAt != null) ...[
              const SizedBox(height: defaultPadding / 1.5),
              _DetailRow(
                icon: Icons.verified_outlined,
                label: 'Checked in at',
                value: DateFormat.yMMMMd(localeStr)
                    .add_Hm()
                    .format(request.checkIn.checkedInAt!),
              ),
            ],
            if (!isBusiness && qrPayload != null) ...[
              const SizedBox(height: defaultPadding),
              AppCard(
                child: Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      QrImageView(
                        data: qrPayload,
                        version: QrVersions.auto,
                        size: 220,
                        backgroundColor: Colors.white,
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      Text(
                        'Present this QR code when you arrive so the business can check you in.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ] else if (!isBusiness) ...[
              const SizedBox(height: defaultPadding / 2),
              Text(
                _checkInStatusText(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (isBusiness &&
                request.businessNotes != null &&
                request.businessNotes!.isNotEmpty) ...[
              const SizedBox(height: defaultPadding),
              const AppDivider(),
              const SizedBox(height: defaultPadding),
              Text(l10n.businessNotes,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: defaultPadding / 1.5),
              Text(request.businessNotes!,
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
            if (isBusiness &&
                request.status == ServiceRequestStatus.pending) ...[
              const SizedBox(height: defaultPadding),
              Row(
                children: [
                  Expanded(
                    child: ShadcnPrimaryButton(
                      onPressed: () => _handleStatusAction(
                        context,
                        action: () => ServiceRequestService.accept(request.id),
                        successMessage: l10n.accepted,
                      ),
                      child: Text(l10n.accepted),
                    ),
                  ),
                  const SizedBox(width: defaultPadding),
                  Expanded(
                    child: ShadcnGhostButton(
                      onPressed: () => _handleStatusAction(
                        context,
                        action: () => ServiceRequestService.reject(request.id),
                        successMessage: l10n.rejected,
                      ),
                      child: Text(l10n.rejected),
                    ),
                  ),
                ],
              ),
            ],
            if (isBusiness &&
                request.status == ServiceRequestStatus.accepted) ...[
              const SizedBox(height: defaultPadding),
              Row(
                children: [
                  Expanded(
                    child: ShadcnPrimaryButton(
                      onPressed: () => _handleStatusAction(
                        context,
                        action: () =>
                            ServiceRequestService.complete(request.id),
                        successMessage: l10n.completed,
                      ),
                      child: Text(l10n.completed),
                    ),
                  ),
                  const SizedBox(width: defaultPadding),
                  Expanded(
                    child: ShadcnGhostButton(
                      onPressed: request.checkIn.isCheckedIn
                          ? null
                          : () => _handleStatusAction(
                                context,
                                action: () =>
                                    ServiceRequestService.cancel(request.id),
                                successMessage: l10n.cancelled,
                              ),
                      child: Text(l10n.cancelled),
                    ),
                  ),
                ],
              ),
            ],
            if (!isBusiness &&
                (request.status == ServiceRequestStatus.pending ||
                    request.status == ServiceRequestStatus.accepted) &&
                !request.checkIn.isCheckedIn) ...[
              const SizedBox(height: defaultPadding),
              SizedBox(
                width: double.infinity,
                child: ShadcnGhostButton(
                  onPressed: () => _handleStatusAction(
                    context,
                    action: () => ServiceRequestService.cancel(request.id),
                    successMessage: l10n.cancelled,
                  ),
                  child: Text(l10n.cancelled),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon,
            size: 20, color: Theme.of(context).textTheme.bodySmall?.color),
        const SizedBox(width: defaultPadding / 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
