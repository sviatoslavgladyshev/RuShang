part of '../views/my_businesses_screen.dart';

extension _MyBusinessesScreenEditorSheet on _MyBusinessesScreenState {
  Future<void> _openBusinessEditor(BusinessModel business) async {
    final l10n = AppLocalizations.of(context)!;
    final businessId = business.id;
    if (businessId == null || businessId.isEmpty) {
      AppToast.show(context, message: l10n.businessMissingId);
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
      AppToast.showError(context, error);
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
      final durationController = TextEditingController(
        text: service?.durationMinutes.toString() ?? '60',
      );
      final capacityController = TextEditingController(
        text: service?.maxBookingsPerSlot.toString() ?? '1',
      );
      String pricingModel = service?.pricingModel ?? 'per_booking';
      bool isActive = service?.isActive ?? true;
      bool requiresApproval = service?.requiresApproval ?? true;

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
                    service == null ? AppLocalizations.of(context)!.addService : AppLocalizations.of(context)!.editService,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: defaultPadding),
                  AppTextFormField(
                    controller: nameController,
                    hintText: l10n.serviceName,
                  ),
                  const SizedBox(height: 12),
                  AppTextFormField(
                    controller: descriptionController,
                    hintText: l10n.descriptionLabel,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  AppTextFormField(
                    controller: priceController,
                    hintText: AppLocalizations.of(context)!.priceHint,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextFormField(
                          controller: durationController,
                          hintText: AppLocalizations.of(context)!.durationMinutesHint,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextFormField(
                          controller: capacityController,
                          hintText: AppLocalizations.of(context)!.maxPerSlotHint,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppLocalizations.of(context)!.pricingModel,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  AppPopupMenu<String>(
                    items: [
                      AppPopupMenuItem(
                        value: 'per_booking',
                        child: Text(AppLocalizations.of(context)!.perBooking),
                      ),
                      AppPopupMenuItem(
                        value: 'per_person',
                        child: Text(AppLocalizations.of(context)!.perGuest),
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
                                  ? AppLocalizations.of(context)!.perGuest
                                  : AppLocalizations.of(context)!.perBooking,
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
                      Expanded(child: Text(AppLocalizations.of(context)!.requiresApproval)),
                      AppSwitch(
                        value: requiresApproval,
                        onChanged: (value) =>
                            setServiceState(() => requiresApproval = value),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: Text(l10n.active)),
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
                          final duration =
                              int.tryParse(durationController.text.trim());
                          final capacity =
                              int.tryParse(capacityController.text.trim());
                          if (price == null) {
                            throw Exception(AppLocalizations.of(context)!.enterValidServicePrice);
                          }
                          if (duration == null || duration < 5) {
                            throw Exception(AppLocalizations.of(context)!.enterValidDuration);
                          }
                          if (capacity == null || capacity < 1) {
                            throw Exception(AppLocalizations.of(context)!.enterValidSlotCapacity);
                          }
                          if (service == null) {
                            final created = await BusinessServiceCatalogService
                                .createOwnedBusinessService(
                              businessId: businessId,
                              name: nameController.text.trim(),
                              description:
                                  _nullIfEmpty(descriptionController.text),
                              price: price,
                              durationMinutes: duration,
                              pricingModel: pricingModel,
                              isActive: isActive,
                              requiresApproval: requiresApproval,
                              maxBookingsPerSlot: capacity,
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
                                'durationMinutes': duration,
                                'pricingModel': pricingModel,
                                'isActive': isActive,
                                'requiresApproval': requiresApproval,
                                'maxBookingsPerSlot': capacity,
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
                          if (context.mounted) {
                            AppToast.showError(context, error);
                          }
                        }
                      },
                      child: Text(
                        service == null ? AppLocalizations.of(context)!.createService : AppLocalizations.of(context)!.saveService,
                      ),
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
      durationController.dispose();
      capacityController.dispose();

      if (saved == true && mounted) {
        setModalState(() {});
      }
    }

    if (!mounted) return;

    // TODO(ui-migrator): Migrate showModalBottomSheet to showAppBottomSheet once StatefulBuilder
    // returning a typed value is supported by the custom wrapper.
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
                          breaks: draft.isOpen
                              ? draft.breaks
                                  .map((item) => AvailabilityBreakModel(
                                        startTime:
                                            item.startController.text.trim(),
                                        endTime: item.endController.text.trim(),
                                      ))
                                  .where((item) =>
                                      item.startTime.isNotEmpty &&
                                      item.endTime.isNotEmpty)
                                  .toList()
                              : const <AvailabilityBreakModel>[],
                        ),
                      )
                      .toList(),
                );
                if (context.mounted) {
                  Navigator.pop(context, true);
                }
              } catch (error) {
                setModalState(() => isSaving = false);
                if (context.mounted) {
                  AppToast.showError(context, error);
                }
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
                              AppLocalizations.of(context)!.manageBusiness(business.title),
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
                              child: Text(AppLocalizations.of(context)!.verified),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppLocalizations.of(context)!.manageBusinessSubtitle,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: defaultPadding),
                      Expanded(
                        child: ListView(
                          children: [
                            _EditorSection(
                              title: AppLocalizations.of(context)!.businessProfile,
                              child: Column(
                                children: [
                                  AppTextFormField(
                                    controller: titleController,
                                    hintText: l10n.businessNameLabel,
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: categoryController,
                                    hintText: l10n.category,
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: subcategoryController,
                                    hintText: AppLocalizations.of(context)!.subcategory,
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: cuisineController,
                                    hintText: AppLocalizations.of(context)!.cuisineOrType,
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: descriptionController,
                                    hintText: l10n.descriptionLabel,
                                    maxLines: 5,
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: priceRangeController,
                                    hintText: AppLocalizations.of(context)!.priceRange,
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AppTextFormField(
                                          controller: latitudeController,
                                          hintText: AppLocalizations.of(context)!.latitude,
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
                                          hintText: AppLocalizations.of(context)!.longitude,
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
                              title: AppLocalizations.of(context)!.contactAndDiscovery,
                              child: Column(
                                children: [
                                  AppTextFormField(
                                    controller: addressController,
                                    hintText: l10n.addressLabel,
                                    maxLines: 2,
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AppTextFormField(
                                          controller: phoneController,
                                          hintText: l10n.phoneLabel,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: AppTextFormField(
                                          controller: emailController,
                                          hintText: l10n.emailLabel,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: websiteController,
                                    hintText: l10n.websiteLabel,
                                    keyboardType: TextInputType.url,
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: photosController,
                                    hintText: AppLocalizations.of(context)!.photoUrlsHint,
                                    maxLines: 3,
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: amenitiesController,
                                    hintText: AppLocalizations.of(context)!.amenitiesHint,
                                  ),
                                  const SizedBox(height: 12),
                                  AppTextFormField(
                                    controller: tagsController,
                                    hintText: AppLocalizations.of(context)!.tagsHint,
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AppTextFormField(
                                          controller: telegramController,
                                          hintText: l10n.telegram,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: AppTextFormField(
                                          controller: wechatController,
                                          hintText: l10n.wechat,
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
                                          hintText: AppLocalizations.of(context)!.whatsapp,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: AppTextFormField(
                                          controller: instagramController,
                                          hintText: AppLocalizations.of(context)!.instagram,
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
                                              ? AppLocalizations.of(context)!.listingVisible
                                              : AppLocalizations.of(context)!.listingHidden,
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
                              title: AppLocalizations.of(context)!.bookableServices,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.bookableServicesDescription,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 12),
                                  if (services.isEmpty)
                                    AppCard(
                                      padding: const EdgeInsets.all(
                                        defaultPadding,
                                      ),
                                      child: Text(
                                        AppLocalizations.of(context)!.noBookableServicesHint,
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
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        '${service.durationMinutes} min · ${service.maxBookingsPerSlot} per slot · ${service.requiresApproval ? 'approval required' : 'instant booking'}',
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodySmall,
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
                                                      child: Text(l10n.edit),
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
                                                          if (context.mounted) {
                                                            AppToast.show(
                                                              context,
                                                              message: error
                                                                  .toString(),
                                                            );
                                                          }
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
                                      child: Text(AppLocalizations.of(context)!.addService),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: defaultPadding),
                            _EditorSection(
                              title: AppLocalizations.of(context)!.weeklyAvailability,
                              child: Column(
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.weeklyAvailabilityHint,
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
                              child: Text(l10n.cancel),
                            ),
                          ),
                          const SizedBox(width: defaultPadding),
                          Expanded(
                            child: ShadcnPrimaryButton(
                              onPressed: isSaving ? null : saveBusiness,
                              loading: isSaving,
                              child: Text(AppLocalizations.of(context)!.saveChanges),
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
}
