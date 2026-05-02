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

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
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
                    title.isEmpty ? 'Please enter your business name.' : null;
                categoryError = selectedCategory == null
                    ? 'Please choose a category.'
                    : null;
                websiteError = website.isNotEmpty && !hasValidWebsite
                    ? 'Please enter a valid website link.'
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
                  throw Exception('Business could not be created.');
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
                  AppToast.show(context, message: error.toString());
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
                  AppToast.show(context, message: error.toString());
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
                                  'Add business',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Create a polished listing customers can trust.',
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
                              eyebrow: 'Identity',
                              title: 'Make the first impression clear.',
                              description:
                                  'Add the essentials people scan first: name, category, and a short description.',
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _CreateBusinessField(
                                    controller: titleController,
                                    label: 'Business name',
                                    hintText: 'Enter your business name',
                                    icon: Icons.business_center_outlined,
                                    errorText: titleError,
                                    onChanged: (_) => setModalState(() {
                                      titleError = null;
                                      formError = null;
                                    }),
                                  ),
                                  const SizedBox(height: defaultPadding),
                                  Text(
                                    'Category',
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
                                    label: 'Description',
                                    hintText:
                                        'Describe your business or services',
                                    icon: Icons.notes_outlined,
                                    maxLines: 4,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: defaultPadding),
                            _CreateBusinessSection(
                              eyebrow: 'Presence',
                              title: 'Share how people can reach you.',
                              description:
                                  'Address, phone, email, and website can all be refined later.',
                              child: Column(
                                children: [
                                  _CreateBusinessField(
                                    controller: addressController,
                                    label: 'Address',
                                    hintText: 'Enter your business address',
                                    icon: Icons.location_on_outlined,
                                    maxLines: 2,
                                  ),
                                  const SizedBox(height: defaultPadding),
                                  _CreateBusinessField(
                                    controller: phoneController,
                                    label: 'Phone',
                                    hintText: 'Enter phone number',
                                    icon: Icons.phone_outlined,
                                    keyboardType: TextInputType.phone,
                                  ),
                                  const SizedBox(height: defaultPadding),
                                  _CreateBusinessField(
                                    controller: emailController,
                                    label: 'Email',
                                    hintText: 'hello@example.com',
                                    icon: Icons.mail_outline,
                                    keyboardType: TextInputType.emailAddress,
                                  ),
                                  const SizedBox(height: defaultPadding),
                                  _CreateBusinessField(
                                    controller: websiteController,
                                    label: 'Website',
                                    hintText: 'https://example.com',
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
                              eyebrow: 'Brand',
                              title: 'Add a logo that feels recognizable.',
                              description:
                                  'A square logo or wordmark makes the listing feel finished from day one.',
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
                                                  ? 'Upload logo'
                                                  : 'Logo selected',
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
                                                  ? 'Tap to choose an image.'
                                                  : 'Tap to replace it.',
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
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: defaultPadding),
                          Expanded(
                            child: ShadcnPrimaryButton(
                              onPressed: isSaving ? null : saveBusiness,
                              loading: isSaving,
                              child: const Text('Create'),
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

    if (saved == true) {
      await _loadBusinesses();
    }
  }
}
