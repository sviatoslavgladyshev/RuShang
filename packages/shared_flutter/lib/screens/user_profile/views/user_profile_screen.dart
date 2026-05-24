import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/components/online_status_indicator.dart';
import 'package:expandly/screens/profile/views/components/profile_card.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/services/user_service.dart';
import 'package:expandly/services/presence_service.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;
  final String? userName;
  final String? userImage;

  const UserProfileScreen({
    super.key,
    required this.userId,
    this.userName,
    this.userImage,
  });

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await UserService.getUserDataById(widget.userId);
      if (mounted) {
        setState(() {
          _userData = userData;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final displayName =
        _userData?['firstName'] as String? ?? widget.userName ?? 'User';
    final email = _userData?['email'] as String? ?? '';
    final profileImageUrl =
        _userData?['profileImageUrl'] as String? ?? widget.userImage ?? '';

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(l10n.profile),
      ),
      body: _isLoading
          ? const Center(child: AppSpinner())
          : ListView(
              children: [
                ProfileCard(
                  name: displayName,
                  email: email,
                  imageSrc: profileImageUrl,
                  proLableText: "",
                  isPro: false,
                  isShowHi: false,
                  press: () {
                    // Profile card is not editable for other users
                  },
                ),
                Padding(
                  padding: const EdgeInsets.all(defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.status,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: defaultPadding / 2),
                      StreamBuilder<OnlineStatus?>(
                        stream: PresenceService.streamUserOnlineStatus(
                            widget.userId),
                        builder: (context, snapshot) {
                          final status = snapshot.data;
                          return Row(
                            children: [
                              OnlineStatusIndicator.fromStatus(
                                status: status ??
                                    OnlineStatus(
                                        isOnline: false, lastSeenAt: null),
                                size: 16,
                              ),
                              const SizedBox(width: defaultPadding / 2),
                              Text(
                                status?.lastSeenText ?? 'Offline',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
