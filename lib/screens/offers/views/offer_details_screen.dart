import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/business_offer_service.dart';
import 'package:shop/components/network_image_with_loader.dart';
import 'package:intl/intl.dart';

// Model for tracking page visit duration
class PageVisitModel {
  final String visitorId;
  final DateTime visitedAt;
  final Duration duration;
  final bool converted; // Whether the visitor made a purchase/booking
  final double? conversionAmount; // Amount if converted

  PageVisitModel({
    required this.visitorId,
    required this.visitedAt,
    required this.duration,
    this.converted = false,
    this.conversionAmount,
  });
}

// Model for booking
class OfferBookingModel {
  final String id;
  final String clientName;
  final String clientEmail;
  final String clientPhone;
  final DateTime bookingDate;
  final String status; // pending, confirmed, completed, cancelled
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

class OfferDetailsScreen extends StatefulWidget {
  final BusinessOfferModel offer;

  const OfferDetailsScreen({
    super.key,
    required this.offer,
  });

  @override
  State<OfferDetailsScreen> createState() => _OfferDetailsScreenState();
}

class _OfferDetailsScreenState extends State<OfferDetailsScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  late DateTime _pageEnteredTime;
  List<PageVisitModel> _pageVisits = [];
  List<OfferBookingModel> _bookings = [];
  bool _isLoadingBookings = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _pageEnteredTime = DateTime.now();
    _loadSamplePageVisits();
    _loadBookings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadSamplePageVisits() {
    // Sample data for page visits tracking with conversion data
    final now = DateTime.now();
    _pageVisits = [
      PageVisitModel(
        visitorId: 'visitor_001',
        visitedAt: now.subtract(const Duration(hours: 2)),
        duration: const Duration(minutes: 5, seconds: 30),
        converted: true,
        conversionAmount: 250.0,
      ),
      PageVisitModel(
        visitorId: 'visitor_002',
        visitedAt: now.subtract(const Duration(hours: 1, minutes: 30)),
        duration: const Duration(minutes: 3, seconds: 15),
        converted: false,
      ),
      PageVisitModel(
        visitorId: 'visitor_003',
        visitedAt: now.subtract(const Duration(hours: 1)),
        duration: const Duration(minutes: 8, seconds: 45),
        converted: true,
        conversionAmount: 180.0,
      ),
      PageVisitModel(
        visitorId: 'visitor_004',
        visitedAt: now.subtract(const Duration(minutes: 45)),
        duration: const Duration(minutes: 2, seconds: 20),
        converted: false,
      ),
      PageVisitModel(
        visitorId: 'visitor_005',
        visitedAt: now.subtract(const Duration(minutes: 30)),
        duration: const Duration(minutes: 6, seconds: 10),
        converted: true,
        conversionAmount: 320.0,
      ),
      PageVisitModel(
        visitorId: 'visitor_006',
        visitedAt: now.subtract(const Duration(minutes: 20)),
        duration: const Duration(minutes: 1, seconds: 45),
        converted: false,
      ),
      PageVisitModel(
        visitorId: 'visitor_007',
        visitedAt: now.subtract(const Duration(minutes: 15)),
        duration: const Duration(minutes: 7, seconds: 30),
        converted: true,
        conversionAmount: 200.0,
      ),
    ];
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoadingBookings = true);
    
