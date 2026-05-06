import 'package:flutter/material.dart';
import 'package:expandly/app/product_context.dart';
import 'package:expandly/components/app_toast.dart';
import 'package:expandly/components/custom_ui.dart';
import 'package:expandly/constants.dart';
import 'package:expandly/dev_preview.dart';
import 'package:expandly/entry_point.dart';
import 'package:expandly/models/product_model.dart';
import 'package:expandly/route/custom_page_route.dart';
import 'package:expandly/route/screen_export.dart';
import 'package:expandly/screens/booking/views/booking_screen.dart';
import 'package:expandly/screens/bookings/views/booking_check_in_scanner_screen.dart';
import 'package:expandly/screens/bookings/views/booking_details_screen.dart';
import 'package:expandly/screens/messages/views/chat_screen.dart';
import 'package:expandly/screens/messages/views/conversations_screen.dart';
import 'package:expandly/screens/messages/views/start_chat_screen.dart';
import 'package:expandly/screens/offers/views/create_offer_screen.dart';
import 'package:expandly/screens/offers/views/my_offers_screen.dart';
import 'package:expandly/services/availability_service.dart';
import 'package:expandly/services/business_offer_service.dart';
import 'package:expandly/services/business_service_catalog_service.dart';
import 'package:expandly/services/coupon_service.dart';
import 'package:expandly/services/service_request_service.dart';

enum _PreviewKind { screen, model }

