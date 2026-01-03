import 'package:flutter/material.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/models/category_model.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/services/api_service.dart';

class BusinessPublishScreen extends StatefulWidget {
  const BusinessPublishScreen({super.key});

  @override
  State<BusinessPublishScreen> createState() => _BusinessPublishScreenState();
}

class _BusinessPublishScreenState extends State<BusinessPublishScreen> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _websiteController = TextEditingController();
  String? _selectedCategory;
  String? _selectedImageUrl;

  @override
  void dispose() {
    _businessNameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  bool _isPublishing = false;

  Future<void> _publishProductService() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _isPublishing = true;
    });

    try {
      final response = await ApiService.post('/businesses', body: {
        'title': _businessNameController.text,
        'description': _descriptionController.text,
        'category': _selectedCategory!,
        'address': _addressController.text,
        'phone': _phoneController.text,
        'website': _websiteController.text.isNotEmpty ? _websiteController.text : null,
        'image': _selectedImageUrl ?? "https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800&q=80",
      });

      if (mounted) {
        if (response['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.businessPublishedSuccessfully),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true); // Return true to indicate success
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['error'] ?? l10n.failedToSaveUserData),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.errorOccurred}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPublishing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.publishProductService),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(defaultPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.productServiceInformation,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: defaultPadding),
              TextFormField(
                controller: _businessNameController,
                decoration: InputDecoration(
                  labelText: l10n.productServiceName,
                  hintText: l10n.enterProductServiceNameHint,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.pleaseEnterProductServiceName;
                  }
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  labelText: '${l10n.category} *',
                  border: const OutlineInputBorder(),
                ),
                hint: Text(l10n.category),
                items: getDemoCategoriesWithImage(context).map((category) {
                  return DropdownMenuItem<String>(
                    value: category.title,
                    child: Text(category.title),
                  );
                }).toList(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.pleaseSelectCategory;
                  }
                  return null;
                },
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                },
              ),
              const SizedBox(height: defaultPadding),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: l10n.descriptionLabel,
                  hintText: l10n.describeBusinessHint,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.pleaseEnterDescription;
                  }
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding),
              Text(
                l10n.contactInformation,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: defaultPadding),
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: l10n.addressLabel,
                  hintText: l10n.enterAddressHint,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.location_on),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.pleaseEnterAddress;
                  }
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: l10n.phoneLabel,
                  hintText: '+86 21 1234 5678',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.phone),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.pleaseEnterPhone;
                  }
                  return null;
                },
              ),
              const SizedBox(height: defaultPadding),
              TextFormField(
                controller: _websiteController,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: l10n.websiteLabel,
                  hintText: 'https://example.com',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.language),
                ),
              ),
              const SizedBox(height: defaultPadding),
              Text(
                l10n.imageLabel,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: defaultPadding / 2),
              TextFormField(
                onChanged: (value) {
                  setState(() {
                    _selectedImageUrl = value;
                  });
                },
                decoration: InputDecoration(
                  labelText: l10n.imageUrlLabel,
                  hintText: 'https://images.unsplash.com/...',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.image),
                ),
              ),
              if (_selectedImageUrl != null && _selectedImageUrl!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: defaultPadding),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _selectedImageUrl!,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 200,
                          color: Colors.grey[300],
                          child: const Center(
                            child: Icon(Icons.error, size: 50),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              const SizedBox(height: defaultPadding * 2),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isPublishing ? null : _publishProductService,
                  child: _isPublishing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                        )
                      : Text(
                    l10n.publish,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

