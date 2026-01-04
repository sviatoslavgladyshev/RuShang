import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/user_service.dart';
import 'package:shop/services/business_service.dart';
import 'package:shop/models/product_model.dart';
import 'package:shop/components/network_image_with_loader.dart';
import 'package:shop/route/screen_export.dart';
import 'package:shop/utils/account_type_manager.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  Map<String, dynamic>? _userData;
  BusinessModel? _businessData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await UserService.getUserData();
      final isBusiness = userData?['accountType'] == 'business' || AccountTypeManager.isBusiness();
      
      // For business accounts, fetch the full business information
      BusinessModel? businessData;
      String? businessLogoUrl;
      if (isBusiness) {
        final businessId = userData?['businessId'] as String?;
        if (businessId != null) {
          try {
            final business = await BusinessService.getBusinessById(businessId);
            if (business != null) {
              businessData = business;
              businessLogoUrl = business.image;
            }
          } catch (e) {
            print('Error fetching business data: $e');
          }
        }
      }
      
      setState(() {
        _userData = userData;
        _businessData = businessData;
        // For business accounts, use business logo if available, otherwise use profileImageUrl
        if (isBusiness && businessLogoUrl != null && businessLogoUrl!.isNotEmpty) {
          _userData?['profileImageUrl'] = businessLogoUrl;
        }
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading user data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = FirebaseAuth.instance.currentUser;
    final accountType = _userData?['accountType'] as String? ?? 'individual';
    final isBusiness = accountType == 'business' || AccountTypeManager.isBusiness();
    // For business accounts, use businessName; for individual, use firstName/lastName
    final displayName = isBusiness
        ? (_userData?['businessName'] as String? ?? 'Business')
        : '${_userData?['firstName'] as String? ?? 'User'} ${_userData?['lastName'] as String? ?? ''}'.trim();
    final email = _userData?['email'] as String? ?? user?.email ?? '';
    final phone = _userData?['phone'] as String? ?? '';
    final profileImageUrl = _userData?['profileImageUrl'] as String?;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.account),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                children: [
                  // Profile Image
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 60,
                          backgroundColor: Theme.of(context).dividerColor,
                          child: profileImageUrl != null && profileImageUrl.isNotEmpty
                              ? ClipOval(
                                  child: CachedNetworkImage(
                                    imageUrl: profileImageUrl,
                                    fit: BoxFit.cover,
                                    width: 120,
                                    height: 120,
                                    placeholder: (context, url) => Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                    errorWidget: (context, url, error) => Icon(
                                      Icons.person,
                                      size: 60,
                                      color: Theme.of(context).textTheme.bodySmall?.color,
                                    ),
                                  ),
                                )
                              : Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Theme.of(context).textTheme.bodySmall?.color,
                                ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: primaryColor,
                            child: IconButton(
                              icon: const Icon(Icons.camera_alt, color: whiteColor, size: 20),
                              onPressed: () async {
                                final result = await Navigator.pushNamed(context, userInfoScreenRoute);
                                if (result == true && mounted) {
                                  _loadUserData();
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: defaultPadding * 2),

                  // Account Information
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(defaultPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.accountInformation,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: defaultPadding),
                          _InfoRow(
                            icon: Icons.person_outline,
                            label: isBusiness ? l10n.businessName : l10n.fullName,
                            value: displayName,
                          ),
                          const SizedBox(height: defaultPadding / 2),
                          _InfoRow(
                            icon: Icons.email_outlined,
                            label: l10n.emailAddress,
                            value: email,
                          ),
                          if (phone.isNotEmpty) ...[
                            const SizedBox(height: defaultPadding / 2),
                            _InfoRow(
                              icon: Icons.phone_outlined,
                              label: l10n.phoneNumber,
                              value: phone,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  
                  // Business Information (only for business accounts)
                  if (isBusiness && _businessData != null) ...[
                    const SizedBox(height: defaultPadding),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(defaultPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.businessInformation ?? 'Business Information',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: defaultPadding),
                            if (_businessData?.category != null && _businessData!.category.isNotEmpty) ...[
                              _InfoRow(
                                icon: Icons.category_outlined,
                                label: l10n.category ?? 'Category',
                                value: _businessData!.category,
                              ),
                              const SizedBox(height: defaultPadding / 2),
                            ],
                            if (_businessData?.address != null && _businessData!.address!.isNotEmpty) ...[
                              _InfoRow(
                                icon: Icons.location_on_outlined,
                                label: l10n.addressLabel ?? 'Address',
                                value: _businessData!.address!,
                              ),
                              const SizedBox(height: defaultPadding / 2),
                            ],
                            if (_businessData?.phone != null && _businessData!.phone!.isNotEmpty) ...[
                              _InfoRow(
                                icon: Icons.phone_outlined,
                                label: l10n.phoneNumber,
                                value: _businessData!.phone!,
                              ),
                              const SizedBox(height: defaultPadding / 2),
                            ],
                            if (_businessData?.website != null && _businessData!.website!.isNotEmpty) ...[
                              _InfoRow(
                                icon: Icons.language_outlined,
                                label: l10n.websiteLabel ?? 'Website',
                                value: _businessData!.website!,
                              ),
                              const SizedBox(height: defaultPadding / 2),
                            ],
                            if (_businessData?.description != null && _businessData!.description.isNotEmpty) ...[
                              _InfoRow(
                                icon: Icons.description_outlined,
                                label: l10n.description ?? 'Description',
                                value: _businessData!.description,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: defaultPadding),
                  
                  // Edit Profile Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.pushNamed(context, userInfoScreenRoute);
                        if (result == true && mounted) {
                          _loadUserData();
                        }
                      },
                      icon: const Icon(Icons.edit),
                      label: Text(l10n.editProfile),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).textTheme.bodySmall?.color),
        const SizedBox(width: defaultPadding / 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
