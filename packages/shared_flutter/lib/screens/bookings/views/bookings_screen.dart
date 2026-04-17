import 'package:flutter/material.dart';
import 'package:expandly/route/custom_page_route.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/service_request_service.dart';
import 'package:intl/intl.dart';
import 'package:expandly/utils/account_type_manager.dart';
import 'package:expandly/core/text_styles.dart';
import 'booking_details_screen.dart';
import 'booking_check_in_scanner_screen.dart';
import 'package:expandly/components/metric_calendar.dart';
import 'package:expandly/components/custom_ui.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.label,
    required this.sublabel,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String sublabel;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.black : Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? Colors.white
                    : Theme.of(context).textTheme.bodyLarge?.color,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              sublabel,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected ? Colors.white70 : Colors.grey[600],
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingsScreenState extends State<BookingsScreen> {
  List<ServiceRequestModel> _allRequests = [];
  List<ServiceRequestModel> _visibleRequests = [];
  List<ServiceRequestModel> _filteredBySearchDate = [];
  bool _isLoading = true;
  String? _selectedStatus;
  DateTime? _selectedDate;
  final TextEditingController _searchController = TextEditingController();

  final List<String?> _statusOrder = [
    null,
    'pending',
    'accepted',
    'completed',
    'cancelled',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _searchController.addListener(_filterRequests);
    _loadRequests();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    try {
      List<ServiceRequestModel> requests;
      if (AccountTypeManager.isBusiness()) {
        requests = await ServiceRequestService.getBusinessRequests(
          status: _selectedStatus,
        );
      } else {
        requests = await ServiceRequestService.getUserRequests(
          status: _selectedStatus,
        );
      }

      if (mounted) {
        setState(() {
          _allRequests = requests;
          _isLoading = false;
        });
        _filterRequests();
      }
    } catch (e) {
      print('Error loading requests: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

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

  String _formatMoney(double value, String currency) {
    final hasDecimals = value.truncateToDouble() != value;
    return '${value.toStringAsFixed(hasDecimals ? 2 : 0)} $currency';
  }

  String _getLocaleString(BuildContext context) {
    final locale = Localizations.localeOf(context);
    if (locale.countryCode != null) {
      return '${locale.languageCode}_${locale.countryCode}';
    }
    return locale.languageCode;
  }

  void _filterRequests() {
    final query = _searchController.text.trim().toLowerCase();

    bool matchesStatus(ServiceRequestModel r) {
      if (_selectedStatus == null) {
        return true;
      }
      return r.status.value == _selectedStatus;
    }

    bool matchesDate(ServiceRequestModel r) {
      if (_selectedDate == null) return true;

      DateTime? dateToCheck;
      // Prefer scheduledDate, fallback to preferredDate, then createdAt
      dateToCheck = _parseDate(r.scheduledDate) ??
          _parseDate(r.preferredDate) ??
          r.createdAt;
      return dateToCheck.year == _selectedDate!.year &&
          dateToCheck.month == _selectedDate!.month &&
          dateToCheck.day == _selectedDate!.day;
    }

    setState(() {
      _filteredBySearchDate = _allRequests.where((r) {
        final matchesSearch = query.isEmpty ||
            r.serviceName.toLowerCase().contains(query) ||
            r.businessName.toLowerCase().contains(query) ||
            r.userName.toLowerCase().contains(query) ||
            (r.description?.toLowerCase().contains(query) ?? false);
        return matchesSearch && matchesDate(r);
      }).toList();

      _visibleRequests = _filteredBySearchDate.where(matchesStatus).toList();
    });
  }

  DateTime? _parseDate(String? value) {
    if (value == null || value.isEmpty) return null;
    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }

  List<DateTime> _buildDateRange() {
    final today = DateTime.now();
    const pastDays = 7;
    const futureDays = 14;

    final List<DateTime> dates = [];
    // Start with today
    dates.add(DateTime(today.year, today.month, today.day));
    // Add future days
    for (int i = 1; i <= futureDays; i++) {
      final d = today.add(Duration(days: i));
      dates.add(DateTime(d.year, d.month, d.day));
    }
    // Add past days after, newest past first
    for (int i = 1; i <= pastDays; i++) {
      final d = today.subtract(Duration(days: i));
      dates.add(DateTime(d.year, d.month, d.day));
    }
    return dates;
  }

  String _statusLabel(BuildContext context, String? value) {
    final l10n = AppLocalizations.of(context)!;
    switch (value) {
      case 'pending':
        return l10n.pending;
      case 'accepted':
        return l10n.accepted;
      case 'in_progress':
        return l10n.inProgress;
      case 'completed':
        return l10n.completed;
      case 'rejected':
        return l10n.rejected;
      case 'cancelled':
        return l10n.cancelled;
      default:
        return l10n.all;
    }
  }

  int _statusCount(String? value) {
    if (_filteredBySearchDate.isEmpty) return 0;
    if (value == null) return _filteredBySearchDate.length;
    return _filteredBySearchDate.where((r) => r.status.value == value).length;
  }

  Future<void> _openCalendarPicker(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: l10n.calendar,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (ctx, a1, a2) {
        return Center(
          child: MetricCalendar(
            startDate: _selectedDate,
          ),
        );
      },
      transitionBuilder: (ctx, animation, secondaryAnimation, child) {
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );

    if (result != null) {
      if (result is List<DateTime> && result.isNotEmpty) {
        final picked = result[0];
        setState(() {
          _selectedDate = DateTime(picked.year, picked.month, picked.day);
        });
        _filterRequests();
      } else if (result is DateTime) {
        final picked = result;
        setState(() {
          _selectedDate = DateTime(picked.year, picked.month, picked.day);
        });
        _filterRequests();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeStr = _getLocaleString(context);
    final dateFormat = DateFormat.yMMMMd(localeStr);

    return AppScaffold(
      body: CustomScrollView(
        slivers: [
          // Header using SectionTitle with localized "Bookings" and calendar picker
          SliverToBoxAdapter(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: primaryTabHeaderContentGap),
                SectionTitle(
                  title: l10n.bookings,
                ),
                const SizedBox(height: defaultPadding / 2),
                if (AccountTypeManager.isBusiness())
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: defaultPadding,
                    ),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: AppTextButton(
                        onPressed: () async {
                          final updated = await Navigator.push(
                            context,
                            createCustomPageRoute(
                              child: const BookingCheckInScannerScreen(),
                            ),
                          );
                          if (updated == true) {
                            _loadRequests();
                          }
                        },
                        child: const Text('Scan QR'),
                      ),
                    ),
                  ),
                if (AccountTypeManager.isBusiness())
                  const SizedBox(height: defaultPadding / 2),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: defaultPadding),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                      border: Border.all(
                        color: Colors.grey[300]!,
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: AppTextField(
                      controller: _searchController,
                      hintText: l10n.search,
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? AppIconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              onPressed: () {
                                _searchController.clear();
                                _filterRequests();
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: defaultPadding),
                // Compact date selector: Today, Tomorrow, Calendar
                SizedBox(
                  height: 56,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: defaultPadding),
                    child: Row(
                      children: [
                        // Today - larger
                        Expanded(
                          flex: 3,
                          child: GestureDetector(
                            onTap: () {
                              final now = DateTime.now();
                              final today =
                                  DateTime(now.year, now.month, now.day);
                              final isSelected = _selectedDate != null &&
                                  _selectedDate!.year == today.year &&
                                  _selectedDate!.month == today.month &&
                                  _selectedDate!.day == today.day;
                              setState(() {
                                _selectedDate = isSelected ? null : today;
                              });
                              _filterRequests();
                            },
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: _selectedDate != null &&
                                        _selectedDate!
                                                .difference(DateTime.now())
                                                .inDays ==
                                            0
                                    ? Colors.black
                                    : Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _selectedDate != null &&
                                          _selectedDate!
                                                  .difference(DateTime.now())
                                                  .inDays ==
                                              0
                                      ? Colors.black
                                      : Colors.grey[300]!,
                                  width: 1,
                                ),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.today ?? 'Today',
                                    style: TextStyle(
                                      color: _selectedDate != null &&
                                              _selectedDate!
                                                      .difference(
                                                          DateTime.now())
                                                      .inDays ==
                                                  0
                                          ? Colors.white
                                          : Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.color,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    DateFormat('d MMM', localeStr)
                                        .format(DateTime.now()),
                                    style: TextStyle(
                                      color: _selectedDate != null &&
                                              _selectedDate!
                                                      .difference(
                                                          DateTime.now())
                                                      .inDays ==
                                                  0
                                          ? Colors.white70
                                          : Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Tomorrow - larger
                        Expanded(
                          flex: 3,
                          child: GestureDetector(
                            onTap: () {
                              final now = DateTime.now();
                              final tomorrow =
                                  DateTime(now.year, now.month, now.day)
                                      .add(const Duration(days: 1));
                              final isSelected = _selectedDate != null &&
                                  _selectedDate!.year == tomorrow.year &&
                                  _selectedDate!.month == tomorrow.month &&
                                  _selectedDate!.day == tomorrow.day;
                              setState(() {
                                _selectedDate = isSelected ? null : tomorrow;
                              });
                              _filterRequests();
                            },
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: _selectedDate != null &&
                                        (_selectedDate!
                                                .difference(DateTime.now())
                                                .inDays ==
                                            1)
                                    ? Colors.black
                                    : Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _selectedDate != null &&
                                          (_selectedDate!
                                                  .difference(DateTime.now())
                                                  .inDays ==
                                              1)
                                      ? Colors.black
                                      : Colors.grey[300]!,
                                  width: 1,
                                ),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.tomorrow ?? 'Tomorrow',
                                    style: TextStyle(
                                      color: _selectedDate != null &&
                                              (_selectedDate!
                                                      .difference(
                                                          DateTime.now())
                                                      .inDays ==
                                                  1)
                                          ? Colors.white
                                          : Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.color,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    DateFormat('d MMM', localeStr).format(
                                        DateTime.now()
                                            .add(const Duration(days: 1))),
                                    style: TextStyle(
                                      color: _selectedDate != null &&
                                              (_selectedDate!
                                                      .difference(
                                                          DateTime.now())
                                                      .inDays ==
                                                  1)
                                          ? Colors.white70
                                          : Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Calendar button (smaller)
                        SizedBox(
                          width: 48,
                          child: GestureDetector(
                            onTap: () => _openCalendarPicker(context),
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: Colors.grey[300]!, width: 1),
                              ),
                              child: const Icon(Icons.calendar_today, size: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: defaultPadding),
                // Status carousel
                SizedBox(
                  height: 32,
                  child: ListView.separated(
                    padding:
                        const EdgeInsets.symmetric(horizontal: defaultPadding),
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      final value = _statusOrder[index];
                      final isSelected = _selectedStatus == value;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedStatus = value;
                          });
                          _filterRequests();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.black
                                : Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color:
                                  isSelected ? Colors.black : Colors.grey[300]!,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _statusLabel(context, value),
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.color,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 1),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.3)
                                      : Colors.black.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _statusCount(value).toString(),
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.black,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: defaultPadding / 2),
                    itemCount: _statusOrder.length,
                  ),
                ),
                const SizedBox(height: defaultPadding / 2),
              ],
            ),
          ),

          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: AppSpinner()),
            )
          else if (_visibleRequests.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 64,
                      color: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.color
                          ?.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: defaultPadding),
                    Text(
                      l10n.noBookings,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.color
                                ?.withValues(alpha: 0.6),
                          ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(defaultPadding),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final request = _visibleRequests[index];
                    return AppCard(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: defaultPadding),
                      child: GestureDetector(
                        onTap: () async {
                          final updated = await Navigator.push(
                            context,
                            createCustomPageRoute(
                              child: BookingDetailsScreen(request: request),
                            ),
                          );
                          if (updated == true) {
                            _loadRequests();
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(defaultPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      AccountTypeManager.isBusiness()
                                          ? request.userName
                                          : request.businessName,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(request.status)
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      _getStatusText(context, request.status),
                                      style: TextStyle(
                                        color: _getStatusColor(request.status),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: defaultPadding / 2),
                              Text(
                                request.serviceName,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    _formatMoney(
                                      request.totalPrice,
                                      request.currency,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  if (request.discountAmount > 0) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black
                                            .withValues(alpha: 0.06),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        request.couponCode?.isNotEmpty == true
                                            ? request.couponCode!
                                            : 'Discount applied',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ],
                                  if (request.checkIn.isCheckedIn) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black
                                            .withValues(alpha: 0.06),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        'Checked in',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (request.description != null &&
                                  request.description!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  request.description!,
                                  style: Theme.of(context).textTheme.bodySmall,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              if (request.preferredDate != null &&
                                  request.preferredTime != null) ...[
                                const SizedBox(height: defaultPadding / 2),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today,
                                      size: 16,
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.color,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${request.preferredDate} ${request.preferredTime}',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ],
                              ...[
                                const SizedBox(height: 4),
                                Text(
                                  '${l10n.created}: ${dateFormat.format(request.createdAt!)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.color
                                            ?.withValues(alpha: 0.6),
                                      ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: _visibleRequests.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
