part of '../views/my_businesses_screen.dart';

extension _MyBusinessesScreenCreateSheet on _MyBusinessesScreenState {
  Future<void> _openBusinessCreator() async {
    final l10n = AppLocalizations.of(context)!;
    final categories = _businessCategories();
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final addressController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final websiteController = TextEditingController();
    String? selectedCategory;
    String? formError;
    String? titleError;
    String? categoryError;
    String? websiteError;
    File? selectedImage;
    bool isSaving = false;

    // TODO(ui-migrator): Migrate showModalBottomSheet to showAppBottomSheet once StatefulBuilder
    // returning a typed value is supported by the custom wrapper.
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> saveBusiness() async {
              if (isSaving) return;

              final title = titleController.text.trim();
              final website = websiteController.text.trim();
              final parsedWebsite =
                  website.isEmpty ? null : Uri.tryParse(website);
              final hasValidWebsite = parsedWebsite != null &&
                  parsedWebsite.hasScheme &&
                  (parsedWebsite.host.isNotEmpty ||
                      parsedWebsite.path.contains('.'));

              setModalState(() {
                formError = null;
                titleError =
                    title.isEmpty ? l10n.errorBusinessName : null;
                categoryError = selectedCategory == null
                    ? l10n.errorBusinessCategory
                    : null;
                websiteError = website.isNotEmpty && !hasValidWebsite
                    ? l10n.errorWebsiteLink
                    : null;
              });

              if (titleError != null ||
                  categoryError != null ||
                  websiteError != null) {
                return;
              }

              setModalState(() => isSaving = true);
              try {
                String? imageUrl;
                if (selectedImage != null) {
                  imageUrl = await ImageUploadService.uploadProfileImage(
                    selectedImage!,
                  );
                }

                final created = await BusinessService.createBusiness(
                  title: title,
                  category: selectedCategory!,
                  description: _nullIfEmpty(descriptionController.text),
                  address: _nullIfEmpty(addressController.text),
                  phone: _nullIfEmpty(phoneController.text),
                  email: _nullIfEmpty(emailController.text),
                  website: _nullIfEmpty(websiteController.text),
                  image: imageUrl,
                );

                if (created == null) {
                  throw Exception(l10n.exceptionBusiness);
                }

                if (context.mounted) {
                  Navigator.pop(context, true);
                }
              } catch (error) {
                setModalState(() {
                  isSaving = false;
                  formError = error.toString();
                });
                if (context.mounted) {
                  AppToast.showError(context, error);
                }
              }
            }

            Future<void> pickImage(ImageSource source) async {
              try {
                final image =
                    await ImageUploadService.pickImage(source: source);
                if (image != null) {
                  setModalState(() => selectedImage = image);
                }
              } catch (error) {
                if (context.mounted) {
                  AppToast.showError(context, error);
                }
              }
            }

            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.92,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        defaultPadding,
                        defaultPadding,
                        defaultPadding / 2,
                        defaultPadding / 2,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.addBusiness,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.addBusinessSubtitle,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: blackColor60),
                                ),
                              ],
                            ),
                          ),
                          AppIconButton(
                            onPressed: () => Navigator.pop(context, false),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.only(
                          left: defaultPadding,
                          right: defaultPadding,
                          bottom: MediaQuery.of(context).viewInsets.bottom +
                              defaultPadding,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (formError != null) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(defaultPadding),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF8ED),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: const Color(0xFFF2D8A7),
                                  ),
                                ),
                                child: Text(
                                  formError!,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: const Color(0xFF7C5A14),
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ),
                              const SizedBox(height: defaultPadding),
                            ],
                            _CreateBusinessSection(
                              eyebrow: l10n.eyeBrowBusiness,
                              title: l10n.createBusinessIdentityTitle,
                              description: l10n.createBusinessIdentityDescription,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _CreateBusinessField(
                                    controller: titleController,
                                    label: l10n.businessNameLabel,
                                    hintText: l10n.enterBusinessNameHint,
                                    icon: Icons.business_center_outlined,
                                    errorText: titleError,
                                    onChanged: (_) => setModalState(() {
                                      titleError = null;
                                      formError = null;
                                    }),
                                  ),
                                  const SizedBox(height: defaultPadding),
                                  Text(
                                    l10n.category,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          color: blackColor80,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      for (final category in categories)
                                        GestureDetector(
                                          onTap: () => setModalState(() {
                                            selectedCategory = category;
                                            categoryError = null;
                                            formError = null;
                                          }),
                                          child: _CreateBusinessCategoryChip(
                                            label: category,
                                            icon: _categoryIcon(category, l10n),
                                            isSelected:
                                                selectedCategory == category,
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (categoryError != null) ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      categoryError!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: errorColor,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ],
                                  const SizedBox(height: defaultPadding),
                                  _CreateBusinessField(
                                    controller: descriptionController,
                                    label: l10n.descriptionLabel,
                                    hintText: l10n.createBusinessDescriptionHint,
                                    icon: Icons.notes_outlined,
                                    maxLines: 4,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: defaultPadding),
                            _CreateBusinessSection(
                              eyebrow: l10n.eyeBrowPresence,
                              title: l10n.createBusinessPresenceTitle,
                              description: l10n.createBusinessPresenceDescription,
                              child: Column(
                                children: [
                                  _CreateBusinessField(
                                    controller: addressController,
                                    label: l10n.addressLabel,
                                    hintText: l10n.createBusinessAddressHint,
                                    icon: Icons.location_on_outlined,
                                    maxLines: 2,
                                  ),
                                  const SizedBox(height: defaultPadding),
                                  _CreateBusinessField(
                                    controller: phoneController,
                                    label: l10n.phoneLabel,
                                    hintText: l10n.createBusinessPhoneHint,
                                    icon: Icons.phone_outlined,
                                    keyboardType: TextInputType.phone,
                                  ),
                                  const SizedBox(height: defaultPadding),
                                  _CreateBusinessField(
                                    controller: emailController,
                                    label: l10n.emailLabel,
                                    hintText: l10n.enterYourEmail,
                                    icon: Icons.mail_outline,
                                    keyboardType: TextInputType.emailAddress,
                                  ),
                                  const SizedBox(height: defaultPadding),
                                  _CreateBusinessField(
                                    controller: websiteController,
                                    label: l10n.websiteLabel,
                                    hintText: l10n.hintWebsite,
                                    icon: Icons.language_outlined,
                                    keyboardType: TextInputType.url,
                                    errorText: websiteError,
                                    onChanged: (_) => setModalState(() {
                                      websiteError = null;
                                      formError = null;
                                    }),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: defaultPadding),
                            _CreateBusinessSection(
                              eyebrow: l10n.eyeBrowBrand,
                              title: l10n.createBusinessBrandTitle,
                              description: l10n.createBusinessBrandDescription,
                              child: GestureDetector(
                                onTap: () => pickImage(ImageSource.gallery),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(defaultPadding),
                                  decoration: BoxDecoration(
                                    color: whiteColor,
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(color: blackColor10),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 76,
                                        height: 76,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF7F7F8),
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          border:
                                              Border.all(color: blackColor10),
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: selectedImage != null
                                            ? Image.file(
                                                selectedImage!,
                                                fit: BoxFit.cover,
                                              )
                                            : const _CreateBusinessLogoPlaceholder(),
                                      ),
                                      const SizedBox(width: defaultPadding),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              selectedImage == null
                                                  ? l10n.uploadLogo
                                                  : l10n.logoSelected,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              selectedImage == null
                                                  ? l10n.tapToChooseImage
                                                  : l10n.tapToReplaceImage,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: blackColor60,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Icon(Icons.upload_outlined),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: defaultPadding * 1.5),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(defaultPadding),
                      child: Row(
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
                              child: Text(l10n.createButton),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    // Defer disposal to the next frame so any in-flight widget updates
    // (e.g. animations closing the sheet) finish before controllers are gone.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final controller in [
        titleController,
        descriptionController,
        addressController,
        phoneController,
        emailController,
        websiteController,
      ]) {
        controller.dispose();
      }
    });

    if (saved == true) {
      await _loadBusinesses();
    }
  }
}
