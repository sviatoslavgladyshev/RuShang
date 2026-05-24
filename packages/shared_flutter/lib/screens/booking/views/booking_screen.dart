import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/business_service_catalog_service.dart';
import 'package:expandly/services/service_request_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.businessId,
    required this.businessName,
    this.businessImage,
    this.initialServiceId,
  });

  final String businessId;
  final String businessName;
  final String? businessImage;
  final String? initialServiceId;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const double _gap = 16;
  static const Color _ink = Color(0xFF16161E);
  static const Color _mutedInk = Color(0xFF737378);
  static const Color _border = Color(0xFFE8E8E9);
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _softSurface = Color(0xFFF8F8F9);
  static const Color _error = Color(0xFFEA5B5B);

  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  List<BusinessServiceCatalogModel> _services = const [];
  BusinessServiceCatalogModel? _selectedService;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  int _partySize = 2;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadServices() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final services = await BusinessServiceCatalogService.getBusinessServices(
        widget.businessId,
      );
      final activeServices =
          services.where((service) => service.isActive).toList();
      BusinessServiceCatalogModel? initialService;
      for (final service in activeServices) {
        if (service.id == widget.initialServiceId) {
          initialService = service;
          break;
        }
      }

      if (!mounted) return;
      setState(() {
        _services = activeServices;
        _selectedService = initialService ??
            (activeServices.isNotEmpty ? activeServices.first : null);
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = AppLocalizations.of(context)!.noBookableServices;
      });
    }
  }

  DateTime? _parseDate(String value) {
    final trimmed = value.trim();
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(trimmed)) return null;
    final parsed = DateTime.tryParse(trimmed);
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  bool _isValidTime(String value) {
    final match = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(
      value.trim(),
    );
    return match != null;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final service = _selectedService;
    final date = _parseDate(_dateController.text);
    final time = _timeController.text.trim();

    if (service == null) {
      setState(() => _errorMessage = l10n.selectService);
      return;
    }
    if (date == null) {
      setState(() => _errorMessage = l10n.enterValidBookingDate);
      return;
    }
    if (!_isValidTime(time)) {
      setState(() => _errorMessage = l10n.enterValidBookingTime);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await ServiceRequestService.create(
        businessId: widget.businessId,
        serviceId: service.id,
        serviceName: service.name,
        description: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        preferredDate: _dateController.text.trim(),
        preferredTime: time,
        partySize: _partySize,
      );

      if (!mounted) return;
      await showAppDialog<void>(
        context: context,
        title: l10n.bookings,
        content: l10n.bookingRequestSent,
        actions: [
          AppDialogAction(
            label: l10n.ok,
            isPrimary: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = l10n.errorOccurred);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _changePartySize(int delta) {
    setState(() {
      _partySize = (_partySize + delta).clamp(1, 99).toInt();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(l10n.bookings),
      ),
      body: _isLoading
          ? const Center(child: AppSpinner())
          : ListView(
              padding: const EdgeInsets.all(_gap),
              children: [
                _BusinessHeader(
                  businessName: widget.businessName,
                  businessImage: widget.businessImage,
                ),
                const SizedBox(height: _gap),
                _SectionLabel(text: l10n.selectService),
                const SizedBox(height: 8),
                if (_services.isEmpty)
                  AppCard(
                    child: Text(
                      l10n.noBookableServices,
                      style: const TextStyle(color: _mutedInk),
                    ),
                  )
                else
                  ..._services.map(
                    (service) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ServiceChoice(
                        service: service,
                        selected: service.id == _selectedService?.id,
                        onTap: () => setState(() {
                          _selectedService = service;
                          _errorMessage = null;
                        }),
                      ),
                    ),
                  ),
                const SizedBox(height: _gap),
                _SectionLabel(text: l10n.dateLabel),
                const SizedBox(height: 8),
                AppTextField(
                  controller: _dateController,
                  hintText: l10n.bookingDateHint,
                  keyboardType: TextInputType.datetime,
                  textInputAction: TextInputAction.next,
                  prefixIcon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedCalendar03,
                    color: _mutedInk,
                    size: 20,
                  ),
                ),
                const SizedBox(height: _gap),
                _SectionLabel(text: l10n.time),
                const SizedBox(height: 8),
                AppTextField(
                  controller: _timeController,
                  hintText: l10n.bookingTimeHint,
                  keyboardType: TextInputType.datetime,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9:]')),
                    LengthLimitingTextInputFormatter(5),
                  ],
                  prefixIcon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedClock01,
                    color: _mutedInk,
                    size: 20,
                  ),
                ),
                const SizedBox(height: _gap),
                _SectionLabel(text: l10n.partySize),
                const SizedBox(height: 8),
                _PartySizeStepper(
                  value: _partySize,
                  label: _partySize == 1 ? l10n.guest : l10n.guests,
                  onDecrease:
                      _partySize <= 1 ? null : () => _changePartySize(-1),
                  onIncrease: () => _changePartySize(1),
                ),
                const SizedBox(height: _gap),
                _SectionLabel(text: l10n.notes),
                const SizedBox(height: 8),
                AppTextField(
                  controller: _notesController,
                  hintText: l10n.bookingNotesHint,
                  minLines: 4,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: _gap),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: _error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: _gap),
                ShadcnPrimaryButton(
                  onPressed: _isSubmitting || _selectedService == null
                      ? null
                      : _submit,
                  loading: _isSubmitting,
                  child: Text(l10n.submitBooking),
                ),
              ],
            ),
    );
  }
}

