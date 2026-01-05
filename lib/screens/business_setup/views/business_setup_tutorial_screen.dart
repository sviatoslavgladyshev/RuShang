import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/user_service.dart';
import 'package:shop/services/auth_api_service.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/services/image_upload_service.dart';
import 'package:shop/services/google_places_service.dart';
import 'package:shop/screens/auth/views/components/custom_phone_input.dart';
import 'package:shop/components/custom_country_picker.dart';
import 'package:shop/utils/phone_formatter.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/models/category_model.dart';
import 'package:image_picker/image_picker.dart';

class BusinessSetupTutorialScreen extends StatefulWidget {
  const BusinessSetupTutorialScreen({super.key});

  @override
  State<BusinessSetupTutorialScreen> createState() => _BusinessSetupTutorialScreenState();
}

class _BusinessSetupTutorialScreenState extends State<BusinessSetupTutorialScreen> {
  final TextEditingController _businessAddressController = TextEditingController();
  final TextEditingController _businessPhoneController = TextEditingController();
  final TextEditingController _businessWebsiteController = TextEditingController();
  
  String? _businessCategory;
  String? _businessImageUrl;
  File? _selectedBusinessImage;
  Country? _businessPhoneCountry;
  String? _businessPhoneCountryCode;
  bool _isLoading = false;
  
  // Google Places Autocomplete
  List<PlacePrediction> _addressPredictions = [];
  bool _isLoadingAddress = false;
  Timer? _addressDebounce;
  bool _isSelectingAddress = false;

  @override
  void initState() {
    super.initState();
    // Initialize business phone country to China (default)
    _businessPhoneCountry = Country(name: 'China', code: 'CN', dialCode: '+86');
    _businessPhoneCountryCode = '+86';
    _loadExistingData();
  }

  Future<void> _loadExistingData() async {
    try {
      final userData = await UserService.getUserData();
      final businessId = userData?['businessId'] as String?;
      
      // Pre-fill profile image from user data
      setState(() {
        _businessImageUrl = userData?['profileImageUrl'] as String?;
      });
      
      // If business exists, load its data
      if (businessId != null && businessId.isNotEmpty) {
        final business = await BusinessService.getBusinessById(businessId);
        if (business != null) {
          setState(() {
            _businessCategory = business.category;
            if (business.address != null && business.address!.isNotEmpty) {
              _businessAddressController.text = business.address!;
            }
            if (business.phone != null && business.phone!.isNotEmpty) {
              // Parse phone number to extract country code and number
              final phone = business.phone!;
              if (phone.startsWith('+')) {
                // Try to extract country code
                for (int i = 1; i <= 4; i++) {
                  if (phone.length > i) {
                    final potentialCode = phone.substring(0, i + 1);
                    // Simple check - you might want to improve this
                    if (potentialCode == '+86') {
                      _businessPhoneCountryCode = '+86';
                      _businessPhoneCountry = Country(name: 'China', code: 'CN', dialCode: '+86');
                      _businessPhoneController.text = phone.substring(i + 1);
                      break;
                    }
                  }
                }
                if (_businessPhoneController.text.isEmpty) {
                  _businessPhoneController.text = phone;
                }
              } else {
                _businessPhoneController.text = phone;
              }
            }
            if (business.website != null && business.website!.isNotEmpty) {
              _businessWebsiteController.text = business.website!;
            }
            if (business.image != null && business.image!.isNotEmpty) {
              _businessImageUrl = business.image;
            }
          });
        }
      }
    } catch (e) {
      print('Error loading existing data: $e');
    }
  }

  @override
  void dispose() {
    _businessAddressController.dispose();
    _businessPhoneController.dispose();
    _businessWebsiteController.dispose();
    _addressDebounce?.cancel();
    super.dispose();
  }

  Future<void> _onAddressChanged(String query) async {
    if (_isSelectingAddress) return;
    
    _addressDebounce?.cancel();
    
    if (query.isEmpty) {
      setState(() {
        _addressPredictions = [];
        _isLoadingAddress = false;
      });
      return;
    }

    if (query.length < 3) {
      setState(() {
        _addressPredictions = [];
        _isLoadingAddress = false;
      });
      return;
    }

    setState(() {
      _isLoadingAddress = true;
    });

    _addressDebounce = Timer(const Duration(milliseconds: 500), () async {
      if (_isSelectingAddress || !mounted) return;
      
      final predictions = await GooglePlacesService.getAutocompletePredictions(
        query,
        language: Localizations.localeOf(context).languageCode,
      );
      
      final validPredictions = predictions.where((p) => 
        p.mainText.isNotEmpty && 
        p.description.isNotEmpty &&
        p.placeId.isNotEmpty
      ).toList();
      
      if (mounted && !_isSelectingAddress) {
        setState(() {
          _addressPredictions = validPredictions;
          _isLoadingAddress = false;
        });
      }
    });
  }

