import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:intl/intl.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/business_offer_service.dart';
import 'package:expandly/components/network_image_with_loader.dart';

// -----------------------------------------------------------------------------
// MODELS
// -----------------------------------------------------------------------------

class PageVisitModel {
  final String visitorId;
  final DateTime visitedAt;
  final Duration duration;
  final bool converted;
  final double? conversionAmount;

  PageVisitModel({
    required this.visitorId,
    required this.visitedAt,
    required this.duration,
    this.converted = false,
    this.conversionAmount,
  });
}

class OfferBookingModel {
  final String id;
  final String clientName;
  final String clientEmail;
  final String clientPhone;
  final DateTime bookingDate;
  final String status;
  final String? notes;
  final double? amount;

  OfferBookingModel({
    required this.id,
    required this.clientName,
    required this.clientEmail,
    required this.clientPhone,
    required this.bookingDate,
    required this.status,
    this.notes,
    this.amount,
  });
}

// -----------------------------------------------------------------------------
// MAIN SCREEN
// -----------------------------------------------------------------------------

class OfferDetailsScreen extends StatefulWidget {
  final BusinessOfferModel offer;

  const OfferDetailsScreen({
    super.key,
    required this.offer,
  });

  @override
  State<OfferDetailsScreen> createState() => _OfferDetailsScreenState();
}

class _OfferDetailsScreenState extends State<OfferDetailsScreen> {
  int _selectedTab = 0;
  List<PageVisitModel> _pageVisits = [];
  List<OfferBookingModel> _bookings = [];
  bool _isLoadingBookings = false;

