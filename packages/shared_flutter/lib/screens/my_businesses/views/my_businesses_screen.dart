import 'package:flutter/material.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/route/route_constants.dart';
import 'package:expandly/services/availability_service.dart';
import 'package:expandly/services/business_service.dart';
import 'package:expandly/services/business_service_catalog_service.dart';

class MyBusinessesScreen extends StatefulWidget {
  const MyBusinessesScreen({super.key});

  @override
  State<MyBusinessesScreen> createState() => _MyBusinessesScreenState();
}

class _MyBusinessesScreenState extends State<MyBusinessesScreen> {
  List<BusinessModel> _businesses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBusinesses();
  }

  Future<void> _loadBusinesses() async {
    setState(() => _isLoading = true);
    try {
      final businesses = await BusinessService.getMyBusinesses();
      if (!mounted) return;
      setState(() {
        _businesses = businesses;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppToast.show(context, message: error.toString());
    }
  }

  Future<void> _openBusinessEditor(BusinessModel business) async {
    final businessId = business.id;
    if (businessId == null || businessId.isEmpty) {
      AppToast.show(context, message: 'This business is missing an id.');
      return;
    }

    List<AvailabilityScheduleModel> schedules;
    List<BusinessServiceCatalogModel> services;
    try {
      final results = await Future.wait([
        AvailabilityService.getOwnedBusinessSchedule(businessId),
        BusinessServiceCatalogService.getOwnedBusinessServices(businessId),
      ]);
      schedules = results[0] as List<AvailabilityScheduleModel>;
      services = results[1] as List<BusinessServiceCatalogModel>;
    } catch (error) {
      if (!mounted) return;
      AppToast.show(context, message: error.toString());
      return;
    }

    final titleController = TextEditingController(text: business.title);
    final categoryController = TextEditingController(text: business.category);
    final subcategoryController =
        TextEditingController(text: business.subcategory ?? '');
    final cuisineController =
        TextEditingController(text: business.cuisine ?? '');
    final descriptionController =
        TextEditingController(text: business.description);
    final addressController =
        TextEditingController(text: business.address ?? '');
    final phoneController = TextEditingController(text: business.phone ?? '');
    final emailController = TextEditingController(text: business.email ?? '');
    final websiteController =
        TextEditingController(text: business.website ?? '');
    final priceRangeController =
        TextEditingController(text: business.priceRange ?? '');
    final latitudeController = TextEditingController(
      text: business.latitude?.toString() ?? '',
    );
    final longitudeController = TextEditingController(
      text: business.longitude?.toString() ?? '',
    );
    final photosController = TextEditingController(
      text: business.photos.join(', '),
    );
    final amenitiesController = TextEditingController(
      text: business.amenities.join(', '),
    );
    final tagsController =
        TextEditingController(text: business.tags.join(', '));
    final telegramController =
        TextEditingController(text: business.telegram ?? '');
    final wechatController = TextEditingController(text: business.wechat ?? '');
    final whatsappController =
        TextEditingController(text: business.whatsapp ?? '');
    final instagramController =
        TextEditingController(text: business.instagram ?? '');

    bool isVisible = business.isVisible;
    bool isSaving = false;
    final drafts = [
      for (var weekday = 1; weekday <= 7; weekday++)
        _ScheduleDraft.fromModel(
          schedules.firstWhere(
            (item) => item.weekday == weekday,
            orElse: () => AvailabilityScheduleModel(
              id: '',
              businessId: businessId,
              weekday: weekday,
              isOpen: false,
            ),
          ),
        ),
    ];

    Future<void> openServiceEditor(
      StateSetter setModalState, {
      BusinessServiceCatalogModel? service,
    }) async {
      final nameController = TextEditingController(text: service?.name ?? '');
      final descriptionController =
          TextEditingController(text: service?.description ?? '');
      final priceController = TextEditingController(
        text: service == null ? '' : service.price.toStringAsFixed(0),
      );
      String pricingModel = service?.pricingModel ?? 'per_booking';
      bool isActive = service?.isActive ?? true;

      final saved = await showAppBottomSheet<bool>(
        context,
        child: StatefulBuilder(
          builder: (context, setServiceState) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: defaultPadding,
                right: defaultPadding,
                top: defaultPadding,
                bottom:
                    MediaQuery.of(context).viewInsets.bottom + defaultPadding,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service == null ? 'Add service' : 'Edit service',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: defaultPadding),
                  AppTextFormField(
                    controller: nameController,
                    hintText: 'Service name',
                  ),
                  const SizedBox(height: 12),
                  AppTextFormField(
                    controller: descriptionController,
                    hintText: 'Description',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  AppTextFormField(
                    controller: priceController,
                    hintText: 'Price',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Pricing model',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  AppPopupMenu<String>(
                    items: const [
                      AppPopupMenuItem(
                        value: 'per_booking',
                        child: Text('Per booking'),
                      ),
                      AppPopupMenuItem(
                        value: 'per_person',
                        child: Text('Per guest'),
                      ),
                    ],
                    onSelected: (value) =>
                        setServiceState(() => pricingModel = value),
                    icon: AppCard(
                      padding: const EdgeInsets.all(defaultPadding),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              pricingModel == 'per_person'
                                  ? 'Per guest'
                                  : 'Per booking',
                            ),
                          ),
                          const Text('v'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Expanded(child: Text('Active')),
                      AppSwitch(
                        value: isActive,
                        onChanged: (value) =>
                            setServiceState(() => isActive = value),
                      ),
                    ],
                  ),
                  const SizedBox(height: defaultPadding),
                  SizedBox(
                    width: double.infinity,
                    child: ShadcnPrimaryButton(
                      onPressed: () async {
                        try {
                          final price =
                              double.tryParse(priceController.text.trim());
                          if (price == null) {
                            throw Exception('Enter a valid service price.');
                          }
                          if (service == null) {
                            final created = await BusinessServiceCatalogService
                                .createOwnedBusinessService(
                              businessId: businessId,
                              name: nameController.text.trim(),
                              description:
                                  _nullIfEmpty(descriptionController.text),
                              price: price,
                              pricingModel: pricingModel,
                              isActive: isActive,
                            );
                            setModalState(() => services = [
                                  ...services,
                                  created,
                                ]);
                          } else {
                            final updated = await BusinessServiceCatalogService
                                .updateOwnedBusinessService(
                              service.id,
                              {
                                'name': nameController.text.trim(),
                                'description':
                                    _nullIfEmpty(descriptionController.text),
                                'price': price,
                                'pricingModel': pricingModel,
                                'isActive': isActive,
                              }..removeWhere((key, value) => value == null),
                            );
                            setModalState(() {
                              services = services
                                  .map((item) =>
                                      item.id == updated.id ? updated : item)
                                  .toList();
                            });
                          }
                          if (context.mounted) {
                            Navigator.pop(context, true);
                          }
                        } catch (error) {
                          AppToast.show(context, message: error.toString());
                        }
                      },
                      child: Text(
                          service == null ? 'Create service' : 'Save service'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );

      nameController.dispose();
      descriptionController.dispose();
      priceController.dispose();

      if (saved == true && mounted) {
        setModalState(() {});
      }
    }

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> saveBusiness() async {
              if (isSaving) return;
              setModalState(() => isSaving = true);
              try {
                await BusinessService.updateBusiness(
                  businessId: businessId,
                  title: titleController.text.trim(),
                  category: categoryController.text.trim(),
                  subcategory: _nullIfEmpty(subcategoryController.text),
                  cuisine: _nullIfEmpty(cuisineController.text),
                  description: descriptionController.text.trim(),
                  address: _nullIfEmpty(addressController.text),
                  phone: _nullIfEmpty(phoneController.text),
                  email: _nullIfEmpty(emailController.text),
                  website: _nullIfEmpty(websiteController.text),
                  priceRange: _nullIfEmpty(priceRangeController.text),
                  latitude: double.tryParse(latitudeController.text.trim()),
                  longitude: double.tryParse(longitudeController.text.trim()),
                  companyPhotos: _splitList(photosController.text),
                  amenities: _splitList(amenitiesController.text),
                  tags: _splitList(tagsController.text),
                  telegram: _nullIfEmpty(telegramController.text),
                  wechat: _nullIfEmpty(wechatController.text),
                  whatsapp: _nullIfEmpty(whatsappController.text),
                  instagram: _nullIfEmpty(instagramController.text),
                  isVisible: isVisible,
                );
                await AvailabilityService.setOwnedBusinessSchedule(
                  businessId,
                  drafts
                      .map(
                        (draft) => AvailabilityScheduleModel(
                          id: draft.id,
                          businessId: businessId,
                          weekday: draft.weekday,
                          isOpen: draft.isOpen,
                          openTime: draft.isOpen
                              ? _nullIfEmpty(draft.openTimeController.text)
                              : null,
                          closeTime: draft.isOpen
                              ? _nullIfEmpty(draft.closeTimeController.text)
                              : null,
                          breakStart: draft.isOpen
                              ? _nullIfEmpty(draft.breakStartController.text)
                              : null,
                          breakEnd: draft.isOpen
                              ? _nullIfEmpty(draft.breakEndController.text)
                              : null,
                        ),
                      )
                      .toList(),
                );
                if (context.mounted) {
                  Navigator.pop(context, true);
                }
              } catch (error) {
                setModalState(() => isSaving = false);
                AppToast.show(context, message: error.toString());
              }
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: defaultPadding,
                  right: defaultPadding,
                  top: defaultPadding,
                  bottom:
                      MediaQuery.of(context).viewInsets.bottom + defaultPadding,
                ),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.9,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Manage ${business.title}',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          if (business.isVerified)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text('Verified'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Update your listing details and booking availability from one place.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: defaultPadding),
                      Expanded(
                        child: ListView(
                          children: [
                            _EditorSection(
                              title: 'Business profile',
                              child: Column(
                                children: [
                                  AppTextFormField(
                                    controller: titleController,
                                    hintText: 'Business name',
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: categoryController,
                                    hintText: 'Category',
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: subcategoryController,
                                    hintText: 'Subcategory',
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: cuisineController,
                                    hintText: 'Cuisine or type',
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: descriptionController,
                                    hintText: 'Description',
                                    maxLines: 5,
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: priceRangeController,
                                    hintText: 'Price range',
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AppTextFormField(
                                          controller: latitudeController,
                                          hintText: 'Latitude',
                                          keyboardType: const TextInputType
                                              .numberWithOptions(
                                            decimal: true,
                                            signed: true,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: AppTextFormField(
                                          controller: longitudeController,
                                          hintText: 'Longitude',
                                          keyboardType: const TextInputType
                                              .numberWithOptions(
                                            decimal: true,
                                            signed: true,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: defaultPadding),
                            _EditorSection(
                              title: 'Contact and discovery',
                              child: Column(
                                children: [
                                  AppTextFormField(
                                    controller: addressController,
                                    hintText: 'Address',
                                    maxLines: 2,
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AppTextFormField(
                                          controller: phoneController,
                                          hintText: 'Phone',
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: AppTextFormField(
                                          controller: emailController,
                                          hintText: 'Email',
                                          keyboardType:
                                              TextInputType.emailAddress,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: websiteController,
                                    hintText: 'Website',
                                    keyboardType: TextInputType.url,
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: photosController,
                                    hintText: 'Photo URLs, comma separated',
                                    maxLines: 3,
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: amenitiesController,
                                    hintText: 'Amenities, comma separated',
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: tagsController,
                                    hintText: 'Tags, comma separated',
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AppTextFormField(
                                          controller: telegramController,
                                          hintText: 'Telegram',
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: AppTextFormField(
                                          controller: wechatController,
                                          hintText: 'WeChat',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AppTextFormField(
                                          controller: whatsappController,
                                          hintText: 'WhatsApp',
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: AppTextFormField(
                                          controller: instagramController,
                                          hintText: 'Instagram',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          isVisible
                                              ? 'Listing is visible to clients'
                                              : 'Listing is hidden from discovery',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium,
                                        ),
                                      ),
                                      AppSwitch(
                                        value: isVisible,
                                        onChanged: (value) {
                                          setModalState(
                                              () => isVisible = value);
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: defaultPadding),
                            _EditorSection(
                              title: 'Bookable services',
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'These services are the authoritative booking and coupon pricing source.',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 12),
                                  if (services.isEmpty)
                                    AppCard(
                                      padding: const EdgeInsets.all(
                                        defaultPadding,
                                      ),
                                      child: const Text(
                                        'No bookable services yet. Add at least one so clients can book with real pricing.',
                                      ),
                                    )
                                  else
                                    Column(
                                      children: services.map((service) {
                                        final priceLabel = service
                                                    .pricingModel ==
                                                'per_person'
                                            ? '${service.price.toStringAsFixed(service.price.truncateToDouble() == service.price ? 0 : 2)} ${service.currency} / guest'
                                            : '${service.price.toStringAsFixed(service.price.truncateToDouble() == service.price ? 0 : 2)} ${service.currency}';
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 12,
                                          ),
                                          child: AppCard(
                                            padding: const EdgeInsets.all(
                                              defaultPadding,
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        service.name,
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .titleSmall,
                                                      ),
                                                      if ((service.description ??
                                                              '')
                                                          .isNotEmpty) ...[
                                                        const SizedBox(
                                                            height: 4),
                                                        Text(
                                                          service.description!,
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .bodySmall,
                                                        ),
                                                      ],
                                                      const SizedBox(height: 6),
                                                      Text(
                                                        priceLabel,
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodyMedium,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Column(
                                                  children: [
                                                    ShadcnGhostButton(
                                                      onPressed: () =>
                                                          openServiceEditor(
                                                        setModalState,
                                                        service: service,
                                                      ),
                                                      child: const Text('Edit'),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    AppSwitch(
                                                      value: service.isActive,
                                                      onChanged: (value) async {
                                                        try {
                                                          final updated =
                                                              await BusinessServiceCatalogService
                                                                  .setOwnedBusinessServiceActive(
                                                            service.id,
                                                            value,
                                                          );
                                                          setModalState(() {
                                                            services = services
                                                                .map((item) => item
                                                                            .id ==
                                                                        updated
                                                                            .id
                                                                    ? updated
                                                                    : item)
                                                                .toList();
                                                          });
                                                        } catch (error) {
                                                          AppToast.show(
                                                            context,
                                                            message: error
                                                                .toString(),
                                                          );
                                                        }
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: ShadcnGhostButton(
                                      onPressed: () =>
                                          openServiceEditor(setModalState),
                                      child: const Text('Add Service'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: defaultPadding),
                            _EditorSection(
                              title: 'Weekly availability',
                              child: Column(
                                children: [
                                  Text(
                                    'Use 24-hour time like 09:00 and 18:30. Leave break fields empty if you do not need them.',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 12),
                                  for (final draft in drafts) ...[
                                    _ScheduleEditorCard(
                                      draft: draft,
                                      onChanged: () => setModalState(() {}),
                                    ),
                                    if (draft.weekday != 7)
                                      const SizedBox(height: 12),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: defaultPadding),
                      Row(
                        children: [
                          Expanded(
                            child: ShadcnGhostButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Close'),
                            ),
                          ),
                          const SizedBox(width: defaultPadding),
                          Expanded(
                            child: ShadcnPrimaryButton(
                              onPressed: isSaving ? null : saveBusiness,
                              loading: isSaving,
                              child: const Text('Save Changes'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    for (final controller in [
      titleController,
      categoryController,
      subcategoryController,
      cuisineController,
      descriptionController,
      addressController,
      phoneController,
      emailController,
      websiteController,
      priceRangeController,
      latitudeController,
      longitudeController,
      photosController,
      amenitiesController,
      tagsController,
      telegramController,
      wechatController,
      whatsappController,
      instagramController,
    ]) {
      controller.dispose();
    }
    for (final draft in drafts) {
      draft.dispose();
    }

    if (saved == true) {
      await _loadBusinesses();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(l10n.myBusinesses),
      ),
      body: _isLoading
          ? const Center(child: AppSpinner())
          : _businesses.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(defaultPadding * 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.business_center_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: defaultPadding),
                        Text(
                          'No business profile is linked to this account yet.',
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Business profiles are now managed from backend-backed data. If you already created one, pull to refresh or sign in again.',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: defaultPadding),
                        ShadcnGhostButton(
                          onPressed: _loadBusinesses,
                          child: const Text('Refresh'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadBusinesses,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(defaultPadding),
                    itemCount: _businesses.length,
                    itemBuilder: (context, index) {
                      final business = _businesses[index];
                      final statusText = business.isVisible
                          ? (business.isVerified
                              ? 'Visible · Verified'
                              : 'Visible')
                          : 'Hidden';

                      return AppCard(
                        margin: const EdgeInsets.only(bottom: defaultPadding),
                        child: Padding(
                          padding: const EdgeInsets.all(defaultPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (business.image.isNotEmpty)
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        business.image,
                                        width: 72,
                                        height: 72,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  else
                                    Container(
                                      width: 72,
                                      height: 72,
                                      decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary
                                            .withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.storefront,
                                          size: 36),
                                    ),
                                  const SizedBox(width: defaultPadding),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          business.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          [
                                            business.category,
                                            if ((business.cuisine ?? '')
                                                .isNotEmpty)
                                              business.cuisine!,
                                          ].join(' · '),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium,
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: [
                                            _InfoBadge(label: statusText),
                                            if ((business.priceRange ?? '')
                                                .isNotEmpty)
                                              _InfoBadge(
                                                label: business.priceRange!,
                                              ),
                                            _InfoBadge(
                                              label:
                                                  '${(business.ratingAverage ?? business.rating ?? 0).toStringAsFixed(1)} ★',
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (business.description.isNotEmpty) ...[
                                const SizedBox(height: defaultPadding),
                                Text(business.description),
                              ],
                              const SizedBox(height: defaultPadding),
                              _DetailLine(
                                icon: Icons.location_on_outlined,
                                text:
                                    business.address ?? 'No address added yet',
                              ),
                              const SizedBox(height: 8),
                              _DetailLine(
                                icon: Icons.schedule_outlined,
                                text: business.availability ??
                                    AvailabilityService.formatScheduleSummary(
                                      business.openingHours
                                          .map(
                                            (entry) => AvailabilityScheduleModel
                                                .fromMap(
                                              Map<String, dynamic>.from(entry),
                                            ),
                                          )
                                          .toList(),
                                    ),
                              ),
                              if ((business.phone ?? '').isNotEmpty) ...[
                                const SizedBox(height: 8),
                                _DetailLine(
                                  icon: Icons.phone_outlined,
                                  text: business.phone!,
                                ),
                              ],
                              const SizedBox(height: defaultPadding),
                              Row(
                                children: [
                                  Expanded(
                                    child: ShadcnGhostButton(
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          productDetailsScreenRoute,
                                          arguments: business.id,
                                        );
                                      },
                                      child: const Text('View Listing'),
                                    ),
                                  ),
                                  const SizedBox(width: defaultPadding),
                                  Expanded(
                                    child: ShadcnPrimaryButton(
                                      onPressed: () =>
                                          _openBusinessEditor(business),
                                      child: const Text('Edit & Hours'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

class _EditorSection extends StatelessWidget {
  const _EditorSection({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: defaultPadding),
            child,
          ],
        ),
      ),
    );
  }
}

class _ScheduleDraft {
  _ScheduleDraft({
    required this.id,
    required this.weekday,
    required this.isOpen,
    required String? openTime,
    required String? closeTime,
    required String? breakStart,
    required String? breakEnd,
  })  : openTimeController = TextEditingController(text: openTime ?? ''),
        closeTimeController = TextEditingController(text: closeTime ?? ''),
        breakStartController = TextEditingController(text: breakStart ?? ''),
        breakEndController = TextEditingController(text: breakEnd ?? '');

  factory _ScheduleDraft.fromModel(AvailabilityScheduleModel model) {
    return _ScheduleDraft(
      id: model.id,
      weekday: model.weekday,
      isOpen: model.isOpen,
      openTime: model.openTime,
      closeTime: model.closeTime,
      breakStart: model.breakStart,
      breakEnd: model.breakEnd,
    );
  }

  final String id;
  final int weekday;
  bool isOpen;
  final TextEditingController openTimeController;
  final TextEditingController closeTimeController;
  final TextEditingController breakStartController;
  final TextEditingController breakEndController;

  void dispose() {
    openTimeController.dispose();
    closeTimeController.dispose();
    breakStartController.dispose();
    breakEndController.dispose();
  }
}

class _ScheduleEditorCard extends StatelessWidget {
  const _ScheduleEditorCard({
    required this.draft,
    required this.onChanged,
  });

  final _ScheduleDraft draft;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _weekdayLabel(draft.weekday),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              AppSwitch(
                value: draft.isOpen,
                onChanged: (value) {
                  draft.isOpen = value;
                  onChanged();
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!draft.isOpen)
            Text(
              'Closed all day',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: AppTextFormField(
                    controller: draft.openTimeController,
                    hintText: 'Open 09:00',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextFormField(
                    controller: draft.closeTimeController,
                    hintText: 'Close 18:00',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppTextFormField(
                    controller: draft.breakStartController,
                    hintText: 'Break start',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextFormField(
                    controller: draft.breakEndController,
                    hintText: 'Break end',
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

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

String? _nullIfEmpty(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

List<String> _splitList(String value) {
  return value
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();
}

String _weekdayLabel(int weekday) {
  switch (weekday) {
    case 1:
      return 'Monday';
    case 2:
      return 'Tuesday';
    case 3:
      return 'Wednesday';
    case 4:
      return 'Thursday';
    case 5:
      return 'Friday';
    case 6:
      return 'Saturday';
    case 7:
    default:
      return 'Sunday';
  }
}
