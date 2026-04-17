import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/service_request_service.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/route/custom_page_route.dart';
import 'package:expandly/screens/bookings/views/bookings_screen.dart';
import 'package:expandly/core/text_styles.dart';
import 'package:intl/intl.dart';

class RecentRequestsSection extends StatelessWidget {
  final List<ServiceRequestModel> requests;
  final String? title;
  final VoidCallback? onViewAll;

  const RecentRequestsSection({
    super.key,
    required this.requests,
    this.title,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sectionTitle = title ?? l10n.myRecentBookings;

    if (requests.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: sectionTitle,
          action: AppTextButton(
            onPressed: onViewAll ??
                () {
                  Navigator.push(
                    context,
                    createCustomPageRoute(child: const BookingsScreen()),
                  );
                },
            child: Text(l10n.viewAll),
          ),
        ),
        const SizedBox(height: defaultPadding / 2),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return _RequestCard(request: request);
            },
          ),
        ),
        const SizedBox(height: defaultPadding),
      ],
    );
  }
}

class _RequestCard extends StatelessWidget {
  final ServiceRequestModel request;

  const _RequestCard({required this.request});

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

  @override
  Widget build(BuildContext context) {
    final localeStr = _getLocaleString(context);
    final dateFormat = DateFormat('MMM d', localeStr);

    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: defaultPadding / 2),
      padding: const EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(defaultBorderRadious),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.businessName,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(request.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getStatusText(context, request.status),
                  style: TextStyle(
                    color: _getStatusColor(request.status),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (request.preferredDate != null && request.preferredTime != null)
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
                const SizedBox(width: 4),
                Text(
                  '${request.preferredDate} ${request.preferredTime}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            )
          else
            Text(
              request.serviceName,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 4),
          Text(
            dateFormat.format(request.createdAt),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.color
                      ?.withValues(alpha: 0.6),
                ),
          ),
        ],
      ),
    );
  }
}