enum _PreviewAudience { client, business, shared }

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
  String _filter = 'all';
  bool _didOpenCodeTarget = false;

  @override
  void initState() {
    super.initState();
    if (_hasCodeTarget) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openCodeTarget();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final allItems = _buildPreviewItems();
    final items = allItems.where((item) {
      final matchesFilter = switch (_filter) {
        'client' => item.audience == _PreviewAudience.client,
        'business' => item.audience == _PreviewAudience.business,
        'shared' => item.audience == _PreviewAudience.shared,
        'models' => item.kind == _PreviewKind.model,
        _ => true,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          item.route.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);
    }).toList();

    return AppScaffold(
      appBar: AppTopBar(
        title: const Text('Dev Preview Hub'),
        actions: [
          _ModeBadge(isBusinessApp: widget.isBusinessApp),
        ],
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
              hintText: 'Search screens, models, or routes',
              prefixIcon: const Icon(Icons.search),
              onChanged: (_) => setState(() {}),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
              children: [
                _FilterChip(
                    label: 'All',
                    value: 'all',
                    selected: _filter,
                    onSelected: _setFilter),
                _FilterChip(
                    label: 'Client',
                    value: 'client',
                    selected: _filter,
                    onSelected: _setFilter),
                _FilterChip(
                    label: 'Business',
                    value: 'business',
                    selected: _filter,
                    onSelected: _setFilter),
                _FilterChip(
                    label: 'Shared',
                    value: 'shared',
                    selected: _filter,
                    onSelected: _setFilter),
                _FilterChip(
                    label: 'Models',
                    value: 'models',
                    selected: _filter,
                    onSelected: _setFilter),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              defaultPadding,
              8,
              defaultPadding,
              8,
            ),
            child: Row(
              children: [
                Text(
                  '${items.length} previews',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                Text(
                  'Direct UI entry points',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                ),
              ],
            ),
          ),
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
                    title: Row(
                      children: [
                        Expanded(child: Text(item.title)),
                        _AudienceBadge(audience: item.audience),
                        const SizedBox(width: 6),
                        _KindBadge(kind: item.kind),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('${item.route}\n${item.description}'),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: () => _openPreview(item),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _setFilter(String value) {
    setState(() => _filter = value);
  }

  bool get _hasCodeTarget {
    return configuredDevPreviewName.isNotEmpty || devPreviewComponentEnabled;
  }

  Future<void> _openCodeTarget() async {
    if (_didOpenCodeTarget) return;
    _didOpenCodeTarget = true;

    final targetName = configuredDevPreviewName.isNotEmpty
        ? configuredDevPreviewName
        : devPreviewComponentTitle;
    final item = _findPreviewItem(targetName, _buildPreviewItems());

    if (item == null) {
      _searchController.text = targetName;
      setState(() {});
      AppToast.show(
        context,
        message: 'No dev preview matches "$targetName".',
      );
      return;
    }

    await _openPreview(item);
  }

  Future<void> _openPreview(_PreviewItem item) async {
    final previous = ProductContext.current;
    ProductContext.configure(item.product);

    await Navigator.of(context).push(
      createCustomPageRoute(
        child: _PreviewShell(item: item),
        settings: RouteSettings(name: '/dev_preview/${item.route}'),
      ),
    );

    ProductContext.configure(previous);
  }

  _PreviewItem? _findPreviewItem(String targetName, List<_PreviewItem> items) {
    final normalizedTarget = _normalizePreviewLookup(targetName);
    if (normalizedTarget.isEmpty) return null;

    for (final item in items) {
      if (_normalizePreviewLookup(item.title) == normalizedTarget ||
          _normalizePreviewLookup(item.route) == normalizedTarget) {
        return item;
      }
    }

    for (final item in items) {
      if (_normalizePreviewLookup(item.title).contains(normalizedTarget) ||
          _normalizePreviewLookup(item.route).contains(normalizedTarget)) {
        return item;
      }
    }

    return null;
  }

  String _normalizePreviewLookup(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[\s_\-#/]+'), '');
  }

  List<_PreviewItem> _buildPreviewItems() {
    final sampleRequest = _sampleServiceRequest();
    return [
      if (devPreviewComponentEnabled)
        _PreviewItem.screen(
          title: devPreviewComponentTitle,
          route: 'code/component',
          audience: devPreviewComponentProduct == RuShangProduct.business
              ? _PreviewAudience.business
              : _PreviewAudience.client,
          product: devPreviewComponentProduct,
          description: 'Component returned from buildDevPreviewComponent().',
          builder: (_) => const _CodeComponentPreviewScreen(
            title: devPreviewComponentTitle,
          ),
        ),
      _PreviewItem.screen(
        title: 'Entry Point App Shell (Client)',
        route: '$entryPointScreenRoute#client',
        audience: _PreviewAudience.client,
        product: RuShangProduct.client,
        builder: (_) => const EntryPoint(),
      ),
      _PreviewItem.screen(
        title: 'Entry Point App Shell (Business)',
        route: '$entryPointScreenRoute#business',
        audience: _PreviewAudience.business,
        product: RuShangProduct.business,
        builder: (_) => const EntryPoint(),
      ),
      _PreviewItem.screen(
        title: 'App Onboarding',
        route: appOnboardingScreenRoute,
        audience: _PreviewAudience.shared,
        builder: (_) => const AppOnboardingScreen(),
      ),
      _PreviewItem.screen(
        title: 'Onboarding',
        route: onboardingScreenRoute,
        audience: _PreviewAudience.shared,
        builder: (_) => const OnboardingScreen(),
      ),
      _PreviewItem.screen(
        title: 'Login (Client)',
        route: '$logInScreenRoute#client',
        audience: _PreviewAudience.client,
        product: RuShangProduct.client,
        builder: (_) => const LoginScreen(),
      ),
      _PreviewItem.screen(
        title: 'Login (Business)',
        route: '$logInScreenRoute#business',
        audience: _PreviewAudience.business,
        product: RuShangProduct.business,
        builder: (_) => const LoginScreen(),
      ),
      _PreviewItem.screen(
        title: 'Sign Up (Business)',
        route: '$signUpScreenRoute#business',
        audience: _PreviewAudience.business,
        product: RuShangProduct.business,
        builder: (_) => const SignUpScreen(),
      ),
      _PreviewItem.screen(
        title: 'Sign Up (Business · Step 2)',
        route: '$signUpScreenRoute#business_step2',
        audience: _PreviewAudience.business,
        product: RuShangProduct.business,
        description: 'Forces signup business details step for UI tuning.',
        previewArgs: const {'step': '2', 'mock': 'true'},
        builder: (_) => const SignUpScreen(),
      ),
      _PreviewItem.screen(
        title: 'Password Recovery',
        route: passwordRecoveryScreenRoute,
        audience: _PreviewAudience.shared,
        builder: (_) => const PasswordRecoveryScreen(),
      ),
      _PreviewItem.screen(
        title: 'Home (Client)',
        route: '$homeScreenRoute#client',
        audience: _PreviewAudience.client,
        product: RuShangProduct.client,
        builder: (_) => const HomeScreen(),
      ),
      _PreviewItem.screen(
        title: 'Home (Business)',
        route: '$homeScreenRoute#business',
        audience: _PreviewAudience.business,
        product: RuShangProduct.business,
        builder: (_) => const HomeScreen(),
      ),
      _PreviewItem.screen(
        title: 'Profile (Client)',
        route: '$profileScreenRoute#client',
        audience: _PreviewAudience.client,
        product: RuShangProduct.client,
        builder: (_) => const ProfileScreen(),
      ),
      _PreviewItem.screen(
        title: 'Profile (Business)',
        route: '$profileScreenRoute#business',
        audience: _PreviewAudience.business,
        product: RuShangProduct.business,
        builder: (_) => const ProfileScreen(),
      ),
      _PreviewItem.screen(
        title: 'Account (Client)',
        route: '$accountScreenRoute#client',
        audience: _PreviewAudience.client,
        product: RuShangProduct.client,
        builder: (_) => const AccountScreen(),
      ),
      _PreviewItem.screen(
        title: 'Account (Business)',
        route: '$accountScreenRoute#business',
        audience: _PreviewAudience.business,
        product: RuShangProduct.business,
        builder: (_) => const AccountScreen(),
      ),
      _PreviewItem.screen(
        title: 'User Info',
        route: userInfoScreenRoute,
        audience: _PreviewAudience.shared,
        builder: (_) => const UserInfoScreen(),
      ),
      _PreviewItem.screen(
        title: 'User Profile',
        route: userProfileScreenRoute,
        audience: _PreviewAudience.shared,
        description: 'Uses preview user arguments.',
        builder: (_) => const UserProfileScreen(
          userId: 'preview-user',
          userName: 'Preview User',
        ),
      ),
      _PreviewItem.screen(
        title: 'Conversations',
        route: conversationsScreenRoute,
        audience: _PreviewAudience.shared,
        builder: (_) => const ConversationsScreen(),
      ),
      _PreviewItem.screen(
        title: 'Chat',
        route: chatScreenRoute,
        audience: _PreviewAudience.shared,
        description: 'Uses a preview chat id and participant.',
        builder: (_) => const ChatScreen(
          chatId: 'preview-chat',
          otherName: 'Preview Contact',
          otherId: 'preview-other',
          isBusiness: false,
        ),
      ),
      _PreviewItem.screen(
        title: 'Start Chat',
        route: startChatScreenRoute,
        audience: _PreviewAudience.shared,
        description: 'Uses a preview business target.',
        builder: (_) => const StartChatScreen(
          businessId: 'preview-business',
          businessName: '',
          businessOwnerId: 'preview-owner',
        ),
      ),
      _PreviewItem.screen(
        title: 'Notifications',
        route: notificationsScreenRoute,
        audience: _PreviewAudience.shared,
        builder: (_) => const NotificationsScreen(),
      ),
      _PreviewItem.screen(
        title: 'No Notifications',
        route: noNotificationScreenRoute,
        audience: _PreviewAudience.shared,
        builder: (_) => const NoNotificationScreen(),
      ),
      _PreviewItem.screen(
        title: 'Enable Notifications',
        route: enableNotificationScreenRoute,
        audience: _PreviewAudience.shared,
        builder: (_) => const EnableNotificationScreen(),
      ),
      _PreviewItem.screen(
        title: 'Notification Options',
        route: notificationOptionsScreenRoute,
        audience: _PreviewAudience.shared,
        builder: (_) => const NotificationOptionsScreen(),
      ),
      _PreviewItem.screen(
        title: 'Select Language',
        route: selectLanguageScreenRoute,
        audience: _PreviewAudience.shared,
        builder: (_) => const SelectLanguageScreen(),
      ),
      _PreviewItem.screen(
        title: 'Preferences',
        route: preferencesScreenRoute,
        audience: _PreviewAudience.shared,
        builder: (_) => const PreferencesScreen(),
      ),
      _PreviewItem.screen(
        title: 'Addresses',
        route: addressesScreenRoute,
        audience: _PreviewAudience.shared,
        builder: (_) => const AddressesScreen(),
      ),
      _PreviewItem.screen(
        title: 'Bookings',
        route: bookingsScreenRoute,
        audience: _PreviewAudience.shared,
        builder: (_) => const BookingsScreen(),
      ),
      _PreviewItem.screen(
        title: 'Booking Details',
        route: bookingDetailsScreenRoute,
        audience: _PreviewAudience.shared,
        description: 'Uses a complete sample ServiceRequestModel.',
        builder: (_) => BookingDetailsScreen(request: sampleRequest),
      ),
      _PreviewItem.screen(
        title: 'Booking Check-In Scanner',
        route: 'booking_check_in_scanner',
        audience: _PreviewAudience.business,
        builder: (_) => const BookingCheckInScannerScreen(),
      ),
      _PreviewItem.screen(
        title: 'Booking Flow',
        route: bookingScreenRoute,
        audience: _PreviewAudience.client,
        builder: (_) => const BookingScreen(
          businessId: 'preview-business',
          businessName: 'Preview Business',
        ),
      ),
      _PreviewItem.screen(
        title: 'Product Details',
        route: productDetailsScreenRoute,
        audience: _PreviewAudience.client,
        builder: (_) => const ProductDetailsScreen(
          isProductAvailable: true,
          businessId: 'preview-business',
        ),
      ),
      _PreviewItem.screen(
        title: 'Product Reviews',
        route: productReviewsScreenRoute,
        audience: _PreviewAudience.client,
        builder: (_) =>
            const ProductReviewsScreen(businessId: 'preview-business'),
      ),
      _PreviewItem.screen(
        title: 'Discover',
        route: discoverScreenRoute,
        audience: _PreviewAudience.client,
        builder: (_) => const DiscoverScreen(),
      ),
      _PreviewItem.screen(
        title: 'All Recommendations',
        route: allRecommendationsScreenRoute,
        audience: _PreviewAudience.client,
        builder: (_) => const AllRecommendationsScreen(),
      ),
      _PreviewItem.screen(
        title: 'Search',
        route: searchScreenRoute,
        audience: _PreviewAudience.client,
        builder: (_) => const SearchScreen(),
      ),
      _PreviewItem.screen(
        title: 'Bookmark',
        route: bookmarkScreenRoute,
        audience: _PreviewAudience.client,
        builder: (_) => const BookmarkScreen(),
      ),
      _PreviewItem.screen(
        title: 'On Sale',
        route: onSaleScreenRoute,
        audience: _PreviewAudience.client,
        builder: (_) => const OnSaleScreen(),
      ),
      _PreviewItem.screen(
        title: 'Kids',
        route: kidsScreenRoute,
        audience: _PreviewAudience.client,
        builder: (_) => const KidsScreen(),
      ),
      _PreviewItem.screen(
        title: 'Wallet',
        route: walletScreenRoute,
        audience: _PreviewAudience.client,
        builder: (_) => const WalletScreen(),
      ),
      _PreviewItem.screen(
        title: 'Empty Wallet',
        route: emptyWalletScreenRoute,
        audience: _PreviewAudience.client,
        builder: (_) => const EmptyWalletScreen(),
      ),
      _PreviewItem.screen(
        title: 'Cart',
        route: cartScreenRoute,
        audience: _PreviewAudience.client,
        builder: (_) => const CartScreen(),
      ),
      _PreviewItem.screen(
        title: 'Orders',
        route: ordersScreenRoute,
        audience: _PreviewAudience.client,
        builder: (_) => const OrdersScreen(),
      ),
      _PreviewItem.screen(
        title: 'Business Publish',
        route: businessPublishScreenRoute,
        audience: _PreviewAudience.business,
        builder: (_) => const BusinessPublishScreen(),
      ),
      _PreviewItem.screen(
        title: 'Business Setup Tutorial',
        route: businessSetupTutorialScreenRoute,
        audience: _PreviewAudience.business,
        builder: (_) => const BusinessSetupTutorialScreen(),
      ),
      _PreviewItem.screen(
        title: 'My Businesses',
        route: myBusinessesScreenRoute,
        audience: _PreviewAudience.business,
        builder: (_) => const MyBusinessesScreen(),
      ),
      _PreviewItem.screen(
        title: 'My Offers',
        route: myOffersScreenRoute,
        audience: _PreviewAudience.business,
        builder: (_) => const MyOffersScreen(),
      ),
      _PreviewItem.screen(
        title: 'Create Offer',
        route: createOfferScreenRoute,
        audience: _PreviewAudience.business,
        builder: (_) => const CreateOfferScreen(),
      ),
      _PreviewItem.screen(
        title: 'B2B Offers',
        route: b2bOffersScreenRoute,
        audience: _PreviewAudience.business,
        builder: (_) => const B2BOffersScreen(),
      ),
      _PreviewItem.screen(
        title: 'Create B2B Offer',
        route: createB2BOfferScreenRoute,
        audience: _PreviewAudience.business,
        builder: (_) => const CreateB2BOfferScreen(
          targetBusinessId: 'target-preview',
          targetBusinessName: 'Target Preview Business',
          senderBusinessId: 'sender-preview',
          senderBusinessName: 'Sender Preview Business',
        ),
      ),
      _PreviewItem.screen(
        title: 'All Partnership Suggestions',
        route: allPartnershipSuggestionsScreenRoute,
        audience: _PreviewAudience.business,
        builder: (_) => const AllPartnershipSuggestionsScreen(),
      ),
      _PreviewItem.model(
        title: 'BusinessModel',
        route: 'model/business',
        audience: _PreviewAudience.shared,
        data: _sampleBusiness().toMap(),
      ),
      _PreviewItem.model(
        title: 'BusinessOfferModel',
        route: 'model/business_offer',
        audience: _PreviewAudience.business,
        data: _businessOfferData(),
      ),
      _PreviewItem.model(
        title: 'CouponModel',
        route: 'model/coupon',
        audience: _PreviewAudience.business,
        data: _sampleCoupon().toPayload(),
      ),
      _PreviewItem.model(
        title: 'ServiceRequestModel',
        route: 'model/service_request',
        audience: _PreviewAudience.shared,
        data: _serviceRequestData(sampleRequest),
      ),
      _PreviewItem.model(
        title: 'BusinessServiceCatalogModel',
        route: 'model/business_service',
        audience: _PreviewAudience.business,
        data: _sampleBusinessService().toPayload(),
      ),
      _PreviewItem.model(
        title: 'AvailabilityScheduleModel',
        route: 'model/availability',
        audience: _PreviewAudience.business,
        data: _sampleAvailability().toMap(),
      ),
    ];
  }

  BusinessModel _sampleBusiness() {
    return BusinessModel(
      id: 'preview-business',
      image:
          'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80',
      category: 'Restaurants',
      title: 'Preview Cafe',
      description:
          'A warm neighborhood cafe with brunch, events, and bookings.',
      address: '123 Preview Road, Shanghai',
      phone: '+86 21 0000 0000',
      website: 'https://example.com',
      ownerId: 'preview-owner',
      rating: 4.8,
      reviewCount: 128,
      isVerified: true,
      photos: const [
        'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80',
      ],
      tags: const ['brunch', 'events', 'family-friendly'],
    );
  }

  CouponModel _sampleCoupon() {
    return CouponModel(
      id: 'preview-coupon',
      businessId: 'preview-business',
      title: 'Weekend Brunch',
      code: 'BRUNCH20',
      type: 'percentage',
      value: 20,
      description: '20% off weekend brunch bookings.',
      minimumSpend: 200,
      validUntil: DateTime.now().add(const Duration(days: 30)),
      totalRedemptionLimit: 100,
      usageCount: 12,
      applicableServiceIds: const ['preview-service'],
    );
  }

  BusinessServiceCatalogModel _sampleBusinessService() {
    return const BusinessServiceCatalogModel(
      id: 'preview-service',
      businessId: 'preview-business',
      ownerId: 'preview-owner',
      name: 'Table booking',
      description: 'Reserved table with optional set menu.',
      durationMinutes: 90,
      price: 188,
      currency: 'CNY',
      pricingModel: 'per_person',
      requiresApproval: true,
      maxBookingsPerSlot: 6,
    );
  }

  AvailabilityScheduleModel _sampleAvailability() {
    return const AvailabilityScheduleModel(
      id: 'preview-availability',
      businessId: 'preview-business',
      weekday: 6,
      isOpen: true,
      openTime: '10:00',
      closeTime: '22:00',
      breaks: [
        AvailabilityBreakModel(startTime: '15:00', endTime: '16:00'),
      ],
    );
  }

  ServiceRequestModel _sampleServiceRequest() {
    return ServiceRequestModel.fromMap({
      'businessId': 'preview-business',
      'businessOwnerId': 'preview-owner',
      'businessName': 'Preview Cafe',
      'serviceId': 'preview-service',
      'serviceName': 'Table booking',
      'description': 'Window table for a small dinner.',
      'userId': 'preview-user',
      'userName': 'Preview Customer',
      'userEmail': 'customer@example.com',
      'preferredDate':
          DateTime.now().add(const Duration(days: 2)).toIso8601String(),
      'preferredTime': '19:30',
      'scheduledDate':
          DateTime.now().add(const Duration(days: 2)).toIso8601String(),
      'scheduledTime': '19:30',
      'status': 'accepted',
      'statusHistory': const [],
      'estimatedPrice': 376,
      'currency': 'CNY',
      'partySize': 2,
      'pricing': const {
        'pricingModel': 'per_person',
        'unitPrice': 188,
        'quantity': 2,
        'currency': 'CNY',
      },
      'originalSubtotal': 376,
      'discountAmount': 40,
      'totalPrice': 336,
      'couponCode': 'BRUNCH20',
      'couponTitle': 'Weekend Brunch',
      'checkIn': const {
        'status': 'pending',
        'qrToken': 'preview-qr-token',
      },
      'createdAt':
          DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    }, 'preview-request');
  }

  Map<String, dynamic> _businessOfferData() {
    final offer = BusinessOfferModel(
      id: 'preview-offer',
      ownerId: 'preview-owner',
      businessId: 'preview-business',
      businessName: 'Preview Cafe',
      businessImage:
          'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80',
      businessCategory: 'Restaurants',
      title: 'Chef tasting menu',
      description: 'Limited seats for a seasonal tasting menu.',
      offerPrice: 288,
      originalPrice: 388,
      discountPercent: 25,
      promoCode: 'TASTE25',
      views: 142,
      clicks: 31,
      isActive: true,
      expiresAt: DateTime.now().add(const Duration(days: 14)),
      createdAt: DateTime.now(),
    );
    return {
      'id': offer.id,
      'ownerId': offer.ownerId,
      'businessId': offer.businessId,
      'businessName': offer.businessName,
      'businessCategory': offer.businessCategory,
      'title': offer.title,
      'description': offer.description,
      'originalPrice': offer.originalPrice,
      'offerPrice': offer.offerPrice,
      'discountPercent': offer.discountPercent,
      'promoCode': offer.promoCode,
      'views': offer.views,
      'clicks': offer.clicks,
      'isActive': offer.isActive,
      'expiresAt': offer.expiresAt?.toIso8601String(),
      'createdAt': offer.createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> _serviceRequestData(ServiceRequestModel request) {
    return {
      'id': request.id,
      'businessId': request.businessId,
      'businessName': request.businessName,
      'serviceName': request.serviceName,
      'userId': request.userId,
      'userName': request.userName,
      'preferredDate': request.preferredDate,
      'preferredTime': request.preferredTime,
      'status': request.status.value,
      'currency': request.currency,
      'partySize': request.partySize,
      'originalSubtotal': request.originalSubtotal,
      'discountAmount': request.discountAmount,
      'totalPrice': request.totalPrice,
      'couponCode': request.couponCode,
      'checkInStatus': request.checkIn.status,
      'createdAt': request.createdAt.toIso8601String(),
    };
  }
}

class _PreviewShell extends StatelessWidget {
  const _PreviewShell({required this.item});

  final _PreviewItem item;

  @override
  Widget build(BuildContext context) {
    if (item.kind == _PreviewKind.model) {
      return _ModelPreviewScreen(item: item);
    }

    return DevPreviewArgsScope(
      args: item.previewArgs,
      child: Builder(
        builder: (scopedContext) => item.builder!(scopedContext),
      ),
    );
  }
}

class _CodeComponentPreviewScreen extends StatelessWidget {
  const _CodeComponentPreviewScreen({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final component = buildDevPreviewComponent(context);
    if (component == null) {
      return AppScaffold(
        appBar: AppTopBar(
          showBackButton: true,
          title: Text(title),
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(defaultPadding),
            child: Text(
              'buildDevPreviewComponent() returned null.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (!devPreviewWrapComponent) return component;

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(title),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(defaultPadding),
          child: Center(child: component),
        ),
      ),
    );
  }
}

class _ModelPreviewScreen extends StatelessWidget {
  const _ModelPreviewScreen({required this.item});

  final _PreviewItem item;

  @override
  Widget build(BuildContext context) {
    final entries = item.data!.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return AppScaffold(
      appBar: AppTopBar(
        showBackButton: true,
        title: Text(item.title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(defaultPadding),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(item.description),
              ],
            ),
          ),
          const SizedBox(height: defaultPadding),
          for (final entry in entries)
            AppCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 150,
                    child: Text(
                      entry.key,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SelectableText(
                      _formatValue(entry.value),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _formatValue(Object? value) {
    if (value is DateTime) return value.toIso8601String();
    if (value is List) return value.join(', ');
    if (value is Map) return value.toString();
    return value?.toString() ?? 'null';
  }
}

class _PreviewItem {
  const _PreviewItem._({
    required this.title,
    required this.route,
    required this.audience,
    required this.kind,
    required this.product,
    required this.description,
    required this.previewArgs,
    this.builder,
    this.data,
  });

  factory _PreviewItem.screen({
    required String title,
    required String route,
    required _PreviewAudience audience,
    required WidgetBuilder builder,
    RuShangProduct? product,
    String? description,
    Map<String, String> previewArgs = const <String, String>{},
  }) {
    return _PreviewItem._(
      title: title,
      route: route,
      audience: audience,
      kind: _PreviewKind.screen,
      product: product ?? _productFor(audience),
      description: description ?? 'Open this screen directly for UI work.',
      previewArgs: previewArgs,
      builder: builder,
    );
  }

  factory _PreviewItem.model({
    required String title,
    required String route,
    required _PreviewAudience audience,
    required Map<String, dynamic> data,
    String? description,
  }) {
    return _PreviewItem._(
      title: title,
      route: route,
      audience: audience,
      kind: _PreviewKind.model,
      product: _productFor(audience),
      description: description ?? 'Inspect a representative sample payload.',
      previewArgs: const <String, String>{},
      data: data,
    );
  }

  final String title;
  final String route;
  final _PreviewAudience audience;
  final _PreviewKind kind;
  final RuShangProduct product;
  final String description;
  final Map<String, String> previewArgs;
  final WidgetBuilder? builder;
  final Map<String, dynamic>? data;

  static RuShangProduct _productFor(_PreviewAudience audience) {
    return audience == _PreviewAudience.business
        ? RuShangProduct.business
        : RuShangProduct.client;
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final String value;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selected;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onSelected(value),
      ),
    );
  }
}

class _AudienceBadge extends StatelessWidget {
  const _AudienceBadge({required this.audience});

  final _PreviewAudience audience;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (audience) {
      _PreviewAudience.client => ('Client', Colors.blue),
      _PreviewAudience.business => ('Business', Colors.deepPurple),
      _PreviewAudience.shared => ('Shared', Colors.grey),
    };
    return _TinyBadge(label: label, color: color);
  }
}

class _KindBadge extends StatelessWidget {
  const _KindBadge({required this.kind});

  final _PreviewKind kind;

  @override
  Widget build(BuildContext context) {
    return _TinyBadge(
      label: kind == _PreviewKind.model ? 'Model' : 'Screen',
      color: kind == _PreviewKind.model ? Colors.teal : Colors.black,
    );
  }
}

class _ModeBadge extends StatelessWidget {
  const _ModeBadge({required this.isBusinessApp});

  final bool isBusinessApp;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: _TinyBadge(
        label: isBusinessApp ? 'Business app' : 'Client app',
        color: isBusinessApp ? Colors.deepPurple : Colors.blue,
      ),
    );
  }
}

class _TinyBadge extends StatelessWidget {
  const _TinyBadge({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
