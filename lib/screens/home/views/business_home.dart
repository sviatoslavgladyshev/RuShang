import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/service_request_service.dart';
import 'package:shop/services/business_offer_service.dart';
import 'package:shop/models/offer_model.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/core/text_styles.dart';
import 'package:shop/components/stats_card.dart';
import 'package:shop/core/colors.dart';
import 'package:shop/route/screen_export.dart';
import 'components/partnership_suggestions_cards.dart';
import 'components/metric_detail_screen.dart';
import 'package:shop/entry_point.dart';
import 'package:shop/screens/bookings/views/bookings_screen.dart';
import 'components/recent_requests_section.dart';

class BusinessHomeScreen extends StatelessWidget {
  const BusinessHomeScreen({
    super.key,
    required this.stats,
    required this.businessRequests,
    required this.myOffers,
    required this.partnershipSuggestions,
    required this.onRefresh,
  });

  final Map<String, dynamic>? stats;
  final List<ServiceRequestModel> businessRequests;
  final List<BusinessOfferModel> myOffers;
  final List<BusinessModel> partnershipSuggestions;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rawData = stats?['data'] as Map<dynamic, dynamic>? ?? {};
    final statsData = rawData.cast<String, dynamic>();
    final today = DateTime.now();
    DateTime? _parseDate(String value) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return null;
      }
    }
    DateTime? _extractDate(ServiceRequestModel r) {
      DateTime? parsed;
      if (r.scheduledDate != null && r.scheduledDate!.isNotEmpty) {
        parsed = _parseDate(r.scheduledDate!);
      } else if (r.preferredDate != null && r.preferredDate!.isNotEmpty) {
        parsed = _parseDate(r.preferredDate!);
      } else {
        parsed = r.createdAt;
      }
      if (parsed == null) return null;
      return DateTime(parsed.year, parsed.month, parsed.day);
    }

    final pendingTodayRequests = businessRequests.where((r) {
      final date = _extractDate(r);
      final isToday = date != null &&
          date.year == today.year && date.month == today.month && date.day == today.day;
      return r.status == ServiceRequestStatus.pending && isToday;
    }).toList();
    
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: onRefresh,
          child: CustomScrollView(
            slivers: [
              // Add space between header and stats cards
              SliverToBoxAdapter(
                child: SizedBox(height: defaultPadding),
              ),
              // Stats section title
              SliverToBoxAdapter(
                child: SectionTitle(title: l10n.statistics),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: defaultPadding / 2)),
              // Stats cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                  child: _buildStatsGrid(context, statsData),
                ),
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),

              // Recommendation section title
              SliverToBoxAdapter(
                child: SectionTitle(
                  title: l10n.recommendation,
                    action: TextButton(
                      style: TextButton.styleFrom(foregroundColor: Colors.black),
                      onPressed: () {
                        Navigator.pushNamed(context, allPartnershipSuggestionsScreenRoute);
                      },
                      child: Text(l10n.viewAll),
                    ),
                ),
              ),

              // Recommendation cards
              SliverToBoxAdapter(
                child: PartnershipSuggestionsCards(
                  businesses: partnershipSuggestions,
                ),
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),

              // Bookings section (pending today only)
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(
                      title: l10n.bookings,
                        action: TextButton(
                          style: TextButton.styleFrom(foregroundColor: Colors.black),
                          onPressed: () {
                            final entryPointState = EntryPoint.of(context);
                            if (entryPointState != null) {
                              entryPointState.setCurrentIndex(1);
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const BookingsScreen(),
                                ),
                              );
                            }
                          },
                          child: Text(l10n.viewAll),
                        ),
                    ),
                    const SizedBox(height: defaultPadding / 2),
                    if (pendingTodayRequests.isNotEmpty)
                      Card(
                        color: whiteColor,
                        margin: const EdgeInsets.symmetric(horizontal: defaultPadding),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(defaultBorderRadious),
                          side: BorderSide(
                            color: Colors.grey.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        elevation: 0,
                        child: Padding(
                          padding: const EdgeInsets.all(defaultPadding),
                          child: Column(
                            children: pendingTodayRequests.map((request) {
                              final isLast = identical(request, pendingTodayRequests.last);
                              return Padding(
                                padding: EdgeInsets.only(bottom: isLast ? 0 : defaultPadding / 1.5),
                                child: _BookingRow(request: request),
                              );
                            }).toList(),
                          ),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                        child: Text(
                          l10n.noBookings,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    const SizedBox(height: defaultPadding),
                  ],
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),
              
              // My offers section
              if (myOffers.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(
                        title: l10n.myOffers,
                          action: TextButton(
                            style: TextButton.styleFrom(foregroundColor: Colors.black),
                            onPressed: () {
                              Navigator.pushNamed(context, myOffersScreenRoute);
                            },
                            child: Text(l10n.viewAll),
                          ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                        child: SizedBox(
                          height: 200,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: myOffers.length,
                            itemBuilder: (context, index) {
                              final offer = myOffers[index];
                              return Container(
                                width: 280,
                                margin: const EdgeInsets.only(right: defaultPadding / 2),
                                child: Card(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (offer.image != null)
                                        Expanded(
                                          child: Image.network(
                                            offer.image!,
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                          ),
                                        ),
                                      Padding(
                                        padding: const EdgeInsets.all(defaultPadding / 2),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              offer.title,
                                              style: AppTextStyles.cardTitle(context),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            if (offer.discountPercent != null)
                                              Text(
                                                '${offer.discountPercent}% ${l10n.off}',
                                                style: AppTextStyles.cardSubtitle(context).copyWith(
                                                  color: primaryColor,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              
              const SliverToBoxAdapter(child: SizedBox(height: defaultPadding)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, Map<String, dynamic> stats) {
    final l10n = AppLocalizations.of(context)!;
    String fmtConversion(dynamic v) {
      if (v == null) return '0%';
      if (v is num) return '${v}%';
      final s = v.toString();
      if (s.contains('%')) return s;
      return '$s%';
    }

    String fmtTime(dynamic v) {
      if (v == null) return '0m';
      if (v is num) return '${v}m';
      return v.toString();
    }

    final conversion = stats['conversionRate'] ?? stats['conversion'] ?? stats['conversion_rate'];
    final visitors = stats['visitors'] ?? stats['visits'] ?? stats['uniqueVisitors'] ?? 0;
    final avgTime = stats['avgSessionTime'] ?? stats['averageTime'] ?? stats['avg_time'];
    final rating = stats['averageRating'] ?? stats['rating'] ?? '0.0';

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: defaultPadding / 2,
      mainAxisSpacing: defaultPadding / 2,
      childAspectRatio: 2.05,
      children: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MetricDetailScreen(title: l10n.conversion, value: fmtConversion(conversion), color: statCardPrimaryColor),
              ),
            );
          },
          child: buildStatCard(
            context,
            l10n.conversion,
            fmtConversion(conversion),
            Icons.show_chart,
            statCardPrimaryColor,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MetricDetailScreen(title: l10n.visitors, value: '${visitors ?? 0}', color: statCardBlueColor),
              ),
            );
          },
          child: buildStatCard(
            context,
            l10n.visitors,
            '${visitors ?? 0}',
            Icons.group,
            statCardBlueColor,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MetricDetailScreen(title: l10n.time, value: fmtTime(avgTime), color: statCardOrangeColor),
              ),
            );
          },
          child: buildStatCard(
            context,
            l10n.time,
            fmtTime(avgTime),
            Icons.access_time,
            statCardOrangeColor,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MetricDetailScreen(title: l10n.rating, value: '${rating}', color: statCardAmberColor),
              ),
            );
          },
          child: buildStatCard(
            context,
            l10n.rating,
            '${rating}',
            Icons.star,
            statCardAmberColor,
          ),
        ),
      ],
    );
  }

  Widget _buildRequestCard(BuildContext context, ServiceRequestModel request) {
    final l10n = AppLocalizations.of(context)!;
    
    return Card(
      margin: const EdgeInsets.only(bottom: defaultPadding / 2),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: request.userImage != null 
              ? NetworkImage(request.userImage!) 
              : null,
          child: request.userImage == null 
              ? const Icon(Icons.person) 
              : null,
        ),
        title: Text(request.userName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (request.serviceName != null)
              Text(request.serviceName!),
            if (request.description != null)
              Text(
                request.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        trailing: TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.black),
            onPressed: () {
              Navigator.pushNamed(context, ordersScreenRoute);
            },
            child: Text(l10n.viewAll),
          ),
      ),
    );
  }
}

class _BookingRow extends StatelessWidget {
  final ServiceRequestModel request;

  const _BookingRow({required this.request});

  Color _statusColor(ServiceRequestStatus status) {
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundImage: request.userImage != null ? NetworkImage(request.userImage!) : null,
          child: request.userImage == null
              ? const Icon(Icons.person, size: 18)
              : null,
        ),
        const SizedBox(width: defaultPadding / 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                request.userName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                request.serviceName,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: defaultPadding / 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: _statusColor(request.status).withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            l10n.pending,
            style: TextStyle(
              color: _statusColor(request.status),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
