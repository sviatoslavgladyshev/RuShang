import 'package:flutter/material.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:intl/intl.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/coupon_service.dart';
import 'package:expandly/services/service_request_service.dart';
import 'package:expandly/services/auth_service.dart';
import 'package:expandly/services/user_service.dart';
import 'package:expandly/components/custom_date_picker.dart';
import 'package:expandly/components/custom_time_picker.dart';
import 'package:expandly/components/custom_ui.dart';

import '../../../constants.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.businessId,
    required this.businessName,
    this.businessImage,
  });

  final String businessId;
  final String businessName;
  final String? businessImage;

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
  CouponModel? _validatedCoupon;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    _couponCodeController.dispose();
    super.dispose();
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

    setState(() => _isSubmitting = true);

    try {
      final loggedIn = await AuthService.isLoggedIn();
      if (!loggedIn) {
        AppToast.show(context,
            message: AppLocalizations.of(context)!.pleaseLogin);
        return;
      }

      // Format date and time
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);
      final timeStr =
          '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';

      // Get user info for contact
      final userData = await UserService.getUserData();

      final request = await ServiceRequestService.create(
        businessId: widget.businessId,
        serviceName: AppLocalizations.of(context)!.visit,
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
            errorMsg.contains('Unauthorized') ||
            errorMsg.contains('Authentication required') ||
            errorMsg.contains('invalid_token');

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
      setState(() => _validatedCoupon = null);
      return;
    }

    try {
      final coupon = await CouponService.validateCoupon(
        businessId: widget.businessId,
        couponCode: code,
        partySize: _partySize,
      );
      if (!mounted) return;
      setState(() => _validatedCoupon = coupon);
      AppToast.show(context, message: 'Coupon ${coupon.code} applied');
    } catch (error) {
      if (!mounted) return;
      setState(() => _validatedCoupon = null);
      AppToast.show(context, message: error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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

            CustomDatePicker(
              label: l10n.selectDate,
              value: _selectedDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              onChanged: (value) => setState(() => _selectedDate = value),
            ),
            const SizedBox(height: defaultPadding * 1.5),

            CustomTimePicker(
              label: l10n.selectTime,
              value: _selectedTime,
              onChanged: (value) => setState(() => _selectedTime = value),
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
                      ? () => setState(() => _partySize -= 1)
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
                      ? () => setState(() => _partySize += 1)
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
              onPressed: _isSubmitting ? null : _submitBooking,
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
