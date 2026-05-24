import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/route/custom_page_route.dart';
import 'package:expandly/services/backend_api_service.dart';
import 'package:expandly/services/service_request_service.dart';

import 'booking_details_screen.dart';

class BookingCheckInScannerScreen extends StatefulWidget {
  const BookingCheckInScannerScreen({super.key});

  @override
  State<BookingCheckInScannerScreen> createState() =>
      _BookingCheckInScannerScreenState();
}

class _BookingCheckInScannerScreenState
    extends State<BookingCheckInScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  BookingCheckInResolutionModel? _resolution;
  BookingCheckInPayload? _payload;
  String? _errorMessage;
  bool _isResolving = false;
  bool _isConfirming = false;
  bool _scanLocked = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleDetection(BarcodeCapture capture) async {
    if (_scanLocked || _isResolving || _isConfirming) return;
    final rawValue = capture.barcodes.first.rawValue?.trim();
    if (rawValue == null || rawValue.isEmpty) return;

    setState(() {
      _scanLocked = true;
      _isResolving = true;
      _errorMessage = null;
    });
    await _controller.stop();

    try {
      final payload = BookingCheckInPayload.fromJsonString(rawValue);
      final resolution = await ServiceRequestService.resolveCheckIn(
        bookingId: payload.bookingId,
        token: payload.token,
      );
      if (!mounted) return;
      setState(() {
        _payload = payload;
        _resolution = resolution;
      });
    } on FormatException {
      if (!mounted) return;
      AppToast.show(
        context,
        message: AppLocalizations.of(context)!.invalidQrCodeMessage,
      );
      await _restartScanner();
    } catch (error) {
      if (!mounted) return;
      final message = error is BackendApiException
          ? error.message
          : 'Unable to verify this booking QR code.';
      setState(() {
        _errorMessage = message;
        _resolution = null;
        _payload = null;
      });
    } finally {
      if (mounted) {
        setState(() => _isResolving = false);
      }
    }
  }

  Future<void> _restartScanner() async {
    setState(() {
      _scanLocked = false;
      _errorMessage = null;
      _resolution = null;
      _payload = null;
    });
    await _controller.start();
  }

  Future<void> _confirmCheckIn() async {
    final payload = _payload;
    final resolution = _resolution;
    if (payload == null || resolution == null) return;

    setState(() => _isConfirming = true);
    try {
      final updated = await ServiceRequestService.confirmCheckIn(
        bookingId: payload.bookingId,
        token: payload.token,
      );
      if (!mounted) return;
      setState(() {
        _resolution = BookingCheckInResolutionModel(
          booking: updated,
          eligible: false,
          code: 'booking-already-checked-in',
          message: AppLocalizations.of(context)!.bookingCheckedInSuccess,
        );
      });
      AppToast.show(context, message: AppLocalizations.of(context)!.bookingCheckedInSuccess);
    } catch (error) {
      if (!mounted) return;
      AppToast.show(
        context,
        message: error is BackendApiException
            ? error.message
            : 'Unable to confirm check-in.',
      );
    } finally {
      if (mounted) {
        setState(() => _isConfirming = false);
      }
    }
  }

  String _formatPrice(ServiceRequestModel booking) {
    final value = booking.totalPrice;
    final hasDecimals = value.truncateToDouble() != value;
    return '${value.toStringAsFixed(hasDecimals ? 2 : 0)} ${booking.currency}';
  }

  @override
  Widget build(BuildContext context) {
    final resolution = _resolution;

    return AppScaffold(
      appBar: const AppTopBar(
        showBackButton: true,
        title: Text('Scan booking QR'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: resolution == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Point the camera at a customer booking QR code.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: defaultPadding),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                      child: Stack(
                        children: [
                          MobileScanner(
                            controller: _controller,
                            onDetect: _handleDetection,
                          ),
                          if (_isResolving)
                            Container(
                              color: Colors.black.withValues(alpha: 0.45),
                              child: const Center(child: AppSpinner()),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: defaultPadding),
                    AppCard(
                      child: Padding(
                        padding: const EdgeInsets.all(defaultPadding),
                        child: Text(
                          _errorMessage!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ),
                    const SizedBox(height: defaultPadding),
                    SizedBox(
                      width: double.infinity,
                      child: ShadcnGhostButton(
                        onPressed: _restartScanner,
                        child: const Text('Try another scan'),
                      ),
                    ),
                  ],
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resolution.eligible
                        ? 'Booking found and ready for check-in.'
                        : resolution.message,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: defaultPadding),
                  AppCard(
                    child: Padding(
                      padding: const EdgeInsets.all(defaultPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            resolution.booking.userName,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            resolution.booking.serviceName,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${resolution.booking.scheduledDate ?? resolution.booking.preferredDate ?? '- -'} · ${resolution.booking.scheduledTime ?? resolution.booking.preferredTime ?? '--:--'}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Party size: ${resolution.booking.partySize}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Total: ${_formatPrice(resolution.booking)}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: defaultPadding),
                  SizedBox(
                    width: double.infinity,
                    child: ShadcnPrimaryButton(
                      onPressed: resolution.eligible && !_isConfirming
                          ? _confirmCheckIn
                          : null,
                      loading: _isConfirming,
                      child: const Text('Confirm check-in'),
                    ),
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  SizedBox(
                    width: double.infinity,
                    child: ShadcnGhostButton(
                      onPressed: () async {
                        final updated = await Navigator.push(
                          context,
                          createCustomPageRoute(
                            child: BookingDetailsScreen(
                              request: resolution.booking,
                            ),
                          ),
                        );
                        if (!context.mounted) return;
                        if (updated == true) {
                          Navigator.pop(context, true);
                        }
                      },
                      child: const Text('Open booking details'),
                    ),
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  SizedBox(
                    width: double.infinity,
                    child: ShadcnGhostButton(
                      onPressed: _isConfirming ? null : _restartScanner,
                      child: const Text('Scan another code'),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