class _BusinessHeader extends StatelessWidget {
  const _BusinessHeader({
    required this.businessName,
    this.businessImage,
  });

  final String businessName;
  final String? businessImage;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 52,
              height: 52,
              child: businessImage == null || businessImage!.isEmpty
                  ? const ColoredBox(
                      color: _BookingScreenState._softSurface,
                      child: Center(
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedStore03,
                          color: _BookingScreenState._mutedInk,
                          size: 24,
                        ),
                      ),
                    )
                  : Image.network(
                      businessImage!,
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              businessName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _BookingScreenState._ink,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: _BookingScreenState._ink,
        fontWeight: FontWeight.w700,
        fontSize: 14,
      ),
    );
  }
}

class _ServiceChoice extends StatelessWidget {
  const _ServiceChoice({
    required this.service,
    required this.selected,
    required this.onTap,
  });

  final BusinessServiceCatalogModel service;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      color: selected
          ? _BookingScreenState._softSurface
          : _BookingScreenState._surface,
      border: Border.all(
        color:
            selected ? _BookingScreenState._ink : _BookingScreenState._border,
      ),
      boxShadow: const [],
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: const TextStyle(
                    color: _BookingScreenState._ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (service.description?.isNotEmpty == true) ...[
                  const SizedBox(height: 4),
                  Text(
                    service.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _BookingScreenState._mutedInk,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (selected)
            const HugeIcon(
              icon: HugeIcons.strokeRoundedCheckmarkCircle01,
              color: _BookingScreenState._ink,
              size: 22,
            ),
        ],
      ),
    );
  }
}

class _PartySizeStepper extends StatelessWidget {
  const _PartySizeStepper({
    required this.value,
    required this.label,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int value;
  final String label;
  final VoidCallback? onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      boxShadow: const [],
      child: Row(
        children: [
          AppIconButton(
            onPressed: onDecrease,
            icon: const HugeIcon(
              icon: HugeIcons.strokeRoundedMinusSignCircle,
              color: _BookingScreenState._ink,
              size: 26,
            ),
          ),
          Expanded(
            child: Text(
              '$value $label',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _BookingScreenState._ink,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
          AppIconButton(
            onPressed: onIncrease,
            icon: const HugeIcon(
              icon: HugeIcons.strokeRoundedAddCircle,
              color: _BookingScreenState._ink,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}
