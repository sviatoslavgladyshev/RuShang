import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/service_request_service.dart';
import 'package:expandly/utils/account_type_manager.dart';
import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  static const double _gap = 16;
  static const Color _ink = Color(0xFF16161E);
  static const Color _mutedInk = Color(0xFF737378);
  static const Color _border = Color(0xFFE8E8E9);
  static const Color _softSurface = Color(0xFFF8F8F9);
  static const Color _pending = Color(0xFFFFBE21);
  static const Color _danger = Color(0xFFEA5B5B);

  bool _isLoading = true;
  bool _isUpdating = false;
  String? _errorMessage;
  List<ServiceRequestModel> _bookings = const [];

  bool get _isBusiness => AccountTypeManager.isBusiness();

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final bookings = _isBusiness
          ? await ServiceRequestService.getBusinessRequests()
          : await ServiceRequestService.getUserRequests();
      if (!mounted) return;
      setState(() {
        _bookings = bookings;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _bookings = const [];
        _isLoading = false;
        _errorMessage = AppLocalizations.of(context)!.errorOccurred;
      });
    }
  }

  Future<void> _updateBooking(
    ServiceRequestModel booking,
    ServiceRequestStatus status,
  ) async {
    setState(() {
      _isUpdating = true;
      _errorMessage = null;
    });

    try {
      if (status == ServiceRequestStatus.accepted) {
        await ServiceRequestService.accept(booking.id);
      } else {
        await ServiceRequestService.reject(booking.id);
      }
      await _loadBookings();
      if (!mounted) return;
      setState(
          () => _errorMessage = AppLocalizations.of(context)!.bookingUpdated);
    } catch (_) {
      if (!mounted) return;
      setState(
        () =>
            _errorMessage = AppLocalizations.of(context)!.failedToUpdateBooking,
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  String _statusText(BuildContext context, ServiceRequestStatus status) {
    final l10n = AppLocalizations.of(context)!;
    switch (status) {
      case ServiceRequestStatus.pending:
        return l10n.pending;
      case ServiceRequestStatus.accepted:
        return l10n.confirmed;
      case ServiceRequestStatus.rejected:
        return l10n.rejected;
      case ServiceRequestStatus.inProgress:
        return l10n.inProgress;
      case ServiceRequestStatus.completed:
        return l10n.completed;
      case ServiceRequestStatus.cancelled:
        return l10n.cancelled;
    }
  }

  Color _statusColor(ServiceRequestStatus status) {
    switch (status) {
      case ServiceRequestStatus.pending:
        return _pending;
      case ServiceRequestStatus.accepted:
      case ServiceRequestStatus.completed:
        return _ink;
      case ServiceRequestStatus.rejected:
      case ServiceRequestStatus.cancelled:
        return _danger;
      case ServiceRequestStatus.inProgress:
        return _mutedInk;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      appBar: AppTopBar(
        title: Text(l10n.bookings),
        actions: [
          AppIconButton(
            onPressed: _isLoading ? null : _loadBookings,
            tooltip: l10n.retry,
            icon: const HugeIcon(
              icon: HugeIcons.strokeRoundedRefresh,
              color: _mutedInk,
              size: 22,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: AppSpinner())
          : ListView(
              padding: const EdgeInsets.all(_gap),
              children: [
                if (_errorMessage != null) ...[
                  AppCard(
                    color: _softSurface,
                    boxShadow: const [],
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: _gap),
                ],
                if (_bookings.isEmpty)
                  AppCard(
                    child: Column(
                      children: [
                        const HugeIcon(
                          icon: HugeIcons.strokeRoundedCalendar03,
                          color: _mutedInk,
                          size: 32,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.noBookings,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ..._bookings.map(
                    (booking) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _BookingCard(
                        booking: booking,
                        isBusiness: _isBusiness,
                        statusText: _statusText(context, booking.status),
                        statusColor: _statusColor(booking.status),
                        isUpdating: _isUpdating,
                        onConfirm: () => _updateBooking(
                          booking,
                          ServiceRequestStatus.accepted,
                        ),
                        onReject: () => _updateBooking(
                          booking,
                          ServiceRequestStatus.rejected,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.isBusiness,
    required this.statusText,
    required this.statusColor,
    required this.isUpdating,
    required this.onConfirm,
    required this.onReject,
  });

  final ServiceRequestModel booking;
  final bool isBusiness;
  final String statusText;
  final Color statusColor;
  final bool isUpdating;
  final VoidCallback onConfirm;
  final VoidCallback onReject;

  String _scheduledText(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = booking.scheduledDate ?? booking.preferredDate;
    final time = booking.scheduledTime ?? booking.preferredTime;
    String formattedDate = date ?? '';
    final parsedDate = DateTime.tryParse(date ?? '');
    if (parsedDate != null) {
      formattedDate = DateFormat.yMMMd(locale).format(parsedDate);
    }
    if (formattedDate.isEmpty) return time ?? '';
    if (time == null || time.isEmpty) return formattedDate;
    return '$formattedDate $time';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final personName = isBusiness ? booking.userName : booking.businessName;
    final canAct = isBusiness && booking.status == ServiceRequestStatus.pending;

    return AppCard(
      boxShadow: const [],
      border: Border.all(color: _BookingsScreenState._border),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      personName.isEmpty ? l10n.business : personName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _BookingsScreenState._ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      booking.serviceName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _BookingsScreenState._mutedInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusBadge(
                label: statusText,
                color: statusColor,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _BookingMetaRow(
            icon: HugeIcons.strokeRoundedCalendar03,
            label: _scheduledText(context),
          ),
          const SizedBox(height: 8),
          _BookingMetaRow(
            icon: HugeIcons.strokeRoundedUserGroup,
            label:
                '${booking.partySize} ${booking.partySize == 1 ? l10n.guest : l10n.guests}',
          ),
          if (booking.userNotes?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            _BookingMetaRow(
              icon: HugeIcons.strokeRoundedNotebook,
              label: booking.userNotes!,
            ),
          ],
          if (canAct) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ShadcnGhostButton(
                    onPressed: isUpdating ? null : onReject,
                    borderColor: _BookingsScreenState._danger,
                    textColor: _BookingsScreenState._danger,
                    child: Text(l10n.rejectBooking),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ShadcnPrimaryButton(
                    onPressed: isUpdating ? null : onConfirm,
                    loading: isUpdating,
                    child: Text(l10n.confirmBooking),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.26)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _BookingMetaRow extends StatelessWidget {
  const _BookingMetaRow({
    required this.icon,
    required this.label,
  });

  final List<List<dynamic>> icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HugeIcon(
          icon: icon,
          color: _BookingsScreenState._mutedInk,
          size: 18,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: _BookingsScreenState._mutedInk,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
