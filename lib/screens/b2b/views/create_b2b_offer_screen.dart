import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/b2b_offer_service.dart';
import 'package:shop/models/product_model.dart';

class CreateB2BOfferScreen extends StatefulWidget {
  const CreateB2BOfferScreen({
    super.key,
    required this.targetBusinessId,
    required this.targetBusinessName,
    required this.senderBusinessId,
    required this.senderBusinessName,
  });

  final String targetBusinessId;
  final String targetBusinessName;
  final String senderBusinessId;
  final String senderBusinessName;

  @override
  State<CreateB2BOfferScreen> createState() => _CreateB2BOfferScreenState();
}

class _CreateB2BOfferScreenState extends State<CreateB2BOfferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _termsController = TextEditingController();
  final _valueController = TextEditingController();

  String _selectedOfferType = 'collaboration';
  bool _isSubmitting = false;

  final List<String> _offerTypes = [
    'partnership',
    'collaboration',
    'wholesale',
    'referral',
    'service',
    'other',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _termsController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  String _getOfferTypeText(AppLocalizations l10n, String type) {
    switch (type) {
      case 'partnership':
        return l10n.partnership;
      case 'collaboration':
        return l10n.collaboration;
      case 'wholesale':
        return l10n.wholesale;
      case 'referral':
        return l10n.referral;
      case 'service':
        return l10n.service;
      default:
        return l10n.other;
    }
  }

  Future<void> _submitOffer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final offer = await B2BOfferService.create(
        senderBusinessId: widget.senderBusinessId,
        targetBusinessId: widget.targetBusinessId,
        offerType: _selectedOfferType,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        terms: _termsController.text.trim().isEmpty
            ? null
            : _termsController.text.trim(),
        proposedValue: _valueController.text.trim().isEmpty
            ? null
            : double.tryParse(_valueController.text.trim()),
      );

      if (mounted) {
        if (offer != null) {
          final l10n = AppLocalizations.of(context)!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.offerSentSuccessfully)),
          );
          Navigator.pop(context, true);
        } else {
          final l10n = AppLocalizations.of(context)!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.errorOccurred)),
          );
          setState(() => _isSubmitting = false);
        }
      }
    } catch (e) {
      print('Error creating B2B offer: $e');
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorOccurred)),
        );
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.sendOffer),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(defaultPadding),
          children: [
            // Target business info
            Container(
              padding: const EdgeInsets.all(defaultPadding),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(defaultBorderRadious),
              ),
              child: Row(
                children: [
                  const Icon(Icons.business, color: primaryColor),
                  const SizedBox(width: defaultPadding),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.sendingTo,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          widget.targetBusinessName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: defaultPadding * 1.5),

            // Offer type
            Text(
              l10n.offerType,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: defaultPadding / 2),
            DropdownButtonFormField<String>(
              value: _selectedOfferType,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                ),
              ),
              items: _offerTypes.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(_getOfferTypeText(l10n, type)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedOfferType = value);
                }
              },
            ),
            const SizedBox(height: defaultPadding * 1.5),

            // Title
            Text(
              l10n.title,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: defaultPadding / 2),
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: l10n.offerTitle,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.pleaseEnterTitle;
                }
                return null;
              },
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
                hintText: l10n.offerDescription,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                ),
              ),
            ),
            const SizedBox(height: defaultPadding * 1.5),

            // Terms
            Text(
              l10n.terms,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: defaultPadding / 2),
            TextFormField(
              controller: _termsController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: l10n.offerTerms,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                ),
              ),
            ),
            const SizedBox(height: defaultPadding * 1.5),

            // Proposed value
            Text(
              l10n.proposedValue,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: defaultPadding / 2),
            TextFormField(
              controller: _valueController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: '0.00',
                prefixText: 'CNY ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                ),
              ),
            ),
            const SizedBox(height: defaultPadding * 2),

            // Submit button
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitOffer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        l10n.sendOffer,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