  bool get isDark => Theme.of(context).brightness == Brightness.dark;
  Color get bgPrimary => isDark ? const Color(0xFF09090B) : Colors.white;
  Color get bgSecondary =>
      isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5);
  Color get borderColor =>
      isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
  Color get textMain =>
      isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
  Color get textMuted =>
      isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

  @override
  void initState() {
    super.initState();
    _loadSamplePageVisits();
    _loadBookings();
  }

  void _loadSamplePageVisits() {
    final now = DateTime.now();
    _pageVisits = [
      PageVisitModel(
          visitorId: 'visitor_001',
          visitedAt: now.subtract(const Duration(hours: 2)),
          duration: const Duration(minutes: 5, seconds: 30),
          converted: true,
          conversionAmount: 250.0),
      PageVisitModel(
          visitorId: 'visitor_002',
          visitedAt: now.subtract(const Duration(hours: 1, minutes: 30)),
          duration: const Duration(minutes: 3, seconds: 15),
          converted: false),
    ];
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoadingBookings = true);
    await Future.delayed(const Duration(milliseconds: 500));
    final now = DateTime.now();
    _bookings = [
      OfferBookingModel(
          id: 'booking_001',
          clientName: 'John Smith',
          clientEmail: 'john@example.com',
          clientPhone: '+86 150-1234-5678',
          bookingDate: now.subtract(const Duration(days: 3)),
          status: 'completed',
          notes: 'Great service',
          amount: 250.0),
      OfferBookingModel(
          id: 'booking_002',
          clientName: 'Maria Garcia',
          clientEmail: 'maria@example.com',
          clientPhone: '+86 138-9876-5432',
          bookingDate: now.subtract(const Duration(days: 1)),
          status: 'confirmed',
          amount: 180.0),
    ];
    setState(() => _isLoadingBookings = false);
  }

  void _handleMenuAction(String value) {
    if (value == 'edit') {
      AppToast.show(context, message: "Edit Offer");
    } else if (value == 'delete') {
      AppToast.show(context, message: "Delete Offer");
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      color: bgPrimary,
      child: SafeArea(
        child: AppScaffold(
          backgroundColor: bgPrimary,
          body: Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: borderColor)),
                ),
                child: Row(
                  children: [
                    _ShadcnIconButton(
                      icon: Icons.arrow_back,
                      onTap: () => Navigator.pop(context),
                      isDark: isDark,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.offerDetails,
                        style: TextStyle(
                          color: textMain,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.4,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                    AppPopupMenu<String>(
                      onSelected: _handleMenuAction,
                      icon: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: isDark
                                  ? const Color(0xFF27272A)
                                  : const Color(0xFFE4E4E7)),
                        ),
                        child: Icon(Icons.more_horiz,
                            size: 18,
                            color: isDark
                                ? const Color(0xFFFAFAFA)
                                : const Color(0xFF09090B)),
                      ),
                      items: [
                        AppPopupMenuItem<String>(
                          value: 'edit',
                          icon: Icon(Icons.edit,
                              size: 14,
                              color: isDark
                                  ? const Color(0xFFFAFAFA)
                                  : const Color(0xFF09090B)),
                          child: Text('Edit Offer',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? const Color(0xFFFAFAFA)
                                      : const Color(0xFF09090B))),
                        ),
                        const AppPopupMenuItem<String>(
                          value: 'delete',
                          icon: Icon(Icons.delete_outline,
                              size: 14, color: Colors.red),
                          child: Text('Delete',
                              style:
                                  TextStyle(fontSize: 13, color: Colors.red)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: AppTabBar(
                  tabs: [l10n.details, l10n.analytics, l10n.bookings],
                  selectedIndex: _selectedTab,
                  onTabChanged: (i) => setState(() => _selectedTab = i),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: IndexedStack(
                  index: _selectedTab,
                  children: [
                    _DetailsTab(offer: widget.offer),
                    _AnalyticsTab(pageVisits: _pageVisits),
                    _BookingsTab(
                        bookings: _bookings, isLoading: _isLoadingBookings),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 1: DETAILS (ENHANCED)
// -----------------------------------------------------------------------------

class _DetailsTab extends StatelessWidget {
  final BusinessOfferModel offer;

  const _DetailsTab({required this.offer});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textMain = isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final textMuted =
        isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final bgSecondary =
        isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      offer.image != null
                          ? NetworkImageWithLoader(offer.image!,
                              fit: BoxFit.cover)
                          : Container(
                              color: bgSecondary,
                              child: Icon(Icons.image, color: textMuted)),
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.6)
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: _ShadcnBadge(
                          label: offer.isExpired ? l10n.expired : l10n.active,
                          isDestructive: offer.isExpired,
                          isSuccess: !offer.isExpired,
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              offer.title,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              offer.businessCategory ?? 'Retail',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: isDark ? Colors.black26 : Colors.grey[50],
                  child: Row(
                    children: [
                      _StatItem(
                          icon: Icons.visibility_outlined,
                          value: '${offer.views}',
                          label: l10n.views),
                      const SizedBox(width: 24),
                      _StatItem(
                          icon: Icons.ads_click,
                          value: '${offer.clicks}',
                          label: l10n.clicks),
                      const Spacer(),
                      if (offer.expiresAt != null)
                        Text(
                          'Ends ${DateFormat('MMM dd').format(offer.expiresAt!)}',
                          style: TextStyle(
                              fontSize: 12,
                              color: textMuted,
                              fontWeight: FontWeight.w500),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: bgSecondary.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.offerPrice,
                          style: TextStyle(
                              fontSize: 12,
                              color: textMuted,
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '¥${offer.offerPrice?.toStringAsFixed(0) ?? "0"}',
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: textMain,
                                height: 1.0),
                          ),
                          if (offer.originalPrice != null) ...[
                            const SizedBox(width: 8),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                '¥${offer.originalPrice?.toStringAsFixed(0)}',
                                style: TextStyle(
                                    fontSize: 14,
                                    color: textMuted,
                                    decoration: TextDecoration.lineThrough),
                              ),
                            ),
                          ]
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (offer.discountPercent != null) ...[
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF064E3B)
                        : const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: isDark
                            ? const Color(0xFF065F46)
                            : const Color(0xFF10B981).withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Save",
                          style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFF059669),
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(
                        '${offer.discountPercent?.toStringAsFixed(0)}%',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? const Color(0xFF34D399)
                                : const Color(0xFF059669),
                            height: 1.0),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          const _SectionHeader(title: "About this Offer"),
          Text(
            offer.description ??
                "No detailed description available for this offer.",
            style: TextStyle(
                fontSize: 14,
                color: textMain.withValues(alpha: 0.9),
                height: 1.6),
          ),
          if (offer.promoCode != null) ...[
            const SizedBox(height: 24),
            _SectionHeader(title: l10n.promoCode),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: bgSecondary,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Icon(Icons.qr_code_2, size: 20, color: textMain),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      offer.promoCode!,
                      style: TextStyle(
                        fontFamily: 'Monospace',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: textMain,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  _ShadcnSmallButton(
                    label: 'Copy',
                    isOutline: true,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: bgSecondary,
                    image: offer.businessImage != null
                        ? DecorationImage(
                            image: NetworkImage(offer.businessImage!),
                            fit: BoxFit.cover)
                        : null,
                  ),
                  child: offer.businessImage == null
                      ? Icon(Icons.store, color: textMuted)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.business.toUpperCase(),
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: textMuted),
                      ),
                      const SizedBox(height: 2),
                      Text(offer.businessName,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: textMain)),
                    ],
                  ),
                ),
                _ShadcnSmallButton(
                    label: "Profile", isOutline: true, onTap: () {}),
              ],
            ),
          ),
          if (offer.termsAndConditions != null) ...[
            const SizedBox(height: 32),
            _SectionHeader(title: l10n.termsAndConditions),
            Text(
              offer.termsAndConditions!,
              style: TextStyle(fontSize: 13, color: textMuted, height: 1.5),
            ),
          ],
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem(
      {required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(icon, size: 14, color: isDark ? Colors.white70 : Colors.black54),
        const SizedBox(width: 6),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: isDark ? Colors.white : Colors.black)),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(
                fontSize: 12, color: isDark ? Colors.white54 : Colors.black45)),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 2: ANALYTICS
