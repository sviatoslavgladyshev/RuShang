import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/service_request_service.dart';
import 'package:shop/services/api_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  String _getLocaleString(BuildContext context) {
    final locale = Localizations.localeOf(context);
    if (locale.countryCode != null) {
      return '${locale.languageCode}_${locale.countryCode}';
    }
    return locale.languageCode;
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.pleaseSelectDate)),
      );
      return;
    }

    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.pleaseSelectTime)),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.pleaseLogin)),
        );
        return;
      }

      // Format date and time
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);
      final timeStr = '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';

      // Get user info for contact
      final userResponse = await ApiService.get('/users/me');
      final userData = userResponse['data'] as Map<String, dynamic>?;

      final request = await ServiceRequestService.create(
        businessId: widget.businessId,
        serviceName: AppLocalizations.of(context)!.visit,
        description: _descriptionController.text.trim(),
        preferredDate: dateStr,
        preferredTime: timeStr,
        contactInfo: {
          'email': userData?['email'] as String? ?? user.email ?? '',
          'phone': userData?['phone'] as String? ?? '',
        },
      );

      if (request != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.bookingRequestSent),
            backgroundColor: Colors.green,
          ),
        );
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
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isAuthError 
                ? '${AppLocalizations.of(context)!.pleaseLogin}. ${AppLocalizations.of(context)!.errorOccurred}'
                : '${AppLocalizations.of(context)!.errorOccurred}: ${errorMsg.length > 100 ? errorMsg.substring(0, 100) + "..." : errorMsg}'
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: isAuthError 
              ? SnackBarAction(
                  label: AppLocalizations.of(context)!.login,
                  textColor: Colors.white,
                  onPressed: () {
                    // Could navigate to login screen here if needed
                  },
                )
              : null,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bookAppointment),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(defaultPadding),
            children: [
              // Business Info Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Row(
                    children: [
                      if (widget.businessImage != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(defaultBorderRadious),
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

              // Date Selection
              Text(
                l10n.selectDate,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: defaultPadding / 2),
              OutlinedButton(
                onPressed: _selectDate,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(defaultPadding),
                  alignment: Alignment.centerLeft,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today),
                    const SizedBox(width: defaultPadding),
                    Expanded(
                      child: Text(
                        _selectedDate == null
                            ? l10n.selectDate
                            : DateFormat.yMMMMEEEEd(_getLocaleString(context)).format(_selectedDate!),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    if (_selectedDate != null)
                      IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () {
                          setState(() => _selectedDate = null);
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: defaultPadding * 1.5),

              // Time Selection
              Text(
                l10n.selectTime,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: defaultPadding / 2),
              OutlinedButton(
                onPressed: _selectTime,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(defaultPadding),
                  alignment: Alignment.centerLeft,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time),
                    const SizedBox(width: defaultPadding),
                    Expanded(
                      child: Text(
                        _selectedTime == null
                            ? l10n.selectTime
                            : _selectedTime!.format(context),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    if (_selectedTime != null)
                      IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () {
                          setState(() => _selectedTime = null);
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: defaultPadding * 1.5),

              // Description
              Text(
                l10n.description,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: defaultPadding / 2),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: l10n.enterBookingDescription,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.pleaseEnterDescription;
                  }
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding * 2),

              // Submit Button
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitBooking,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(l10n.submitBooking),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

