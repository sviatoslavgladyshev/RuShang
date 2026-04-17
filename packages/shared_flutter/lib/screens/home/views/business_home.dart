import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/service_request_service.dart';
import 'package:expandly/services/business_offer_service.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/services/coupon_service.dart';
import 'package:expandly/core/text_styles.dart';
import 'package:expandly/components/stats_card.dart';
import 'package:expandly/route/screen_export.dart';
import 'package:expandly/route/custom_page_route.dart';
import 'components/partnership_suggestions_cards.dart';
import 'components/metric_detail_screen.dart';
import 'package:expandly/entry_point.dart';

class BusinessHomeScreen extends StatelessWidget {
  const BusinessHomeScreen({
    super.key,
    required this.stats,
    required this.businessRequests,
    required this.businessCoupons,
    required this.myOffers,
    required this.partnershipSuggestions,
    required this.onRefresh,
  });

  final Map<String, dynamic>? stats;
  final List<ServiceRequestModel> businessRequests;
  final List<CouponModel> businessCoupons;
  final List<BusinessOfferModel> myOffers;
  final List<BusinessModel> partnershipSuggestions;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rawData = stats?['data'] as Map<dynamic, dynamic>? ?? {};
    final statsData = rawData.cast<String, dynamic>();
    final today = DateTime.now();
    DateTime? parseDate(String value) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return null;
      }
    }

    DateTime? extractDate(ServiceRequestModel r) {
      DateTime? parsed;
      if (r.scheduledDate != null && r.scheduledDate!.isNotEmpty) {
        parsed = parseDate(r.scheduledDate!);
      } else if (r.preferredDate != null && r.preferredDate!.isNotEmpty) {
        parsed = parseDate(r.preferredDate!);
      } else {
        parsed = r.createdAt;
      }
      if (parsed == null) return null;
      return DateTime(parsed.year, parsed.month, parsed.day);
    }

    final pendingTodayRequests = businessRequests.where((r) {
      final date = extractDate(r);
      final isToday = date != null &&
          date.year == today.year &&
          date.month == today.month &&
          date.day == today.day;
      return r.status == ServiceRequestStatus.pending && isToday;
    }).toList();

    return AppScaffold(
      useSafeArea: false,
      body: AppPullToRefresh(
        onRefresh: onRefresh,
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: SizedBox(height: primaryTabHeaderContentGap),
            ),
            // Stats section title
            SliverToBoxAdapter(
              child: SectionTitle(title: l10n.statistics),
            ),
            const SliverToBoxAdapter(
                child: SizedBox(height: defaultPadding / 2)),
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
                action: AppTextButton(
                  onPressed: () {
                    Navigator.pushNamed(
                        context, allPartnershipSuggestionsScreenRoute);
                  },
                  child: Text(l10n.viewAll),
                ),
              ),
            ),
            const SliverToBoxAdapter(
                child: SizedBox(height: defaultPadding / 2)),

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
                    action: AppTextButton(
                      onPressed: () {
                        final entryPointState = EntryPoint.of(context);
                        if (entryPointState != null) {
                          entryPointState.setCurrentIndex(1);
                        } else {
                          Navigator.push(
                            context,
                            createCustomPageRoute(
                                child: const BookingsScreen()),
                          );
                        }
                      },
                      child: Text(l10n.viewAll),
                    ),
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  if (pendingTodayRequests.isNotEmpty)
                    AppCard(
                      color: whiteColor,
                      margin: const EdgeInsets.symmetric(
                          horizontal: defaultPadding),
                      borderRadius: defaultBorderRadious,
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.2),
                        width: 1,
                      ),
                      boxShadow: const [],
                      padding: const EdgeInsets.all(defaultPadding),
                      child: Column(
                        children: pendingTodayRequests.map((request) {
                          final isLast =
                              identical(request, pendingTodayRequests.last);
                          return Padding(
                            padding: EdgeInsets.only(
                                bottom: isLast ? 0 : defaultPadding / 1.5),
                            child: _BookingRow(request: request),
                          );
                        }).toList(),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: defaultPadding),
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

            // Coupons section
            if (businessCoupons.isNotEmpty)
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(
                      title: 'Coupons',
                      action: AppTextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, myOffersScreenRoute);
                        },
                        child: Text(l10n.viewAll),
                      ),
                    ),
                    const SizedBox(height: defaultPadding / 2),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: defaultPadding),
                      child: SizedBox(
                        height: 170,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: businessCoupons.length,
                          itemBuilder: (context, index) {
                            final coupon = businessCoupons[index];
                            return Container(
                              width: 240,
                              margin: const EdgeInsets.only(
                                  right: defaultPadding / 2),
                              child: AppCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      coupon.title,
                                      style: AppTextStyles.cardTitle(context),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      coupon.code,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      coupon.type == 'percentage'
                                          ? '${coupon.value.toStringAsFixed(0)}% off'
                                          : '${coupon.value.toStringAsFixed(0)} off',
                                      style: AppTextStyles.cardSubtitle(context)
                                          .copyWith(
                                        color: primaryColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      coupon.isActive ? 'Active' : 'Inactive',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: coupon.isActive
                                                ? Colors.black
                                                : Colors.grey,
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

            // My offers section
            if (myOffers.isNotEmpty)
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(
                      title: l10n.myOffers,
                      action: AppTextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, myOffersScreenRoute);
                        },
                        child: Text(l10n.viewAll),
                      ),
                    ),
                    const SizedBox(height: defaultPadding / 2),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: defaultPadding),
                      child: SizedBox(
                        height: 200,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: myOffers.length,
                          itemBuilder: (context, index) {
                            final offer = myOffers[index];
                            return Container(
                              width: 280,
                              margin: const EdgeInsets.only(
                                  right: defaultPadding / 2),
                              child: AppCard(
                                padding: EdgeInsets.zero,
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
                                      padding: const EdgeInsets.all(
                                          defaultPadding / 2),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            offer.title,
                                            style: AppTextStyles.cardTitle(
                                                context),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (offer.discountPercent != null)
                                            Text(
                                              '${offer.discountPercent}% ${l10n.off}',
                                              style: AppTextStyles.cardSubtitle(
                                                      context)
                                                  .copyWith(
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
    );
  }

  Widget _buildStatsGrid(BuildContext context, Map<String, dynamic> stats) {
    final l10n = AppLocalizations.of(context)!;
    String fmtConversion(dynamic v) {
      if (v == null) return '0%';
      if (v is num) return '$v%';
      final s = v.toString();
      if (s.contains('%')) return s;
      return '$s%';
    }

    String fmtTime(dynamic v) {
      if (v == null) return '0m';
      if (v is num) return '${v}m';
      return v.toString();
    }

    final conversion = stats['conversionRate'] ??
        stats['conversion'] ??
        stats['conversion_rate'];
    final visitors =
        stats['visitors'] ?? stats['visits'] ?? stats['uniqueVisitors'] ?? 0;
    final avgTime =
        stats['avgSessionTime'] ?? stats['averageTime'] ?? stats['avg_time'];
    final rating = stats['averageRating'] ?? stats['rating'] ?? '0.0';

    return GridView.count(
      primary: false,
      padding: EdgeInsets.zero,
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
              createCustomPageRoute(
                  child: MetricDetailScreen(
                      title: l10n.conversion,
                      value: fmtConversion(conversion),
                      color: statCardPrimaryColor)),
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
              createCustomPageRoute(
                child: MetricDetailScreen(
                  title: l10n.visitors,
                  value: visitors.toString(),
                  color: statCardBlueColor,
                ),
              ),
            );
          },
          child: buildStatCard(
            context,
            l10n.visitors,
            visitors.toString(),
            Icons.group,
            statCardBlueColor,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              createCustomPageRoute(
                  child: MetricDetailScreen(
                      title: l10n.time,
                      value: fmtTime(avgTime),
                      color: statCardOrangeColor)),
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
              createCustomPageRoute(
                child: MetricDetailScreen(
                  title: l10n.rating,
                  value: rating.toString(),
                  color: statCardAmberColor,
                ),
              ),
            );
          },
          child: buildStatCard(
            context,
            l10n.rating,
            rating.toString(),
            Icons.star,
            statCardAmberColor,
          ),
        ),
      ],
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
        return Colors.black;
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
          backgroundImage: request.userImage != null
              ? NetworkImage(request.userImage!)
              : null,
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
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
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
            color: _statusColor(request.status).withValues(alpha: 0.12),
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