// -----------------------------------------------------------------------------

class _AnalyticsTab extends StatelessWidget {
  final List<PageVisitModel> pageVisits;

  const _AnalyticsTab({required this.pageVisits});

  @override
  Widget build(BuildContext context) {
    final converted = pageVisits.where((v) => v.converted).length;
    final totalRevenue = pageVisits
        .where((v) => v.converted)
        .fold(0.0, (sum, v) => sum + (v.conversionAmount ?? 0));
    final conversionRate = pageVisits.isEmpty
        ? 0
        : (converted / pageVisits.length * 100).toStringAsFixed(1);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final textMain = isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final textMuted =
        isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            shrinkWrap: true,
            childAspectRatio: 1.5,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _KpiCard(
                  title: 'Total Visitors',
                  value: pageVisits.length.toString(),
                  icon: Icons.people_outline),
              _KpiCard(
                  title: 'Conversion',
                  value: '$conversionRate%',
                  icon: Icons.trending_up),
              _KpiCard(
                  title: 'Total Revenue',
                  value: '¥${totalRevenue.toStringAsFixed(0)}',
                  icon: Icons.attach_money),
              const _KpiCard(
                  title: 'Avg. Time',
                  value: '4m 12s',
                  icon: Icons.timer_outlined),
            ],
          ),
          const SizedBox(height: 32),
          const _SectionHeader(title: 'Recent Activity'),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: pageVisits.length,
              separatorBuilder: (_, __) => AppDivider(color: borderColor),
              itemBuilder: (context, index) {
                final visit = pageVisits[index];
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                            color: visit.converted
                                ? (isDark
                                    ? const Color(0xFF064E3B)
                                    : const Color(0xFFECFDF5))
                                : (isDark
                                    ? const Color(0xFF27272A)
                                    : const Color(0xFFF4F4F5)),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: visit.converted
                                    ? (isDark
                                        ? const Color(0xFF059669)
                                        : Colors.transparent)
                                    : Colors.transparent,
                                width: 1)),
                        child: Icon(
                          visit.converted ? Icons.check : Icons.person_outline,
                          size: 16,
                          color: visit.converted
                              ? (isDark
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFF059669))
                              : textMuted,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              visit.visitorId,
                              style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                  color: textMain),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DateFormat('MMM dd, HH:mm')
                                  .format(visit.visitedAt),
                              style: TextStyle(fontSize: 11, color: textMuted),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (visit.converted)
                            Text(
                              '+ ¥${visit.conversionAmount?.toStringAsFixed(0)}',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: textMain),
                            ),
                          Text(
                            '${visit.duration.inMinutes}m ${visit.duration.inSeconds % 60}s',
                            style: TextStyle(fontSize: 11, color: textMuted),
                          ),
                        ],
                      )
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TAB 3: BOOKINGS
// -----------------------------------------------------------------------------

class _BookingsTab extends StatelessWidget {
  final List<OfferBookingModel> bookings;
  final bool isLoading;

