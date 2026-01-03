import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/service_request_service.dart';
import 'package:intl/intl.dart';
import 'package:shop/utils/account_type_manager.dart';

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
        return Colors.green;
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeStr = _getLocaleString(context);
    final dateFormat = DateFormat.yMMMMEEEEd(localeStr);
    final timeFormat = DateFormat.Hm(localeStr);
    final dateTimeFormat = DateFormat.yMMMMd(localeStr);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bookingDetails),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.status,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(request.status).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              _getStatusText(context, request.status),
                              style: TextStyle(
                                color: _getStatusColor(request.status),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (request.createdAt != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            l10n.created,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dateTimeFormat.format(request.createdAt!),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: defaultPadding),

            // Business/User Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AccountTypeManager.isBusiness() ? l10n.customer : l10n.business,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: defaultPadding / 2),
                    Row(
                      children: [
                        if (AccountTypeManager.isBusiness() && request.userImage != null)
                          CircleAvatar(
                            radius: 24,
                            backgroundImage: NetworkImage(request.userImage!),
                          )
                        else if (!AccountTypeManager.isBusiness() && request.businessImage != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              request.businessImage!,
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                            ),
                          ),
                        const SizedBox(width: defaultPadding / 2),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AccountTypeManager.isBusiness()
                                    ? request.userName
                                    : request.businessName,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              if (AccountTypeManager.isBusiness() && request.userEmail != null)
                                Text(
                                  request.userEmail!,
                                  style: Theme.of(context).textTheme.bodySmall,
                                )
                              else if (!AccountTypeManager.isBusiness() && request.businessName.isNotEmpty)
                                Text(
                                  request.serviceName,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: defaultPadding),

            // Service Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.serviceDetails,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: defaultPadding / 2),
                    _DetailRow(
                      icon: Icons.work_outline,
                      label: l10n.service,
                      value: request.serviceName,
                    ),
                    if (request.preferredDate != null && request.preferredTime != null) ...[
                      const SizedBox(height: defaultPadding / 2),
                      _DetailRow(
                        icon: Icons.calendar_today,
                        label: l10n.selectDate,
                        value: request.preferredDate!,
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      _DetailRow(
                        icon: Icons.access_time,
                        label: l10n.selectTime,
                        value: request.preferredTime!,
                      ),
                    ],
                    if (request.scheduledDate != null && request.scheduledTime != null) ...[
                      const SizedBox(height: defaultPadding / 2),
                      _DetailRow(
                        icon: Icons.event_available,
                        label: l10n.scheduledDate,
                        value: request.scheduledDate!,
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      _DetailRow(
                        icon: Icons.schedule,
                        label: l10n.scheduledTime,
                        value: request.scheduledTime!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: defaultPadding),

            // Description
            if (request.description != null && request.description!.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.description,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      Text(
                        request.description!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: defaultPadding),
            ],

            // Contact Information
            if (AccountTypeManager.isBusiness() && (request.userEmail != null || request.userPhone != null)) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.contactInformation,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      if (request.userEmail != null)
                        _DetailRow(
                          icon: Icons.email_outlined,
                          label: l10n.emailAddress,
                          value: request.userEmail!,
                        ),
                      if (request.userPhone != null && request.userPhone!.isNotEmpty) ...[
                        const SizedBox(height: defaultPadding / 2),
                        _DetailRow(
                          icon: Icons.phone_outlined,
                          label: l10n.phoneNumber,
                          value: request.userPhone!,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: defaultPadding),
            ],

            // Pricing
            if (request.estimatedPrice != null || request.finalPrice != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.pricing,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      if (request.estimatedPrice != null)
                        _DetailRow(
                          icon: Icons.attach_money,
                          label: l10n.estimatedPrice,
                          value: '${request.estimatedPrice} ${request.currency}',
                        ),
                      if (request.finalPrice != null) ...[
                        const SizedBox(height: defaultPadding / 2),
                        _DetailRow(
                          icon: Icons.payments,
                          label: l10n.finalPrice,
                          value: '${request.finalPrice} ${request.currency}',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: defaultPadding),
            ],

            // Business Notes
            if (AccountTypeManager.isBusiness() && request.businessNotes != null && request.businessNotes!.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.businessNotes,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      Text(
                        request.businessNotes!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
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
        Icon(icon, size: 20, color: Theme.of(context).textTheme.bodySmall?.color),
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