    // Simulate API call with sample bookings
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
        notes: 'Great service, will return again',
        amount: 250.0,
      ),
      OfferBookingModel(
        id: 'booking_002',
        clientName: 'Maria Garcia',
        clientEmail: 'maria@example.com',
        clientPhone: '+86 138-9876-5432',
        bookingDate: now.subtract(const Duration(days: 1)),
        status: 'confirmed',
        notes: null,
        amount: 180.0,
      ),
      OfferBookingModel(
        id: 'booking_003',
        clientName: 'Chen Wei',
        clientEmail: 'chen@example.com',
        clientPhone: '+86 139-1111-2222',
        bookingDate: now.subtract(const Duration(hours: 6)),
        status: 'pending',
        notes: 'First time customer',
        amount: 320.0,
      ),
      OfferBookingModel(
        id: 'booking_004',
        clientName: 'Anna Thompson',
        clientEmail: 'anna@example.com',
        clientPhone: '+86 137-3333-4444',
        bookingDate: now.add(const Duration(days: 2)),
        status: 'confirmed',
        notes: null,
        amount: 200.0,
      ),
    ];
    
    setState(() => _isLoadingBookings = false);
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  Color _getBookingStatusColor(String status) {
    switch (status) {
      case 'completed':
        return successColor;
      case 'confirmed':
        return Theme.of(context).colorScheme.secondary;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return errorColor;
      default:
        return Colors.grey;
    }
  }

  String _getBookingStatusLabel(String status, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (status) {
      case 'completed':
        return l10n.completed;
      case 'confirmed':
        return l10n.confirmed;
      case 'pending':
        return l10n.pending;
      case 'cancelled':
        return l10n.cancelled;
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isExpired = widget.offer.isExpired;
    final dateFormat = DateFormat('MMM dd, yyyy');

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
          l10n.offerDetails,
          style: TextStyle(color: Theme.of(context).textTheme.titleLarge?.color),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).colorScheme.secondary,
          unselectedLabelColor: Theme.of(context).textTheme.bodySmall?.color,
          indicatorColor: Theme.of(context).colorScheme.secondary,
          overlayColor: MaterialStateProperty.all(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          tabs: [
            Tab(text: l10n.details),
            Tab(text: l10n.analytics),
            Tab(text: l10n.bookings),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDetailsTab(context, l10n, isExpired, dateFormat),
          _buildAnalyticsTab(context, l10n),
          _buildBookingsTab(context, l10n),
        ],
      ),
    );
  }

  Widget _buildDetailsTab(BuildContext context, AppLocalizations l10n, bool isExpired, DateFormat dateFormat) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Section
          if (widget.offer.image != null)
            Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[800]
                    : Colors.grey[200],
              ),
              child: Stack(
                children: [
                  Image.network(
                    widget.offer.image!,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 250,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[700]
                          : Colors.grey[300],
                      child: Center(
                        child: Icon(
                          Icons.image,
                          size: 50,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Offer',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isExpired ? errorColor : successColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isExpired ? l10n.expired : l10n.active,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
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
                  widget.offer.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: defaultPadding),

                // Description
                if (widget.offer.description != null) ...[
                  Text(
                    l10n.description,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).textTheme.titleSmall?.color,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.offer.description!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                          height: 1.5,
                        ),
                  ),
                  const SizedBox(height: defaultPadding),
                ],

                // Business Info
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
                      if (widget.offer.businessImage != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(defaultBorderRadious),
                          child: SizedBox(
                            width: 50,
                            height: 50,
                            child: NetworkImageWithLoader(
                              widget.offer.businessImage!,
                              fit: BoxFit.cover,
                            ),
                          ),
                        )
                      else
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey[700]
                                : Colors.grey[300],
                            borderRadius: BorderRadius.circular(defaultBorderRadious),
                          ),
                          child: Icon(
                            Icons.business,
                            size: 30,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                        ),
                      const SizedBox(width: defaultPadding / 2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.offer.businessName,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            if (widget.offer.businessCategory != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                widget.offer.businessCategory!,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).textTheme.bodySmall?.color,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: defaultPadding),

                // Pricing Information
                if (widget.offer.originalPrice != null || widget.offer.offerPrice != null || widget.offer.discountPercent != null) ...[
                  Text(
                    l10n.pricing,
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
                    child: Column(
                      children: [
                        if (widget.offer.originalPrice != null && widget.offer.offerPrice != null) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.originalPrice,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              Text(
                                '${widget.offer.originalPrice!.toStringAsFixed(2)} CNY',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      color: Theme.of(context).textTheme.bodySmall?.color,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.offerPrice,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Text(
                                '${widget.offer.offerPrice!.toStringAsFixed(2)} CNY',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor,
                                    ),
                              ),
                            ],
                          ),
                        ] else if (widget.offer.offerPrice != null) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.offerPrice,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Text(
                                '${widget.offer.offerPrice!.toStringAsFixed(2)} CNY',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor,
                                    ),
                              ),
                            ],
                          ),
                        ],
                        if (widget.offer.discountPercent != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.discount,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              Text(
                                '${widget.offer.discountPercent!.toStringAsFixed(0)}%',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: successColor,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: defaultPadding),
                ],

                // Promo Code
                if (widget.offer.promoCode != null) ...[
                  Text(
                    l10n.promoCode,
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
                      border: Border.all(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[700]!
                            : Colors.grey[300]!,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.offer.promoCode!,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy),
                          onPressed: () {
                            // Copy to clipboard
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: defaultPadding),
                ],

                // Statistics
                Text(
                  l10n.statistics,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(defaultPadding * 1.25),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade300, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.visibility_outlined, color: primaryColor, size: 28),
                            const SizedBox(height: 8),
                            Text(
                              widget.offer.views.toString(),
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                            ),
                            Text(
                              l10n.views,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey.shade600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: defaultPadding / 2),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(defaultPadding * 1.25),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade300, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.touch_app_outlined, color: primaryColor, size: 28),
                            const SizedBox(height: 8),
                            Text(
                              widget.offer.clicks.toString(),
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                            ),
                            Text(
                              l10n.clicks,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey.shade600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: defaultPadding),

                // Dates
                Text(
                  l10n.timeline,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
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
                          Text(
                            l10n.created,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            dateFormat.format(widget.offer.createdAt),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                      if (widget.offer.expiresAt != null) ...[
                        const Divider(height: defaultPadding),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.expirationDate,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              dateFormat.format(widget.offer.expiresAt!),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: isExpired 
                                        ? errorColor 
                                        : Theme.of(context).textTheme.bodyMedium?.color,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.daysLeft,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              '${widget.offer.daysRemaining}',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: widget.offer.daysRemaining <= 3 ? errorColor : successColor,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: defaultPadding),

                // Terms and Conditions
                if (widget.offer.termsAndConditions != null) ...[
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
                          ? Colors.grey[800]
                          : Colors.grey[50],
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                    ),
                    child: Text(
                      widget.offer.termsAndConditions!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                            height: 1.5,
                          ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab(BuildContext context, AppLocalizations l10n) {
    final convertedVisits = _pageVisits.where((v) => v.converted).toList();
    final conversionRate = _pageVisits.isNotEmpty ? (convertedVisits.length / _pageVisits.length * 100) : 0.0;
    final totalRevenue = convertedVisits.fold<double>(0.0, (sum, visit) => sum + (visit.conversionAmount ?? 0.0));
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary stats
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(defaultPadding * 1.25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.timer_outlined, color: primaryColor, size: 28),
                      const SizedBox(height: 8),
                      Text(
                        '${_pageVisits.fold<Duration>(Duration.zero, (sum, visit) => sum + visit.duration).inMinutes}m',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                      ),
                      Text(
                        'Total Time',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: defaultPadding / 2),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(defaultPadding * 1.25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.people_outline, color: primaryColor, size: 28),
                      const SizedBox(height: 8),
                      Text(
                        _pageVisits.length.toString(),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                      ),
                      Text(
                        'Visitors',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: defaultPadding / 2),
          
          // Conversion metrics
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(defaultPadding * 1.25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.trending_up, color: primaryColor, size: 28),
                      const SizedBox(height: 8),
                      Text(
                        '${conversionRate.toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                      ),
                      Text(
                        'Conversion',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: defaultPadding / 2),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(defaultPadding * 1.25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.payments_outlined, color: primaryColor, size: 28),
                      const SizedBox(height: 8),
                      Text(
                        '¥${totalRevenue.toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                              fontSize: 20,
                            ),
                      ),
                      Text(
                        'Revenue',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: defaultPadding * 1.5),

          // Average time spent
          Text(
            'Average Time Spent',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(defaultPadding * 1.25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.access_time, color: primaryColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  _pageVisits.isNotEmpty
                      ? _formatDuration(
                          Duration(
                            seconds: _pageVisits.fold<int>(0, (sum, visit) => sum + visit.duration.inSeconds) ~/ _pageVisits.length,
                          ),
                        )
                      : '0:00',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: defaultPadding * 1.5),

          // Page visits list
          Text(
            'Visitor Details',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
          ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _pageVisits.length,
            itemBuilder: (context, index) {
              final visit = _pageVisits[index];
              return Container(
                margin: const EdgeInsets.only(bottom: defaultPadding / 2),
                padding: const EdgeInsets.all(defaultPadding * 1.25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: visit.converted ? successColor : Colors.grey.shade300,
                    width: visit.converted ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                visit.visitorId,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                              ),
                              if (visit.converted) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: successColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: successColor.withOpacity(0.3), width: 1),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        size: 14,
                                        color: successColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Purchased',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: successColor,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 11,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            DateFormat('MMM dd, HH:mm').format(visit.visitedAt),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                          ),
                          if (visit.converted && visit.conversionAmount != null) ...[
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(Icons.payments_outlined, size: 14, color: successColor),
                                const SizedBox(width: 4),
                                Text(
                                  '¥${visit.conversionAmount!.toStringAsFixed(2)}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: successColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: primaryColor.withOpacity(0.3), width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.timer_outlined, size: 14, color: primaryColor),
                              const SizedBox(width: 4),
                              Text(
                                _formatDuration(visit.duration),
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor,
                                      fontSize: 14,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        if (!visit.converted) ...[
                          const SizedBox(height: 6),
                          Text(
                            'No purchase',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey.shade500,
                                  fontSize: 11,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsTab(BuildContext context, AppLocalizations l10n) {
    if (_isLoadingBookings) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: defaultPadding),
            Text(
              'No bookings yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Booking stats
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(defaultPadding),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.schedule, color: Colors.orange[700], size: 28),
                      const SizedBox(height: 8),
                      Text(
                        _bookings.where((b) => b.status == 'pending').length.toString(),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange[700],
                            ),
                      ),
                      Text(
                        'Pending',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.orange[700],
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: defaultPadding / 2),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(defaultPadding),
                  decoration: BoxDecoration(
                    color: Colors.teal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.check_circle, color: Colors.teal[700], size: 28),
                      const SizedBox(height: 8),
                      Text(
                        _bookings.where((b) => b.status == 'completed').length.toString(),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.teal[700],
                            ),
                      ),
                      Text(
                        'Completed',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.teal[700],
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: defaultPadding * 1.5),

          // Bookings list
          Text(
            'All Bookings',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _bookings.length,
            itemBuilder: (context, index) {
              final booking = _bookings[index];
              return Container(
                margin: const EdgeInsets.only(bottom: defaultPadding / 2),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _getBookingStatusColor(booking.status),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[900]
                      : Colors.white,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              booking.clientName,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: defaultPadding / 2,
                              vertical: defaultPadding / 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getBookingStatusColor(booking.status).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _getBookingStatusLabel(booking.status, context),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: _getBookingStatusColor(booking.status),
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      Text(
                        booking.clientEmail,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
                            ),
                      ),
                      Text(
                        booking.clientPhone,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
                            ),
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('MMM dd, yyyy HH:mm').format(booking.bookingDate),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (booking.amount != null)
                            Text(
                              '${booking.amount!.toStringAsFixed(2)} CNY',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                            ),
                        ],
                      ),
                      if (booking.notes != null) ...[
                        const SizedBox(height: defaultPadding / 2),
                        Text(
                          'Note: ${booking.notes}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
                              ),
                        ),
                      ],
                      const SizedBox(height: defaultPadding / 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (booking.status == 'pending')
                            ElevatedButton(
                              onPressed: () {
                                // Update booking status to confirmed
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Booking confirmed for ${booking.clientName}'),
                                    backgroundColor: successColor,
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: defaultPadding,
                                  vertical: defaultPadding / 2,
                                ),
                              ),
                              child: const Text('Confirm', style: TextStyle(color: Colors.white)),
                            ),
                          if (booking.status != 'cancelled') ...[
                            const SizedBox(width: defaultPadding / 2),
                            OutlinedButton(
                              onPressed: () {
                                // Cancel booking
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Booking cancelled for ${booking.clientName}'),
                                    backgroundColor: errorColor,
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: errorColor,
                              ),
                              child: const Text('Cancel'),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