  const _BookingsTab({required this.bookings, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final textMain = isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final textMuted =
        isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
    final bgCard = isDark ? const Color(0xFF09090B) : Colors.white;

    if (isLoading) {
      return const Center(
        child: AppSpinner(),
      );
    }

    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today,
                size: 48, color: textMuted.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text("No bookings yet",
                style:
                    TextStyle(color: textMuted, fontWeight: FontWeight.w500)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(12),
            color: bgCard,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.clientName,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: textMain),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat('MMM dd, yyyy').format(booking.bookingDate),
                        style: TextStyle(fontSize: 12, color: textMuted),
                      ),
                    ],
                  ),
                  _StatusBadge(status: booking.status),
                ],
              ),
              const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: AppDivider()),
              _BookingInfoRow(
                  icon: Icons.email_outlined, text: booking.clientEmail),
              const SizedBox(height: 6),
              _BookingInfoRow(
                  icon: Icons.phone_outlined, text: booking.clientPhone),
              if (booking.notes != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF18181B)
                        : const Color(0xFFF4F4F5),
                    borderRadius: BorderRadius.circular(6),
                    border:
                        Border.all(color: borderColor.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, size: 14, color: textMuted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          booking.notes!,
                          style: TextStyle(
                              fontSize: 12, color: textMuted, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (booking.status != 'cancelled')
                    _ShadcnSmallButton(
                      label: 'Cancel',
                      isDestructive: true,
                      onTap: () {},
                    ),
                  const SizedBox(width: 8),
                  if (booking.status == 'pending')
                    _ShadcnSmallButton(
                      label: 'Confirm',
                      isPrimary: true,
                      onTap: () {},
                    ),
                ],
              )
            ],
          ),
        );
      },
    );
  }
}

class _BookingInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _BookingInfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textMuted =
        isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

    return Row(
      children: [
        Icon(icon, size: 14, color: textMuted),
        const SizedBox(width: 8),
        Text(text, style: TextStyle(fontSize: 13, color: textMuted)),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// SHADCN UI COMPONENT LIBRARY
// -----------------------------------------------------------------------------

class _ShadcnIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isDark;

  const _ShadcnIconButton(
      {required this.icon, required this.onTap, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          color: Colors.transparent,
          border: Border.all(
              color:
                  isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7)),
        ),
        child: Icon(icon,
            size: 18,
            color: isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B)),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B),
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _KpiCard(
      {required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final textMain = isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final textMuted =
        isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
        color: isDark ? Colors.transparent : Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: textMuted)),
              Icon(icon, size: 14, color: textMuted),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textMain,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShadcnBadge extends StatelessWidget {
  final String label;
  final bool isDestructive;
  final bool isSuccess;
  final bool isOutline;

  const _ShadcnBadge({
    required this.label,
    this.isDestructive = false,
    this.isSuccess = false,
    this.isOutline = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg, text, border;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isDestructive) {
      bg = isDark
          ? const Color(0xFF7F1D1D).withValues(alpha: 0.9)
          : const Color(0xFFFEF2F2);
      text = isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626);
      border = Colors.transparent;
    } else if (isSuccess) {
      bg = isDark
          ? const Color(0xFF064E3B).withValues(alpha: 0.9)
          : const Color(0xFFECFDF5);
      text = isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
      border = Colors.transparent;
    } else {
      bg = isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5);
      text = isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
      border = Colors.transparent;
    }

    if (isOutline) {
      border = text.withValues(alpha: 0.3);
      bg = Colors.transparent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style:
            TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: text),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase();
    bool isSuccess = s == 'completed';
    bool isWarning = s == 'pending';
    bool isDestructive = s == 'cancelled';

    Color bg, text;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isSuccess) {
      bg = isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5);
      text = isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
    } else if (isWarning) {
      bg = isDark ? const Color(0xFF451A03) : const Color(0xFFFFFBEB);
      text = isDark ? const Color(0xFFFCD34D) : const Color(0xFFD97706);
    } else if (isDestructive) {
      bg = isDark ? const Color(0xFF450A0A) : const Color(0xFFFEF2F2);
      text = isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626);
    } else {
      bg = isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5);
      text = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: text.withValues(alpha: 0.1)),
      ),
      child: Text(
        status.toUpperCase(),
        style:
            TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: text),
      ),
    );
  }
}

class _ShadcnSmallButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;
  final bool isPrimary;
  final bool isOutline;

  const _ShadcnSmallButton({
    required this.label,
    required this.onTap,
    this.isDestructive = false,
    this.isPrimary = false,
    this.isOutline = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bg = Colors.transparent;
    Color border = Colors.transparent;
    Color text = isDark ? Colors.white : const Color(0xFF09090B);

    if (isPrimary) {
      bg = isDark ? Colors.white : const Color(0xFF09090B);
      text = isDark ? Colors.black : Colors.white;
    } else if (isDestructive) {
      text = Colors.red;
      bg = Colors.red.withValues(alpha: 0.05);
    } else if (isOutline) {
      border = isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
      text = isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: text,
          ),
        ),
      ),
    );
  }
}
