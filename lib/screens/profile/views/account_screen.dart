import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shop/constants.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/services/user_service.dart';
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
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await UserService.getUserData();
      setState(() {
        _userData = userData;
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
    final firstName = _userData?['firstName'] as String? ?? 'User';
    final lastName = _userData?['lastName'] as String? ?? '';
    final email = _userData?['email'] as String? ?? user?.email ?? '';
    final phone = _userData?['phone'] as String? ?? '';
    final profileImageUrl = _userData?['profileImageUrl'] as String?;
    final accountType = _userData?['accountType'] as String? ?? 'individual';
    final isBusiness = accountType == 'business' || AccountTypeManager.isBusiness();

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
                          backgroundImage: profileImageUrl != null && profileImageUrl.isNotEmpty
                              ? NetworkImage(profileImageUrl)
                              : null,
                          child: profileImageUrl == null || profileImageUrl.isEmpty
                              ? Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Theme.of(context).textTheme.bodySmall?.color,
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: primaryColor,
                            child: IconButton(
                              icon: const Icon(Icons.edit, color: whiteColor, size: 20),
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
                  
                  // Account Type Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isBusiness ? primaryColor.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isBusiness ? l10n.business : l10n.individual,
                      style: TextStyle(
                        color: isBusiness ? primaryColor : Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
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
                            label: l10n.fullName,
                            value: '$firstName ${lastName.isNotEmpty ? lastName : ""}'.trim(),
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
