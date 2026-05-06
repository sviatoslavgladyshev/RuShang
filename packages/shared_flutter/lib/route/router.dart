import 'package:flutter/material.dart';
import 'package:expandly/entry_point.dart';
import 'package:expandly/route/custom_page_route.dart';
import 'package:expandly/route/screen_export.dart';
import 'package:expandly/screens/booking/views/booking_screen.dart';
import 'package:expandly/screens/messages/views/conversations_screen.dart';
import 'package:expandly/screens/offers/views/create_offer_screen.dart';
import 'package:expandly/screens/offers/views/my_offers_screen.dart';
import 'package:expandly/screens/offers/views/partner_details_screen.dart';
import 'package:expandly/screens/dev_preview/views/dev_preview_hub_screen.dart';
import 'package:expandly/services/recommendation_service.dart';

Route<dynamic> generateClientRoute(RouteSettings settings) {
  return _generateRoute(settings, isBusinessApp: false);
}

Route<dynamic> generateBusinessRoute(RouteSettings settings) {
  return _generateRoute(settings, isBusinessApp: true);
}

Route<dynamic> _generateRoute(
  RouteSettings settings, {
  required bool isBusinessApp,
}) {
  switch (settings.name) {
    case authCheckScreenRoute:
      return _route(const AuthCheckScreen(), settings);
    case appOnboardingScreenRoute:
      return _route(const AppOnboardingScreen(), settings);
    case onboardingScreenRoute:
      return _route(const OnboardingScreen(), settings);
    case logInScreenRoute:
      return _route(
        const LoginScreen(),
        settings,
        transitionType: TransitionType.fade,
      );
    case signUpScreenRoute:
      return _route(
        const SignUpScreen(),
        settings,
        transitionType: TransitionType.fade,
      );
    case passwordRecoveryScreenRoute:
      return _route(
        const PasswordRecoveryScreen(),
        settings,
        transitionType: TransitionType.fade,
      );
    case entryPointScreenRoute:
      return _route(const EntryPoint(), settings);
    case homeScreenRoute:
      return _route(const HomeScreen(), settings);
    case profileScreenRoute:
      return _route(const ProfileScreen(), settings);
    case accountScreenRoute:
      return _route(const AccountScreen(), settings);
    case userInfoScreenRoute:
      return _route(const UserInfoScreen(), settings);
    case userProfileScreenRoute:
      final args = settings.arguments as Map<String, dynamic>?;
      return _route(
        UserProfileScreen(
          userId: args?['userId'] as String? ?? '',
          userName: args?['userName'] as String?,
          userImage: args?['userImage'] as String?,
        ),
        settings,
      );
    case conversationsScreenRoute:
      return _route(const ConversationsScreen(), settings);
    case bookingsScreenRoute:
      return _route(const BookingsScreen(), settings);
    case notificationsScreenRoute:
      return _route(const NotificationsScreen(), settings);
    case noNotificationScreenRoute:
      return _route(const NoNotificationScreen(), settings);
    case enableNotificationScreenRoute:
      return _route(const EnableNotificationScreen(), settings);
    case notificationOptionsScreenRoute:
      return _route(const NotificationOptionsScreen(), settings);
    case selectLanguageScreenRoute:
      return _route(const SelectLanguageScreen(), settings);
    case preferencesScreenRoute:
      return _route(const PreferencesScreen(), settings);
    case addressesScreenRoute:
      return _route(const AddressesScreen(), settings);
    case bookingScreenRoute:
      final args = settings.arguments as Map<String, dynamic>?;
      return _route(
        BookingScreen(
          businessId: args?['businessId'] as String? ?? '',
          businessName: args?['businessName'] as String? ?? '',
          businessImage: args?['businessImage'] as String?,
        ),
        settings,
      );
    case productDetailsScreenRoute:
      final args = settings.arguments;
      final isAvailable = args is bool ? args : true;
      final businessId = args is String ? args : null;
      return _route(
        ProductDetailsScreen(
          isProductAvailable: isAvailable,
          businessId: businessId,
        ),
        settings,
      );
    case productReviewsScreenRoute:
      return _route(const ProductReviewsScreen(), settings);
    case partnerDetailsScreenRoute:
      final partner = settings.arguments as RecommendedBusiness;
      return _route(
        PartnerDetailsScreen(partner: partner),
        settings,
      );
    case devPreviewHubScreenRoute:
      return _route(
        DevPreviewHubScreen(isBusinessApp: isBusinessApp),
        settings,
      );
    case discoverScreenRoute:
      return isBusinessApp
          ? _unsupportedRoute(settings)
          : _route(const DiscoverScreen(), settings);
    case allRecommendationsScreenRoute:
      return isBusinessApp
          ? _unsupportedRoute(settings)
          : _route(const AllRecommendationsScreen(), settings);
    case allTrendingScreenRoute:
      return isBusinessApp
          ? _unsupportedRoute(settings)
          : _route(const AllTrendingScreen(), settings);
    case searchScreenRoute:
      return isBusinessApp
          ? _unsupportedRoute(settings)
          : _route(const SearchScreen(), settings);
    case bookmarkScreenRoute:
      return isBusinessApp
          ? _unsupportedRoute(settings)
          : _route(const BookmarkScreen(), settings);
    case onSaleScreenRoute:
      return isBusinessApp
          ? _unsupportedRoute(settings)
          : _route(const OnSaleScreen(), settings);
    case kidsScreenRoute:
      return isBusinessApp
          ? _unsupportedRoute(settings)
          : _route(const KidsScreen(), settings);
    case walletScreenRoute:
      return isBusinessApp
          ? _unsupportedRoute(settings)
          : _route(const WalletScreen(), settings);
    case emptyWalletScreenRoute:
      return isBusinessApp
          ? _unsupportedRoute(settings)
          : _route(const EmptyWalletScreen(), settings);
    case cartScreenRoute:
      return isBusinessApp
          ? _unsupportedRoute(settings)
          : _route(const CartScreen(), settings);
    case ordersScreenRoute:
      return isBusinessApp
          ? _unsupportedRoute(settings)
          : _route(const OrdersScreen(), settings);
    case businessPublishScreenRoute:
      return isBusinessApp
          ? _route(
              const BusinessPublishScreen(),
              settings,
              transitionType: TransitionType.fade,
            )
          : _unsupportedRoute(settings);
    case businessSetupTutorialScreenRoute:
      return isBusinessApp
          ? _route(
              const BusinessSetupTutorialScreen(),
              settings,
              transitionType: TransitionType.fade,
            )
          : _unsupportedRoute(settings);
    case myBusinessesScreenRoute:
      return isBusinessApp
          ? _route(const MyBusinessesScreen(), settings)
          : _unsupportedRoute(settings);
    case myOffersScreenRoute:
      return isBusinessApp
          ? _route(const MyOffersScreen(), settings)
          : _unsupportedRoute(settings);
    case createOfferScreenRoute:
      return isBusinessApp
          ? _route(const CreateOfferScreen(), settings)
          : _unsupportedRoute(settings);
    case b2bOffersScreenRoute:
      return isBusinessApp
          ? _route(const B2BOffersScreen(), settings)
          : _unsupportedRoute(settings);
    case createB2BOfferScreenRoute:
      if (!isBusinessApp) {
        return _unsupportedRoute(settings);
      }
      final args = settings.arguments as Map<String, dynamic>?;
      if (args == null) {
        return _route(const MyOffersScreen(), settings);
      }
      return _route(
        CreateB2BOfferScreen(
          targetBusinessId: args['targetBusinessId'] as String? ?? '',
          targetBusinessName: args['targetBusinessName'] as String? ?? '',
          senderBusinessId: args['senderBusinessId'] as String? ?? '',
          senderBusinessName: args['senderBusinessName'] as String? ?? '',
        ),
        settings,
      );
    case allPartnershipSuggestionsScreenRoute:
      return isBusinessApp
          ? _route(const AllPartnershipSuggestionsScreen(), settings)
          : _unsupportedRoute(settings);
    default:
      return _route(const OnboardingScreen(), settings);
  }
}

Route<dynamic> _unsupportedRoute(RouteSettings settings) {
  return _route(const EntryPoint(), settings);
}

Route<dynamic> _route(
  Widget child,
  RouteSettings settings, {
  TransitionType transitionType = TransitionType.slideFade,
}) {
  return createCustomPageRoute(
    child: child,
    settings: settings,
    transitionType: transitionType,
  );
}
