import 'package:flutter/material.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/route/route_constants.dart';

class DevPreviewHubScreen extends StatefulWidget {
  const DevPreviewHubScreen({
    super.key,
    required this.isBusinessApp,
  });

  final bool isBusinessApp;

  @override
  State<DevPreviewHubScreen> createState() => _DevPreviewHubScreenState();
}

class _DevPreviewHubScreenState extends State<DevPreviewHubScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final allItems = _buildPreviewItems(widget.isBusinessApp);
    final items = query.isEmpty
        ? allItems
        : allItems
            .where(
              (item) =>
                  item.title.toLowerCase().contains(query) ||
                  item.route.toLowerCase().contains(query),
            )
            .toList();

    return AppScaffold(
      appBar: const AppTopBar(
        title: Text('Dev Preview Hub'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              defaultPadding,
              defaultPadding,
              defaultPadding,
              8,
            ),
            child: AppTextField(
              controller: _searchController,
              hintText: 'Search screen by name or route',
              prefixIcon: const Icon(Icons.search),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${items.length} screens',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                defaultPadding,
                0,
                defaultPadding,
                defaultPadding,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return AppCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: AppListTile(
                    title: Text(item.title),
                    subtitle: Text(item.route),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: () {
                      Navigator.of(context).pushNamed(
                        item.route,
                        arguments: item.arguments,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<_PreviewItem> _buildPreviewItems(bool isBusinessApp) {
    final common = <_PreviewItem>[
      const _PreviewItem('Entry Point (App Shell)', entryPointScreenRoute),
      const _PreviewItem('App Onboarding', appOnboardingScreenRoute),
      const _PreviewItem('Onboarding', onboardingScreenRoute),
      const _PreviewItem('Login', logInScreenRoute),
      const _PreviewItem('Sign Up', signUpScreenRoute),
      const _PreviewItem('Password Recovery', passwordRecoveryScreenRoute),
      const _PreviewItem('Home', homeScreenRoute),
      const _PreviewItem('Profile', profileScreenRoute),
      const _PreviewItem('Account', accountScreenRoute),
      const _PreviewItem('User Info', userInfoScreenRoute),
      const _PreviewItem('Conversations', conversationsScreenRoute),
      const _PreviewItem('Notifications', notificationsScreenRoute),
      const _PreviewItem('No Notifications', noNotificationScreenRoute),
      const _PreviewItem('Enable Notifications', enableNotificationScreenRoute),
      const _PreviewItem(
          'Notification Options', notificationOptionsScreenRoute),
      const _PreviewItem('Select Language', selectLanguageScreenRoute),
      const _PreviewItem('Preferences', preferencesScreenRoute),
      const _PreviewItem('Addresses', addressesScreenRoute),
      const _PreviewItem('Bookings', bookingsScreenRoute),
      const _PreviewItem(
        'Booking (Sample Args)',
        bookingScreenRoute,
        arguments: {
          'businessId': 'preview-business',
          'businessName': 'Preview Business',
          'businessImage': null,
        },
      ),
      const _PreviewItem(
        'User Profile (Sample Args)',
        userProfileScreenRoute,
        arguments: {
          'userId': 'preview-user',
          'userName': 'Preview User',
          'userImage': null,
        },
      ),
      const _PreviewItem(
        'Product Details (Sample Args)',
        productDetailsScreenRoute,
        arguments: true,
      ),
      const _PreviewItem('Product Reviews', productReviewsScreenRoute),
    ];

    final clientOnly = <_PreviewItem>[
      const _PreviewItem('Discover', discoverScreenRoute),
      const _PreviewItem('All Recommendations', allRecommendationsScreenRoute),
      const _PreviewItem('Search', searchScreenRoute),
      const _PreviewItem('Bookmark', bookmarkScreenRoute),
      const _PreviewItem('On Sale', onSaleScreenRoute),
      const _PreviewItem('Kids', kidsScreenRoute),
      const _PreviewItem('Wallet', walletScreenRoute),
      const _PreviewItem('Empty Wallet', emptyWalletScreenRoute),
      const _PreviewItem('Cart', cartScreenRoute),
      const _PreviewItem('Orders', ordersScreenRoute),
    ];

    final businessOnly = <_PreviewItem>[
      const _PreviewItem('Business Publish', businessPublishScreenRoute),
      const _PreviewItem(
        'Business Setup Tutorial',
        businessSetupTutorialScreenRoute,
      ),
      const _PreviewItem('My Businesses', myBusinessesScreenRoute),
      const _PreviewItem('My Offers', myOffersScreenRoute),
      const _PreviewItem('Create Offer', createOfferScreenRoute),
      const _PreviewItem('B2B Offers', b2bOffersScreenRoute),
      const _PreviewItem(
        'Create B2B Offer (Sample Args)',
        createB2BOfferScreenRoute,
        arguments: {
          'targetBusinessId': 'target-preview',
          'targetBusinessName': 'Target Preview Business',
          'senderBusinessId': 'sender-preview',
          'senderBusinessName': 'Sender Preview Business',
        },
      ),
      const _PreviewItem(
        'All Partnership Suggestions',
        allPartnershipSuggestionsScreenRoute,
      ),
    ];

    return [
      ...common,
      ...(isBusinessApp ? businessOnly : clientOnly),
    ];
  }
}

class _PreviewItem {
  const _PreviewItem(this.title, this.route, {this.arguments});

  final String title;
  final String route;
  final Object? arguments;
}
