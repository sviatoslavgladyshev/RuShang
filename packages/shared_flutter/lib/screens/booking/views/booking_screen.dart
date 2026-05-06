import 'package:flutter/material.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:intl/intl.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/coupon_service.dart';
import 'package:expandly/services/backend_api_service.dart';
import 'package:expandly/services/availability_service.dart';
import 'package:expandly/services/business_service_catalog_service.dart';
import 'package:expandly/services/service_request_service.dart';
import 'package:expandly/services/auth_service.dart';
import 'package:expandly/services/user_service.dart';
import 'package:expandly/components/custom_date_picker.dart';
import 'package:expandly/components/custom_ui.dart';

import '../../../constants.dart';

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
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _couponCodeController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _partySize = 2;
  List<BusinessServiceCatalogModel> _services = [];
  BusinessServiceCatalogModel? _selectedService;
  List<AvailableBookingSlotModel> _availableSlots = [];
  AvailableBookingSlotModel? _selectedSlot;
  List<CouponModel> _availableCoupons = [];
  BookingQuoteModel? _pricingQuote;
  CouponModel? _validatedCoupon;
  String? _servicesError;
  String? _quoteError;
  String? _couponError;
  bool _isLoadingServices = false;
  bool _isLoadingSlots = false;
  bool _isLoadingQuote = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    _couponCodeController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBookingContext();
    });
  }

  Future<void> _loadBookingContext() async {
    setState(() {
      _isLoadingServices = true;
      _servicesError = null;
    });
    try {
      final services = await BusinessServiceCatalogService.getBusinessServices(
        widget.businessId,
      );
      final selected = services.firstWhere(
        (item) => item.id == widget.initialServiceId,
        orElse: () => services.isNotEmpty
            ? services.first
            : const BusinessServiceCatalogModel(
                id: '',
                businessId: '',
                name: '',
                price: 0,
                currency: 'CNY',
                pricingModel: 'per_booking',
              ),
      );
      if (!mounted) return;
      setState(() {
        _services = services;
        _selectedService = selected.id.isEmpty ? null : selected;
        _selectedDate ??= DateTime.now();
        _isLoadingServices = false;
      });
      await _loadAvailableSlots();
      await _loadAvailableCoupons();
      await _refreshQuote();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingServices = false;
        _servicesError = 'Unable to load bookable services right now.';
      });
    }
  }

  Future<void> _loadAvailableSlots() async {
    final service = _selectedService;
    final date = _selectedDate;
    if (service == null || date == null) {
      setState(() {
        _availableSlots = [];
        _selectedSlot = null;
        _selectedTime = null;
      });
      return;
    }

    setState(() {
      _isLoadingSlots = true;
      _availableSlots = [];
      _selectedSlot = null;
      _selectedTime = null;
    });
    try {
      final slots = await AvailabilityService.getAvailableBookingSlots(
        businessId: widget.businessId,
        serviceId: service.id,
        date: date,
      );
      if (!mounted) return;
      setState(() {
        _availableSlots = slots;
        _isLoadingSlots = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoadingSlots = false);
      AppToast.show(context, message: 'Unable to load available times.');
    }
  }

  String _formatCurrency(double value, String currency) {
    final formatted =
        value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 2);
    return '$formatted $currency';
  }

  String _friendlyCouponError(Object error) {
    if (error is BackendApiException) {
      switch (error.code) {
        case 'coupon-not-found':
          return 'Invalid code';
        case 'coupon-expired':
          return 'This coupon has expired';
        case 'coupon-inactive':
        case 'coupon-not-active-yet':
          return 'This coupon is not active';
        case 'coupon-limit-reached':
        case 'coupon-user-limit-reached':
          return 'This coupon has reached its usage limit';
        case 'coupon-not-applicable':
          return 'This coupon is not applicable to this booking';
        case 'coupon-minimum-spend':
          return 'Minimum spend not met for this coupon';
        case 'coupon-minimum-booking':
          return 'This coupon requires a larger party size';
        case 'coupon-first-time-only':
          return 'This coupon is only for first-time customers';
      }
      return error.message;
    }
    return error.toString();
  }

  Future<void> _loadAvailableCoupons() async {
    try {
      final coupons = await CouponService.getBusinessCoupons(widget.businessId);
      if (!mounted) return;
      setState(() => _availableCoupons = coupons);
    } catch (_) {
      // Keep booking usable even when coupon listing fails.
    }
  }

  Future<void> _refreshQuote({
    String? couponCode,
    bool notifyOnCouponFailure = false,
  }) async {
    final service = _selectedService;
    if (service == null) {
      setState(() {
        _pricingQuote = null;
        _quoteError =
            _servicesError ?? 'This business has no bookable services yet.';
        _couponError = null;
        _validatedCoupon = null;
      });
      return;
    }
    setState(() {
      _isLoadingQuote = true;
      _quoteError = null;
      _couponError = null;
    });

    final activeCouponCode = couponCode ?? _validatedCoupon?.code;

    try {
      final quote = await ServiceRequestService.quote(
        businessId: widget.businessId,
        serviceId: service.id,
        partySize: _partySize,
        couponCode: activeCouponCode?.trim().isEmpty == true
            ? null
            : activeCouponCode?.trim(),
      );
      if (!mounted) return;
      setState(() {
        _pricingQuote = quote;
        _validatedCoupon = quote.coupon == null
            ? null
            : CouponModel.fromMap(Map<String, dynamic>.from(quote.coupon!));
      });
    } catch (error) {
      if (!mounted) return;
      if (activeCouponCode != null && activeCouponCode.trim().isNotEmpty) {
        final message = _friendlyCouponError(error);
        setState(() {
          _validatedCoupon = null;
          _couponError = message;
        });
        if (notifyOnCouponFailure) {
          AppToast.show(context, message: message);
        }
        try {
          final fallbackQuote = await ServiceRequestService.quote(
            businessId: widget.businessId,
            serviceId: service.id,
            partySize: _partySize,
          );
          if (!mounted) return;
          setState(() => _pricingQuote = fallbackQuote);
        } catch (_) {
          if (!mounted) return;
          setState(
              () => _quoteError = 'Unable to load live pricing right now.');
        }
      } else {
        setState(() {
          _quoteError = error is BackendApiException
              ? error.message
              : 'Unable to load live pricing right now.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingQuote = false);
      }
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDate == null) {
      AppToast.show(context,
          message: AppLocalizations.of(context)!.pleaseSelectDate);
      return;
    }

    if (_selectedTime == null) {
      AppToast.show(context,
          message: AppLocalizations.of(context)!.pleaseSelectTime);
      return;
    }

    final selectedService = _selectedService;
    if (selectedService == null) {
      AppToast.show(
        context,
        message: 'This business has no bookable services yet.',
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final loggedIn = await AuthService.isLoggedIn();
      if (!loggedIn) {
        AppToast.show(context,
            message: AppLocalizations.of(context)!.pleaseLogin);
        return;
      }

      final enteredCoupon = _couponCodeController.text.trim();
      if (enteredCoupon.isNotEmpty &&
          (_validatedCoupon == null ||
              _validatedCoupon!.code != enteredCoupon)) {
        await _refreshQuote(
          couponCode: enteredCoupon,
          notifyOnCouponFailure: true,
        );
        if (!mounted) return;
        if (_validatedCoupon == null) {
          return;
        }
      }

      // Format date and time
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);
      final timeStr = _selectedSlot?.bookingTime ??
          '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';

      // Get user info for contact
      final userData = await UserService.getUserData();

      final request = await ServiceRequestService.create(
        businessId: widget.businessId,
        serviceId: selectedService.id,
        serviceName: selectedService.name,
        description: _descriptionController.text.trim(),
        preferredDate: dateStr,
        preferredTime: timeStr,
        partySize: _partySize,
        couponId: _validatedCoupon?.id,
        couponCode: _validatedCoupon?.code,
        contactInfo: {
          'email': userData?['email'] as String? ?? '',
          'phone': userData?['phone'] as String? ?? '',
        },
      );

      if (request != null && mounted) {
        AppToast.show(context,
            message: AppLocalizations.of(context)!.bookingRequestSent);
        Navigator.pop(context, true);
      } else {
        throw Exception('Failed to create booking request: No data returned');
      }
    } catch (e) {
      print('Booking error: $e');
      if (mounted) {
        final errorMsg = e.toString();
        final isAuthError = errorMsg.contains('401') ||
            errorMsg.contains(AppLocalizations.of(context)!.unauthorized) ||
            errorMsg.contains(AppLocalizations.of(context)!.authenticationRequired) ||
            errorMsg.contains(AppLocalizations.of(context)!.invalid_token);

        AppToast.show(context,
            message: isAuthError
                ? '${AppLocalizations.of(context)!.pleaseLogin}. ${AppLocalizations.of(context)!.errorOccurred}'
                : '${AppLocalizations.of(context)!.errorOccurred}: ${errorMsg.length > 100 ? "${errorMsg.substring(0, 100)}..." : errorMsg}');
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _validateCoupon() async {
    final code = _couponCodeController.text.trim();
    if (code.isEmpty) {
      setState(() {
        _validatedCoupon = null;
        _couponError = null;
      });
      await _refreshQuote(couponCode: null);
      return;
    }
    await _refreshQuote(couponCode: code, notifyOnCouponFailure: true);
    if (_validatedCoupon != null && mounted) {
      AppToast.show(context,
          message: 'Coupon ${_validatedCoupon!.code} applied');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pricing = _pricingQuote?.pricing;
    final selectedService = _selectedService;
    final hasServices = _services.isNotEmpty;

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(l10n.bookAppointment),
      ),
      useSafeArea: true,
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(defaultPadding),
          children: [
            // Business Info Card
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: Row(
                  children: [
                    if (widget.businessImage != null)
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(defaultBorderRadious),
                        child: Image.network(
                          widget.businessImage!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.business, size: 60),
                        ),
                      )
                    else
                      const Icon(Icons.business, size: 60),
                    const SizedBox(width: defaultPadding),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.businessName,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.bookAppointment,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: defaultPadding * 1.5),

            Text(
              l10n.service,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: defaultPadding / 2),
            if (_isLoadingServices)
              const AppCard(
                child: Padding(
                  padding: EdgeInsets.all(defaultPadding),
                  child: Center(child: AppSpinner()),
                ),
              )
            else if (!hasServices)
              AppCard(
                child: Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Text(
                    _servicesError ??
                        'This business has no bookable services yet.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              )
            else
              Column(
                children: _services.map((service) {
                  final isSelected = selectedService?.id == service.id;
                  final priceLabel = service.isPerPerson
                      ? '${_formatCurrency(service.price, service.currency)} per guest'
                      : _formatCurrency(service.price, service.currency);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: defaultPadding / 2),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                      onTap: () async {
                        setState(() {
                          _selectedService = service;
                          _selectedSlot = null;
                          _selectedTime = null;
                          _validatedCoupon = null;
                          _couponError = null;
                        });
                        await _loadAvailableSlots();
                        await _refreshQuote(
                          couponCode: _couponCodeController.text.trim().isEmpty
                              ? null
                              : _couponCodeController.text.trim(),
                        );
                      },
                      child: AppCard(
                        border: Border.all(
                          color: isSelected
                              ? primaryColor
                              : Colors.grey.withValues(alpha: 0.2),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(defaultPadding),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      service.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    if ((service.description ?? '')
                                        .isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        service.description!,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                    const SizedBox(height: 6),
                                    Text(
                                      '${service.durationMinutes} min · ${service.requiresApproval ? 'approval required' : 'instant confirmation'}',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: defaultPadding),
                              Text(
                                priceLabel,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: defaultPadding * 1.5),

            CustomDatePicker(
              label: l10n.selectDate,
              value: _selectedDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              onChanged: (value) async {
                setState(() => _selectedDate = value);
                await _loadAvailableSlots();
              },
            ),
            const SizedBox(height: defaultPadding * 1.5),

            Text(
              l10n.selectTime,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: defaultPadding / 2),
            _isLoadingSlots
                ? const AppCard(
                    child: Padding(
                      padding: EdgeInsets.all(defaultPadding),
                      child: Center(child: AppSpinner()),
                    ),
                  )
                : _availableSlots.isEmpty
                    ? AppCard(
                        child: Padding(
                          padding: const EdgeInsets.all(defaultPadding),
                          child: Text(
                            selectedService == null
                                ? 'Choose a service to see available slots.'
                                : 'No available slots for this date.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      )
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _availableSlots.map((slot) {
                          final selected =
                              _selectedSlot?.bookingTime == slot.bookingTime;
                          return ChoiceChip(
                            label: Text(slot.bookingTime),
                            selected: selected,
                            onSelected: (_) {
                              final pieces = slot.bookingTime.split(':');
                              setState(() {
                                _selectedSlot = slot;
                                _selectedTime = TimeOfDay(
                                  hour: int.parse(pieces.first),
                                  minute: int.parse(pieces.last),
                                );
                              });
                            },
                          );
                        }).toList(),
                      ),
            const SizedBox(height: defaultPadding * 1.5),

            Text(
              'Party Size',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: defaultPadding / 2),
            Row(
              children: [
                AppIconButton(
                  onPressed: _partySize > 1
                      ? () {
                          setState(() => _partySize -= 1);
                          _refreshQuote(
                            couponCode:
                                _couponCodeController.text.trim().isEmpty
                                    ? null
                                    : _couponCodeController.text.trim(),
                          );
                        }
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      '$_partySize ${_partySize == 1 ? 'guest' : 'guests'}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                AppIconButton(
                  onPressed: _partySize < 20
                      ? () {
                          setState(() => _partySize += 1);
                          _refreshQuote(
                            couponCode:
                                _couponCodeController.text.trim().isEmpty
                                    ? null
                                    : _couponCodeController.text.trim(),
                          );
                        }
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: defaultPadding * 1.5),

            Text(
              'Coupon Code',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: defaultPadding / 2),
            Row(
              children: [
                Expanded(
                  child: AppTextFormField(
                    controller: _couponCodeController,
                    hintText: 'Optional',
                    textCapitalization: TextCapitalization.characters,
                  ),
                ),
                const SizedBox(width: defaultPadding / 2),
                ShadcnGhostButton(
                  onPressed: _validateCoupon,
                  child: const Text('Apply'),
                ),
              ],
            ),
            if (_availableCoupons.isNotEmpty) ...[
              const SizedBox(height: defaultPadding / 2),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableCoupons.take(6).map((coupon) {
                  final isSelected = _validatedCoupon?.id == coupon.id;
                  return ChoiceChip(
                    label: Text(coupon.code),
                    selected: isSelected,
                    onSelected: (_) {
                      _couponCodeController.text = coupon.code;
                      _validateCoupon();
                    },
                  );
                }).toList(),
              ),
            ],
            if (_validatedCoupon != null) ...[
              const SizedBox(height: defaultPadding / 2),
              Text(
                'Applied ${_validatedCoupon!.code}: ${_validatedCoupon!.title}',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
              ),
            ],
            if (_couponError != null) ...[
              const SizedBox(height: defaultPadding / 2),
              Text(
                _couponError!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
              ),
            ],
            const SizedBox(height: defaultPadding * 1.5),

            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(defaultPadding),
                child: _isLoadingQuote
                    ? const Center(child: AppSpinner())
                    : pricing == null
                        ? Text(
                            _quoteError ?? 'Live pricing will appear here.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Price summary',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: defaultPadding),
                              if (selectedService != null) ...[
                                _SummaryRow(
                                  label: 'Service',
                                  value: selectedService.name,
                                ),
                                const SizedBox(height: 8),
                              ],
                              _SummaryRow(
                                label: pricing.pricingModel == 'per_person'
                                    ? 'Unit price x ${pricing.partySize} ${pricing.partySize == 1 ? 'guest' : 'guests'}'
                                    : 'Service price',
                                value: _formatCurrency(
                                  pricing.pricingModel == 'per_person'
                                      ? pricing.baseUnitPrice
                                      : pricing.originalSubtotal,
                                  pricing.currency,
                                ),
                              ),
                              if (pricing.pricingModel == 'per_person') ...[
                                const SizedBox(height: 8),
                                _SummaryRow(
                                  label: 'Subtotal',
                                  value: _formatCurrency(
                                    pricing.originalSubtotal,
                                    pricing.currency,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              _SummaryRow(
                                label: 'Discount',
                                value:
                                    '- ${_formatCurrency(pricing.discountAmount, pricing.currency)}',
                                valueColor: pricing.discountAmount > 0
                                    ? primaryColor
                                    : null,
                              ),
                              const SizedBox(height: 10),
                              const AppDivider(),
                              const SizedBox(height: 10),
                              _SummaryRow(
                                label: 'Total',
                                value: _formatCurrency(
                                  pricing.finalTotal,
                                  pricing.currency,
                                ),
                                emphasize: true,
                              ),
                            ],
                          ),
              ),
            ),
            const SizedBox(height: defaultPadding * 1.5),

            // Description
            Text(
              l10n.description,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: defaultPadding / 2),
            AppTextFormField(
              controller: _descriptionController,
              maxLines: 4,
              hintText: l10n.enterBookingDescription,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.pleaseEnterDescription;
                }
                return null;
              },
            ),
            const SizedBox(height: defaultPadding * 2),

            // Submit Button
            ShadcnPrimaryButton(
              onPressed:
                  _isSubmitting || !hasServices || selectedService == null
                      ? null
                      : _submitBooking,
              child: _isSubmitting
                  ? const AppSpinner(size: 5)
                  : Text(l10n.submitBooking),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final baseStyle = emphasize
        ? Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w700)
        : Theme.of(context).textTheme.bodyMedium;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: baseStyle,
          ),
        ),
        Text(
          value,
          style: baseStyle?.copyWith(color: valueColor),
        ),
      ],
    );
  }
}
