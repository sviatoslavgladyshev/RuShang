import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/business_offer_service.dart';

class CreateOfferScreen extends StatefulWidget {
  final BusinessOfferModel? existingOffer; // For editing

  const CreateOfferScreen({super.key, this.existingOffer});

  @override
  State<CreateOfferScreen> createState() => _CreateOfferScreenState();
}

class _CreateOfferScreenState extends State<CreateOfferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageController = TextEditingController();
  final _discountController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _offerPriceController = TextEditingController();
  final _promoCodeController = TextEditingController();
  final _termsController = TextEditingController();

  DateTime? _expiresAt;
  bool _isLoading = false;

  bool get isEditing => widget.existingOffer != null;

  @override
  void initState() {
    super.initState();
    if (widget.existingOffer != null) {
      _titleController.text = widget.existingOffer!.title;
      _descriptionController.text = widget.existingOffer!.description ?? '';
      _imageController.text = widget.existingOffer!.image ?? '';
      _discountController.text =
          widget.existingOffer!.discountPercent?.toString() ?? '';
      _originalPriceController.text =
          widget.existingOffer!.originalPrice?.toString() ?? '';
      _offerPriceController.text =
          widget.existingOffer!.offerPrice?.toString() ?? '';
      _promoCodeController.text = widget.existingOffer!.promoCode ?? '';
      _termsController.text = widget.existingOffer!.termsAndConditions ?? '';
      _expiresAt = widget.existingOffer!.expiresAt;
    } else {
      // Default expiration: 30 days from now
      _expiresAt = DateTime.now().add(const Duration(days: 30));
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _imageController.dispose();
    _discountController.dispose();
    _originalPriceController.dispose();
    _offerPriceController.dispose();
    _promoCodeController.dispose();
    _termsController.dispose();
    super.dispose();
  }

  Future<void> _selectExpirationDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiresAt ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _expiresAt = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (isEditing) {
        final success = await BusinessOfferService.update(
          widget.existingOffer!.id,
          title: _titleController.text,
          description: _descriptionController.text.isNotEmpty
              ? _descriptionController.text
              : null,
          image: _imageController.text.isNotEmpty ? _imageController.text : null,
          discountPercent: _discountController.text.isNotEmpty
              ? double.tryParse(_discountController.text)
              : null,
          originalPrice: _originalPriceController.text.isNotEmpty
              ? double.tryParse(_originalPriceController.text)
              : null,
          offerPrice: _offerPriceController.text.isNotEmpty
              ? double.tryParse(_offerPriceController.text)
              : null,
          promoCode: _promoCodeController.text.isNotEmpty
              ? _promoCodeController.text
              : null,
          termsAndConditions:
              _termsController.text.isNotEmpty ? _termsController.text : null,
          expiresAt: _expiresAt,
        );

        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.offerUpdated),
              backgroundColor: successColor,
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        final offer = await BusinessOfferService.create(
          title: _titleController.text,
          description: _descriptionController.text.isNotEmpty
              ? _descriptionController.text
              : null,
          image: _imageController.text.isNotEmpty ? _imageController.text : null,
          discountPercent: _discountController.text.isNotEmpty
              ? double.tryParse(_discountController.text)
              : null,
          originalPrice: _originalPriceController.text.isNotEmpty
              ? double.tryParse(_originalPriceController.text)
              : null,
          offerPrice: _offerPriceController.text.isNotEmpty
              ? double.tryParse(_offerPriceController.text)
              : null,
          promoCode: _promoCodeController.text.isNotEmpty
              ? _promoCodeController.text
              : null,
          termsAndConditions:
              _termsController.text.isNotEmpty ? _termsController.text : null,
          expiresAt: _expiresAt,
        );

        if (offer != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.offerCreated),
              backgroundColor: successColor,
            ),
          );
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editOffer : l10n.createOffer),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(defaultPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                l10n.offerDetails,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: defaultPadding),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: '${l10n.offerTitle} *',
                  hintText: l10n.enterOfferTitle,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.local_offer),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.pleaseEnterOfferTitle;
                  }
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l10n.description,
                  hintText: l10n.enterOfferDescription,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: defaultPadding),

              // Image URL
              TextFormField(
                controller: _imageController,
                decoration: InputDecoration(
                  labelText: l10n.imageUrl,
                  hintText: 'https://example.com/image.jpg',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.image),
                ),
              ),
              if (_imageController.text.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: defaultPadding),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _imageController.text,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 150,
                        color: Colors.grey[300],
                        child: const Center(child: Icon(Icons.error)),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: defaultPadding * 1.5),

              // Pricing Section
              Text(
                l10n.pricing,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: defaultPadding),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _discountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.discountPercent,
                        hintText: '20',
                        border: const OutlineInputBorder(),
                        suffixText: '%',
                      ),
                    ),
                  ),
                  const SizedBox(width: defaultPadding),
                  Expanded(
                    child: TextFormField(
                      controller: _promoCodeController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        labelText: l10n.promoCode,
                        hintText: 'SAVE20',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: defaultPadding),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _originalPriceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.originalPrice,
                        hintText: '100',
                        border: const OutlineInputBorder(),
                        prefixText: '¥ ',
                      ),
                    ),
                  ),
                  const SizedBox(width: defaultPadding),
                  Expanded(
                    child: TextFormField(
                      controller: _offerPriceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.offerPrice,
                        hintText: '80',
                        border: const OutlineInputBorder(),
                        prefixText: '¥ ',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: defaultPadding * 1.5),

              // Expiration
              Text(
                l10n.validity,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: defaultPadding),
              InkWell(
                onTap: _selectExpirationDate,
                child: Container(
                  padding: const EdgeInsets.all(defaultPadding),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today),
                      const SizedBox(width: defaultPadding),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.expirationDate,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Text(
                              _expiresAt != null
                                  ? '${_expiresAt!.day}/${_expiresAt!.month}/${_expiresAt!.year}'
                                  : l10n.selectDate,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: defaultPadding * 1.5),

              // Terms
              Text(
                l10n.termsAndConditions,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: defaultPadding),
              TextFormField(
                controller: _termsController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l10n.termsAndConditions,
                  hintText: l10n.enterTerms,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: defaultPadding * 2),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          isEditing ? l10n.updateOffer : l10n.publishOffer,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: defaultPadding),
            ],
          ),
        ),
      ),
    );
  }
}

