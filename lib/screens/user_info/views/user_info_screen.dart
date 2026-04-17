import 'dart:io';
import 'package:flutter/material.dart';
import 'package:expandly/components/shadcn_widgets.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/user_service.dart';
import 'package:expandly/services/business_service.dart';
import 'package:expandly/services/image_upload_service.dart';
import 'package:expandly/components/network_image_with_loader.dart';
import 'package:expandly/utils/account_type_manager.dart';
import 'package:expandly/components/custom_ui.dart';

class UserInfoScreen extends StatefulWidget {
  const UserInfoScreen({super.key});

  @override
  State<UserInfoScreen> createState() => _UserInfoScreenState();
}

class _UserInfoScreenState extends State<UserInfoScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  File? _selectedImage;
  String? _profileImageUrl;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await UserService.getUserData();
      final isBusiness = AccountTypeManager.isBusiness();
      
      // For business accounts, fetch the business logo
      String? businessLogoUrl;
      if (isBusiness) {
        final businessId = userData?['businessId'] as String?;
        if (businessId != null) {
          try {
            final business = await BusinessService.getBusinessById(businessId);
            businessLogoUrl = business?.image;
          } catch (e) {
            print('Error fetching business logo: $e');
          }
        }
      }
      
      setState(() {
        // For business accounts, load businessName; for individual, load firstName
        if (isBusiness) {
          _nameController.text = userData?['businessName'] as String? ?? '';
        } else {
          _nameController.text = userData?['firstName'] as String? ?? '';
        }
        _emailController.text = userData?['email'] as String? ?? '';
        // For business accounts, use business logo if available, otherwise use profileImageUrl
        _profileImageUrl = (isBusiness && businessLogoUrl != null && businessLogoUrl.isNotEmpty)
            ? businessLogoUrl
            : (userData?['profileImageUrl'] as String?);
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading user data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final File? image = await ImageUploadService.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      if (mounted) {
        AppToast.show(context, message: AppLocalizations.of(context)!.errorOccurred);
      }
    }
  }

  Future<void> _showImageSourceDialog() async {
    showAppBottomSheet(
      context,
      isDismissible: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: defaultPadding),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
            child: Text(
              'Select Photo',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          const SizedBox(height: defaultPadding * 1.5),
                // Options
                _buildImageSourceOption(
                  context,
                  icon: Icons.photo_library,
                  title: 'Choose from Gallery',
                  subtitle: 'Select a photo from your gallery',
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                _buildImageSourceOption(
                  context,
                  icon: Icons.camera_alt,
                  title: 'Take a Picture',
                  subtitle: 'Capture a new photo with camera',
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                const SizedBox(height: defaultPadding),
                // Cancel button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
                  child: SizedBox(
                    width: double.infinity,
                    child: ShadcnGhostButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                    ),
                  ),
                ),
          const SizedBox(height: defaultPadding),
        ],
      ),
    );
  }

  Widget _buildImageSourceOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: defaultPadding,
          vertical: defaultPadding / 2,
        ),
        padding: const EdgeInsets.all(defaultPadding),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(defaultBorderRadious),
          border: Border.all(
            color: Theme.of(context).dividerColor.withOpacity(0.1),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(defaultBorderRadious),
              ),
              child: Icon(
                icon,
                color: primaryColor,
                size: 28,
              ),
            ),
            const SizedBox(width: defaultPadding),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.6),
                        ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Theme.of(context).iconTheme.color?.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveUserData() async {
    if (_nameController.text.trim().isEmpty) {
      AppToast.show(context, message: AppLocalizations.of(context)!.enterYourName);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Upload image if a new one was selected
      String? imageUrl = _profileImageUrl;
      if (_selectedImage != null) {
        // Delete old image if exists
        if (_profileImageUrl != null && _profileImageUrl!.isNotEmpty) {
          await ImageUploadService.deleteProfileImage(_profileImageUrl!);
        }
        
        // Upload new image
        imageUrl = await ImageUploadService.uploadProfileImage(_selectedImage!);
        
        // Update profile image URL in Firestore
        await UserService.updateProfileImageUrl(imageUrl);
      }

      // Get current language
      final language = await UserService.getCurrentLanguage();
      final isBusiness = AccountTypeManager.isBusiness();

      // Save user data
      await UserService.saveUserData(
        firstName: _nameController.text.trim(),
        language: language,
        additionalData: {
          'email': _emailController.text.trim(),
          'profileImageUrl': imageUrl,
          'accountType': isBusiness ? 'business' : 'individual',
          if (isBusiness) 'businessName': _nameController.text.trim(),
        },
      );

      if (mounted) {
        Navigator.pop(context, true); // Return true to indicate data was saved
      }
    } catch (e) {
      if (mounted) {
        AppToast.show(context, message: AppLocalizations.of(context)!.failedToSaveUserData);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return AppScaffold(
        appBar: AppTopBar(
        showBackButton: true,
          title: Text(AppLocalizations.of(context)!.editProfile),
        ),
        body: const Center(child: AppSpinner()),
      );
    }

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(AppLocalizations.of(context)!.editProfile),
      ),
      useSafeArea: true,
      body: Padding(
          padding: const EdgeInsets.all(defaultPadding),
          child: Column(
            children: [
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).colorScheme.surfaceVariant,
                      ),
                      child: _selectedImage != null
                          ? ClipOval(
                              child: Image.file(
                                _selectedImage!,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            )
                          : (_profileImageUrl != null && _profileImageUrl!.isNotEmpty
                              ? ClipOval(
                                  child: NetworkImageWithLoader(
                                    _profileImageUrl!,
                                    radius: 50,
                                  ),
                                )
                              : const Icon(
                                  Icons.person,
                                  size: 50,
                                  color: Colors.grey,
                                )),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: defaultPadding),
              AppTextFormField(
                controller: _nameController,
                labelText: AppLocalizations.of(context)!.name,
                hintText: AppLocalizations.of(context)!.enterYourName,
              ),
              const SizedBox(height: defaultPadding),
              AppTextFormField(
                controller: _emailController,
                labelText: AppLocalizations.of(context)!.emailAddress,
                hintText: AppLocalizations.of(context)!.enterYourEmail,
                enabled: false,
              ),
              const Spacer(),
              _isSaving
                  ? const AppSpinner()
                  : ShadcnPrimaryButton(
                      onPressed: _saveUserData,
                      child: Text(AppLocalizations.of(context)!.save),
                    ),
            ],
          ),
        ),
    );
  }
}