  Future<void> _selectAddress(PlacePrediction prediction) async {
    _addressDebounce?.cancel();
    _isSelectingAddress = true;
    
    setState(() {
      _addressPredictions = [];
      _isLoadingAddress = false;
    });

    final details = await GooglePlacesService.getPlaceDetails(prediction.placeId);
    final selectedAddress = details?.formattedAddress ?? prediction.description;
    
    if (mounted) {
      _businessAddressController.text = selectedAddress;
      _businessAddressController.selection = TextSelection.fromPosition(
        TextPosition(offset: selectedAddress.length),
      );
      
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _isSelectingAddress = false;
        }
      });
    } else {
      _isSelectingAddress = false;
    }
  }

  void _showCategoryPicker() {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(defaultBorderRadious * 2)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(defaultPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n?.selectCategory ?? 'Select Category',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: defaultPadding),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: getDemoCategoriesWithImage(context).length,
                  itemBuilder: (context, index) {
                    final category = getDemoCategoriesWithImage(context)[index];
                    return ListTile(
                      title: Text(category.title),
                      onTap: () {
                        setState(() {
                          _businessCategory = category.title;
                        });
                        Navigator.pop(context);
                      },
                      selected: _businessCategory == category.title,
                    );
                  },
                ),
              ),
              const SizedBox(height: defaultPadding),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickBusinessImage(ImageSource source) async {
    try {
      final File? image = await ImageUploadService.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedBusinessImage = image;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.failedToPickImage),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _handleComplete() async {
    if (_isLoading) return;
    
    final l10n = AppLocalizations.of(context);
    
    if (_businessCategory == null || _businessCategory!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n?.pleaseSelectCategory ?? 'Please select a category'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final userData = await UserService.getUserData();
      final businessName = userData?['businessName'] as String? ?? '';
      final email = userData?['email'] as String? ?? user.email ?? '';
      final phone = userData?['phone'] as String?;

      if (businessName.isEmpty) {
        throw Exception('Business name is required');
      }

      // Upload business image if selected
      String? uploadedImageUrl = _businessImageUrl;
      if (_selectedBusinessImage != null) {
        uploadedImageUrl = await ImageUploadService.uploadProfileImage(_selectedBusinessImage!);
      }

      final businessId = userData?['businessId'] as String?;
      
      Map<String, dynamic> response;
      
      // If business already exists, update it; otherwise register new
      if (businessId != null && businessId.isNotEmpty) {
        // Update existing business
        response = await BusinessService.updateBusiness(
          businessId: businessId,
          category: _businessCategory!,
          description: null,
          address: _businessAddressController.text.isNotEmpty 
              ? _businessAddressController.text 
              : null,
          phone: _businessPhoneController.text.isNotEmpty 
              ? (_businessPhoneCountryCode != null 
                  ? '$_businessPhoneCountryCode${PhoneFormatter.unformatPhoneNumber(_businessPhoneController.text)}'
                  : _businessPhoneController.text)
              : null,
          website: _businessWebsiteController.text.isNotEmpty 
              ? _businessWebsiteController.text 
              : null,
          image: uploadedImageUrl,
        );
        
        // Also update tutorialCompleted flag
        if (response['success'] == true) {
          await UserService.saveUserData(
            firstName: businessName,
            language: Localizations.localeOf(context).languageCode,
            additionalData: {
              'tutorialCompleted': true,
            },
          );
        }
      } else {
        // Register new business via API
        response = await AuthApiService.registerBusiness(
          email: email,
          firstName: businessName,
          lastName: null,
          phone: phone,
          businessName: businessName,
          businessCategory: _businessCategory!,
          businessDescription: null,
          businessAddress: _businessAddressController.text.isNotEmpty 
              ? _businessAddressController.text 
              : null,
          businessPhone: _businessPhoneController.text.isNotEmpty 
              ? (_businessPhoneCountryCode != null 
                  ? '$_businessPhoneCountryCode${PhoneFormatter.unformatPhoneNumber(_businessPhoneController.text)}'
                  : _businessPhoneController.text)
              : null,
          businessWebsite: _businessWebsiteController.text.isNotEmpty 
              ? _businessWebsiteController.text 
              : null,
          businessImage: uploadedImageUrl,
        );
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }

      if (response['success'] == true) {
        // Check if we can pop (came from profile) or need to navigate to entry point (came from auth check)
        if (mounted) {
          if (Navigator.canPop(context)) {
            // Came from profile, pop back
            Navigator.pop(context, true);
          } else {
            // Came from auth check, navigate to entry point
            Navigator.pushNamedAndRemoveUntil(
              context,
              entryPointScreenRoute,
              (route) => false,
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['error'] ?? (l10n?.failedToSaveUserData ?? 'Failed to complete business setup')),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.completeBusinessSetup),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            // Category
            TextFormField(
              readOnly: true,
              onTap: _showCategoryPicker,
              controller: TextEditingController(text: _businessCategory ?? ''),
              decoration: InputDecoration(
                labelText: '${l10n.category ?? 'Category'} *',
                hintText: l10n.selectCategory ?? 'Select category',
                suffixIcon: const Icon(Icons.arrow_drop_down),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                ),
              ),
            ),
            const SizedBox(height: defaultPadding),
            
            // Address
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _businessAddressController,
                  onChanged: _onAddressChanged,
                  decoration: InputDecoration(
                    labelText: l10n.addressLabel ?? 'Address',
                    hintText: l10n.enterAddressHint ?? 'Enter business address',
                    prefixIcon: const Icon(Icons.location_on),
                    suffixIcon: _isLoadingAddress
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: Padding(
                              padding: EdgeInsets.all(12.0),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(defaultBorderRadious),
                    ),
                  ),
                ),
                if (_addressPredictions.isNotEmpty)
                  Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(defaultBorderRadious),
                    child: Container(
                      margin: const EdgeInsets.only(top: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        border: Border.all(
                          color: Theme.of(context).dividerColor,
                        ),
                        borderRadius: BorderRadius.circular(defaultBorderRadious),
                      ),
                      constraints: const BoxConstraints(maxHeight: 300),
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemCount: _addressPredictions.length,
                        itemBuilder: (context, index) {
                          final prediction = _addressPredictions[index];
                          if (prediction.mainText.isEmpty || 
                              prediction.description.isEmpty ||
                              prediction.placeId.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return InkWell(
                            onTap: () => _selectAddress(prediction),
                            child: ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 0,
                              ),
                              visualDensity: VisualDensity.compact,
                              minVerticalPadding: 0,
                              leading: const Icon(Icons.location_on, size: 20),
                              title: Text(
                                prediction.mainText,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              subtitle: prediction.secondaryText.isNotEmpty
                                  ? Text(
                                      prediction.secondaryText,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: defaultPadding),
            
            // Business Phone
            CustomPhoneInput(
              controller: _businessPhoneController,
              initialCountryCode: 'CN',
              hintText: l10n.enterPhoneNumber ?? 'Enter phone number',
              onCountryChanged: (country) {
                setState(() {
                  _businessPhoneCountry = country;
                  _businessPhoneCountryCode = country.dialCode;
                });
              },
            ),
            const SizedBox(height: defaultPadding),
            
            // Website
            TextFormField(
              controller: _businessWebsiteController,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: l10n.websiteLabel ?? 'Website',
                hintText: 'https://example.com',
                prefixIcon: const Icon(Icons.language),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(defaultBorderRadious),
                ),
              ),
            ),
            const SizedBox(height: defaultPadding),
            
            // Business Logo
            Text(
              l10n.businessLogo ?? 'Business Logo',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: defaultPadding / 2),
            Center(
              child: GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (context) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.photo_library),
                          title: const Text('Choose from Gallery'),
                          onTap: () {
                            Navigator.pop(context);
                            _pickBusinessImage(ImageSource.gallery);
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.camera_alt),
                          title: const Text('Take a Picture'),
                          onTap: () {
                            Navigator.pop(context);
                            _pickBusinessImage(ImageSource.camera);
                          },
                        ),
                      ],
                    ),
                  );
                },
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: _selectedBusinessImage != null
                      ? ClipOval(
                          child: Image.file(
                            _selectedBusinessImage!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : (_businessImageUrl != null && _businessImageUrl!.isNotEmpty
                          ? ClipOval(
                              child: Image.network(
                                _businessImageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(Icons.business, size: 50);
                                },
                              ),
                            )
                          : const Icon(Icons.business, size: 50)),
                ),
              ),
            ),
            const SizedBox(height: defaultPadding * 2),
            
            // Complete Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleComplete,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.completeRegistration),
              ),
            ),
            const SizedBox(height: defaultPadding),
            
            // Complete Later Button
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: _isLoading ? null : () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    entryPointScreenRoute,
                    (route) => false,
                  );
                },
                child: Text(l10n.completeLater),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

