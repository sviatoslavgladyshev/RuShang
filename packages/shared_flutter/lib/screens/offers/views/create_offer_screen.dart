import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:expandly/components/select_business_field.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/services/business_offer_service.dart';
import 'package:expandly/services/business_service.dart';

class CreateOfferScreen extends StatefulWidget {
  final BusinessOfferModel? existingOffer;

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
  bool _isLoadingBusinesses = false;
  List<BusinessModel> _businesses = [];
  String? _selectedBusinessId;
  String? _selectedBusinessName;
  String? _businessSelectionError;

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
      _selectedBusinessId = widget.existingOffer!.businessId;
      _selectedBusinessName = widget.existingOffer!.businessName;
    } else {
      _expiresAt = DateTime.now().add(const Duration(days: 30));
    }
    _loadBusinesses();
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

  Future<void> _loadBusinesses() async {
    setState(() => _isLoadingBusinesses = true);
    try {
      final businesses = await BusinessService.getMyBusinesses();
      if (!mounted) return;
      setState(() {
        _businesses = businesses;
        if (!isEditing &&
            _selectedBusinessId == null &&
            businesses.isNotEmpty) {
          _selectedBusinessId = businesses.first.id;
          _selectedBusinessName = businesses.first.title;
        }
        _isLoadingBusinesses = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoadingBusinesses = false);
      AppToast.show(context, message: error.toString());
    }
  }

  void _showBusinessSelector() {
    final l10n = AppLocalizations.of(context)!;
    showAppBottomSheet(
      context,
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(defaultPadding),
            child: Row(
              children: [
                Text(
                  l10n.selectBusiness,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                AppIconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoadingBusinesses
                ? const Center(child: AppSpinner())
                : ListView.builder(
                    padding:
                        const EdgeInsets.symmetric(horizontal: defaultPadding),
                    itemCount: _businesses.length,
                    itemBuilder: (context, index) {
                      final business = _businesses[index];
                      final isSelected = _selectedBusinessId == business.id;
                      return AppCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        onTap: () {
                          setState(() {
                            _selectedBusinessId = business.id;
                            _selectedBusinessName = business.title;
                            _businessSelectionError = null;
                          });
                          Navigator.pop(context);
                        },
                        child: ListTile(
                          leading: const Icon(Icons.storefront_outlined),
                          title: Text(business.title),
                          subtitle: Text(business.category),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle,
                                  color: Theme.of(context).colorScheme.primary,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!isEditing && _selectedBusinessId == null) {
      setState(() {
        _businessSelectionError =
            AppLocalizations.of(context)!.pleaseSelectBusiness;
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (isEditing) {
        final success = await BusinessOfferService.update(
          widget.existingOffer!.id,
          title: _titleController.text,
          description: _descriptionController.text.isNotEmpty
              ? _descriptionController.text
              : null,
          image:
              _imageController.text.isNotEmpty ? _imageController.text : null,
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
          AppToast.show(context,
              message: AppLocalizations.of(context)!.offerUpdated,
              backgroundColor: successColor);
          Navigator.pop(context, true);
        }
      } else {
        final offer = await BusinessOfferService.create(
          businessId: _selectedBusinessId,
          title: _titleController.text,
          description: _descriptionController.text.isNotEmpty
              ? _descriptionController.text
              : null,
          image:
              _imageController.text.isNotEmpty ? _imageController.text : null,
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
          AppToast.show(context,
              message: AppLocalizations.of(context)!.offerCreated,
              backgroundColor: successColor);
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        AppToast.show(context,
            message: 'Error: $e', backgroundColor: errorColor);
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

    return AppScaffold(
      appBar: AppTopBar(
        title: Text(isEditing ? l10n.editOffer : l10n.createOffer),
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(defaultPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.offerDetails,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: defaultPadding),
              if (!isEditing) ...[
                SelectBusinessField(
                  label: l10n.selectBusiness,
                  selectedName: _selectedBusinessName,
                  hint: l10n.selectBusiness,
                  isLoading: _isLoadingBusinesses,
                  errorText: _businessSelectionError,
                  onTap: _showBusinessSelector,
                ),
                const SizedBox(height: defaultPadding),
              ],
              AppTextFormField(
                controller: _titleController,
                hintText: l10n.enterOfferTitle,
                labelText: '${l10n.offerTitle} *',
                prefixIcon: const Icon(Icons.local_offer),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.pleaseEnterOfferTitle;
                  }
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding),
              AppTextFormField(
                controller: _descriptionController,
                maxLines: 3,
                hintText: l10n.enterOfferDescription,
                labelText: l10n.description,
              ),
              const SizedBox(height: defaultPadding),
              AppTextFormField(
                controller: _imageController,
                hintText: 'https://example.com/image.jpg',
                labelText: l10n.imageUrl,
                prefixIcon: const Icon(Icons.image),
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
                    child: AppTextFormField(
                      controller: _discountController,
                      keyboardType: TextInputType.number,
                      hintText: '20',
                      labelText: l10n.discountPercent,
                      suffixText: '%',
                    ),
                  ),
                  const SizedBox(width: defaultPadding),
                  Expanded(
                    child: AppTextFormField(
                      controller: _promoCodeController,
                      textCapitalization: TextCapitalization.characters,
                      hintText: 'SAVE20',
                      labelText: l10n.promoCode,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: defaultPadding),
              Row(
                children: [
                  Expanded(
                    child: AppTextFormField(
                      controller: _originalPriceController,
                      keyboardType: TextInputType.number,
                      hintText: '100',
                      labelText: l10n.originalPrice,
                      prefixText: '¥ ',
                    ),
                  ),
                  const SizedBox(width: defaultPadding),
                  Expanded(
                    child: AppTextFormField(
                      controller: _offerPriceController,
                      keyboardType: TextInputType.number,
                      hintText: '80',
                      labelText: l10n.offerPrice,
                      prefixText: '¥ ',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: defaultPadding * 1.5),
              Text(
                l10n.validity,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: defaultPadding),
              GestureDetector(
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
              Text(
                l10n.termsAndConditions,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: defaultPadding),
              AppTextFormField(
                controller: _termsController,
                maxLines: 3,
                hintText: l10n.enterTerms,
                labelText: l10n.termsAndConditions,
              ),
              const SizedBox(height: defaultPadding * 2),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ShadcnPrimaryButton(
                  onPressed: _isLoading ? null : _submit,
                  color: primaryColor,
                  loading: _isLoading,
                  child: Text(
                    isEditing ? l10n.updateOffer : l10n.publishOffer,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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
