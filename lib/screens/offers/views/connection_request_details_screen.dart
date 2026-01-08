import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/b2b_offer_service.dart';
import 'package:shop/components/network_image_with_loader.dart';
import 'package:intl/intl.dart';

class ConnectionRequestDetailsScreen extends StatelessWidget {
  final B2BOfferModel request;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  const ConnectionRequestDetailsScreen({
    super.key,
    required this.request,
    this.onAccept,
    this.onReject,
  });

  String _getOfferTypeLabel(String type) {
    switch (type.toLowerCase()) {
      case 'partnership':
        return 'Partnership';
      case 'collaboration':
        return 'Collaboration';
      case 'wholesale':
        return 'Wholesale';
      case 'referral':
        return 'Referral';
      case 'service':
        return 'Service';
      default:
        return 'Other';
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return successColor;
      case 'rejected':
        return errorColor;
      case 'expired':
        return Colors.grey;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');
    final statusColor = _getStatusColor(request.status);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.connectionRequestDetails,
          style: TextStyle(color: Theme.of(context).textTheme.titleLarge?.color),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(defaultPadding),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                border: Border(
                  bottom: BorderSide(
                    color: statusColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      request.status.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: defaultPadding / 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getOfferTypeLabel(request.offerType).toUpperCase(),
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content Section
            Container(
              color: Theme.of(context).cardColor,
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    request.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: defaultPadding),

                  // Sender Business Info
                  Text(
                    l10n.from,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).textTheme.titleSmall?.color,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(defaultPadding),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[800]
                          : Colors.grey[50],
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                    ),
                    child: Row(
                      children: [
                        if (request.senderBusinessImage != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(defaultBorderRadious),
                            child: SizedBox(
                              width: 60,
                              height: 60,
                              child: NetworkImageWithLoader(
                                request.senderBusinessImage!,
                                fit: BoxFit.cover,
                              ),
                            ),
                          )
                        else
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.grey[700]
                                  : Colors.grey[300],
                              borderRadius: BorderRadius.circular(defaultBorderRadious),
                            ),
                            child: Icon(
                              Icons.business,
                              size: 35,
                              color: Theme.of(context).textTheme.bodySmall?.color,
                            ),
                          ),
                        const SizedBox(width: defaultPadding / 2),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                request.senderBusinessName,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${l10n.businessId}: ${request.senderBusinessId}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).textTheme.bodySmall?.color,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: defaultPadding),

                  // Description
                  if (request.description != null) ...[
                    Text(
                      l10n.description,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).textTheme.titleSmall?.color,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      request.description!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                            height: 1.5,
                          ),
                    ),
                    const SizedBox(height: defaultPadding),
                  ],

                  // Terms
                  if (request.terms != null) ...[
                    Text(
                      l10n.termsAndConditions,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).textTheme.titleSmall?.color,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(defaultPadding),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.blue.withOpacity(0.2)
                            : Colors.blue.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(defaultBorderRadious),
                        border: Border.all(
                          color: Colors.blue.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline, size: 20, color: Colors.blue[700]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              request.terms!,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).textTheme.bodyMedium?.color,
                                    height: 1.5,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: defaultPadding),
                  ],

                  // Proposed Value
                  if (request.proposedValue != null) ...[
                    Text(
                      l10n.proposedValue,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).textTheme.titleSmall?.color,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(defaultPadding),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(defaultBorderRadious),
                        border: Border.all(
                          color: primaryColor.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.attach_money, size: 24, color: primaryColor),
                          const SizedBox(width: 8),
                          Text(
                            '${request.proposedValue!.toStringAsFixed(2)} ${request.currency}',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: defaultPadding),
                  ],

                  // Dates Section
                  Text(
                    l10n.timeline,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).textTheme.titleSmall?.color,
                        ),
                  ),
                    const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(defaultPadding),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[800]
                          : Colors.grey[50],
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.access_time, size: 16, color: Theme.of(context).textTheme.bodySmall?.color),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.created,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                            Text(
                              dateFormat.format(request.createdAt),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                        if (request.validUntil != null) ...[
                          const Divider(height: defaultPadding),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.event, size: 16, color: Theme.of(context).textTheme.bodySmall?.color),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.validUntil,
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                              Text(
                                dateFormat.format(request.validUntil!),
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: request.validUntil!.isBefore(DateTime.now())
                                          ? errorColor
                                          : Theme.of(context).textTheme.bodyMedium?.color,
                                    ),
                              ),
                            ],
                          ),
                        ],
                        if (request.respondedAt != null) ...[
                          const Divider(height: defaultPadding),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.check_circle, size: 16, color: Theme.of(context).textTheme.bodySmall?.color),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.respondedAt,
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                              Text(
                                dateFormat.format(request.respondedAt!),
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: defaultPadding),

                  // Response Message
                  if (request.responseMessage != null) ...[
                    Text(
                      l10n.responseMessage,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).textTheme.titleSmall?.color,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(defaultPadding),
                      decoration: BoxDecoration(
                        color: request.status == 'accepted'
                            ? successColor.withOpacity(0.1)
                            : request.status == 'rejected'
                                ? errorColor.withOpacity(0.1)
                                : Theme.of(context).brightness == Brightness.dark
                                    ? Colors.grey[800]
                                    : Colors.grey[50],
                        borderRadius: BorderRadius.circular(defaultBorderRadious),
                        border: Border.all(
                          color: request.status == 'accepted'
                              ? successColor.withOpacity(0.3)
                              : request.status == 'rejected'
                                  ? errorColor.withOpacity(0.3)
                                  : Theme.of(context).brightness == Brightness.dark
                                      ? Colors.grey[700]!
                                      : Colors.grey[300]!,
                        ),
                      ),
                      child: Text(
                        request.responseMessage!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).textTheme.bodyMedium?.color,
                              height: 1.5,
                            ),
                      ),
                    ),
                    const SizedBox(height: defaultPadding),
                  ],

                  // Action Buttons (only show if pending)
                  if (request.status == 'pending' && request.direction == 'incoming') ...[
                    const SizedBox(height: defaultPadding / 2),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: onReject,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: errorColor,
                              side: BorderSide(color: errorColor),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              minimumSize: const Size(0, 48),
                            ),
                            child: Text(l10n.reject ?? 'Reject'),
                          ),
                        ),
                        const SizedBox(width: defaultPadding),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: onAccept,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              minimumSize: const Size(0, 48),
                            ),
                            child: Text(l10n.accept ?? 'Accept'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

