import 'package:flutter/material.dart';
import 'package:shop/entry_point.dart';
import 'package:shop/screens/messages/views/conversations_screen.dart';
import 'package:shop/screens/offers/views/create_offer_screen.dart';
import 'package:shop/screens/offers/views/my_offers_screen.dart';
import 'package:shop/screens/offers/views/partner_details_screen.dart';
import 'package:shop/screens/booking/views/booking_screen.dart';
import 'package:shop/services/recommendation_service.dart';

import 'screen_export.dart';
import 'custom_page_route.dart';

// Yuo will get 50+ screens and more once you have the full template
// 🔗 Full template: https://theflutterway.gumroad.com/l/fluttershop

// NotificationPermissionScreen()
// PreferredLanguageScreen()
// SelectLanguageScreen()
// SignUpVerificationScreen()
// ProfileSetupScreen()
// VerificationMethodScreen()
// OtpScreen()
// SetNewPasswordScreen()
// DoneResetPasswordScreen()
// TermsOfServicesScreen()
// SetupFingerprintScreen()
// SetupFingerprintScreen()
// SetupFingerprintScreen()
// SetupFingerprintScreen()
// SetupFaceIdScreen()
// OnSaleScreen()
// BannerLStyle2()
// BannerLStyle3()
// BannerLStyle4()
// SearchScreen()
// SearchHistoryScreen()
// NotificationsScreen()
// EnableNotificationScreen()
// NoNotificationScreen()
// NotificationOptionsScreen()
// ProductInfoScreen()
// ShippingMethodsScreen()
// ProductReviewsScreen()
// SizeGuideScreen()
// BrandScreen()
// CartScreen()
// EmptyCartScreen()
// PaymentMethodScreen()
// ThanksForOrderScreen()
// CurrentPasswordScreen()
// EditUserInfoScreen()
// OrdersScreen()
// OrderProcessingScreen()
// OrderDetailsScreen()
// CancleOrderScreen()
// DelivereOrdersdScreen()
// AddressesScreen()
// NoAddressScreen()
// AddNewAddressScreen()
// ServerErrorScreen()
// NoInternetScreen()
// ChatScreen()
// DiscoverWithImageScreen()
// SubDiscoverScreen()
// AddNewCardScreen()
// EmptyPaymentScreen()
// GetHelpScreen()

// ℹ️ All the comments screen are included in the full template
// 🔗 Full template: https://theflutterway.gumroad.com/l/fluttershop

Route<dynamic> generateRoute(RouteSettings settings) {
  switch (settings.name) {
    case authCheckScreenRoute:
      return createCustomPageRoute(
        child: const AuthCheckScreen(),
        settings: settings,
      );
    case appOnboardingScreenRoute:
      return createCustomPageRoute(
        child: const AppOnboardingScreen(),
        settings: settings,
      );
    case onbordingScreenRoute:
      return createCustomPageRoute(
        child: const OnBordingScreen(),
        settings: settings,
      );
    // case preferredLanuageScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const PreferredLanguageScreen(),
    //   );
    case logInScreenRoute:
      return createCustomPageRoute(
        child: const LoginScreen(),
        settings: settings,
        transitionType: TransitionType.fade,
      );
    case signUpScreenRoute:
      return createCustomPageRoute(
        child: const SignUpScreen(),
        settings: settings,
        transitionType: TransitionType.fade,
      );
    // case profileSetupScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const ProfileSetupScreen(),
    //   );
    case passwordRecoveryScreenRoute:
      return createCustomPageRoute(
        child: const PasswordRecoveryScreen(),
        settings: settings,
        transitionType: TransitionType.fade,
      );
    // case verificationMethodScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const VerificationMethodScreen(),
    //   );
    // case otpScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const OtpScreen(),
    //   );
    // case newPasswordScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const SetNewPasswordScreen(),
    //   );
    // case doneResetPasswordScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const DoneResetPasswordScreen(),
    //   );
    // case termsOfServicesScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const TermsOfServicesScreen(),
    //   );
    // case noInternetScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const NoInternetScreen(),
    //   );
    // case serverErrorScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const ServerErrorScreen(),
    //   );
    // case signUpVerificationScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const SignUpVerificationScreen(),
    //   );
    // case setupFingerprintScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const SetupFingerprintScreen(),
    //   );
    // case setupFaceIdScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const SetupFaceIdScreen(),
    //   );
    case productDetailsScreenRoute:
      // Handle both old bool format and new string business ID format
      final args = settings.arguments;
      final bool isAvailable = args is bool ? args : true;
      final String? businessId = args is String ? args : null;
      return createCustomPageRoute(
        child: ProductDetailsScreen(
          isProductAvailable: isAvailable,
          businessId: businessId,
        ),
        settings: settings,
      );
    case productReviewsScreenRoute:
      return createCustomPageRoute(
        child: const ProductReviewsScreen(),
        settings: settings,
      );
    // case addReviewsScreenRoute:
    //   return createCustomPageRoute(
    //     child: const AddReviewScreen(),
    //     settings: settings,
    //   );
    case homeScreenRoute:
      return createCustomPageRoute(
        child: const HomeScreen(),
        settings: settings,
      );
    // case brandScreenRoute:
    //   return createCustomPageRoute(
    //     child: const BrandScreen(),
    //     settings: settings,
    //   );
    // case discoverWithImageScreenRoute:
    //   return createCustomPageRoute(
    //     child: const DiscoverWithImageScreen(),
    //     settings: settings,
    //   );
    // case subDiscoverScreenRoute:
    //   return createCustomPageRoute(
    //     child: const SubDiscoverScreen(),
    //     settings: settings,
    //   );
    case discoverScreenRoute:
      return createCustomPageRoute(
        child: const DiscoverScreen(),
        settings: settings,
      );
    case allRecommendationsScreenRoute:
      return createCustomPageRoute(
        child: const AllRecommendationsScreen(),
        settings: settings,
      );
    case allPartnershipSuggestionsScreenRoute:
      return createCustomPageRoute(
        child: const AllPartnershipSuggestionsScreen(),
        settings: settings,
      );
    case onSaleScreenRoute:
      return createCustomPageRoute(
        child: const OnSaleScreen(),
        settings: settings,
      );
    case kidsScreenRoute:
      return createCustomPageRoute(
        child: const KidsScreen(),
        settings: settings,
      );
    case searchScreenRoute:
      return createCustomPageRoute(
        child: const SearchScreen(),
        settings: settings,
      );
    // case searchHistoryScreenRoute:
    //   return createCustomPageRoute(
    //     child: const SearchHistoryScreen(),
    //     settings: settings,
    //   );
    case bookmarkScreenRoute:
      return createCustomPageRoute(
        child: const BookmarkScreen(),
        settings: settings,
      );
    case entryPointScreenRoute:
      return createCustomPageRoute(
        child: const EntryPoint(),
        settings: settings,
      );
    case profileScreenRoute:
      return createCustomPageRoute(
        child: const ProfileScreen(),
        settings: settings,
      );
    case accountScreenRoute:
      return createCustomPageRoute(
        child: const AccountScreen(),
        settings: settings,
      );
    // case getHelpScreenRoute:
    //   return createCustomPageRoute(
    //     child: const GetHelpScreen(),
    //     settings: settings,
    //   );
    // case chatScreenRoute:
    //   return createCustomPageRoute(
    //     child: const ChatScreen(),
    //     settings: settings,
    //   );
    case userInfoScreenRoute:
      return createCustomPageRoute(
        child: const UserInfoScreen(),
        settings: settings,
      );
    case userProfileScreenRoute:
      final args = settings.arguments as Map<String, dynamic>?;
      return createCustomPageRoute(
        child: UserProfileScreen(
          userId: args?['userId'] as String? ?? '',
          userName: args?['userName'] as String?,
          userImage: args?['userImage'] as String?,
        ),
        settings: settings,
      );
    case partnerDetailsScreenRoute:
      final partner = settings.arguments as RecommendedBusiness;
      return createCustomPageRoute(
        child: PartnerDetailsScreen(partner: partner),
        settings: settings,
      );
    // case currentPasswordScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const CurrentPasswordScreen(),
    //   );
    // case editUserInfoScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const EditUserInfoScreen(),
    //   );
    case notificationsScreenRoute:
      return createCustomPageRoute(
        child: const NotificationsScreen(),
        settings: settings,
      );
    case noNotificationScreenRoute:
      return createCustomPageRoute(
        child: const NoNotificationScreen(),
        settings: settings,
      );
    case enableNotificationScreenRoute:
      return createCustomPageRoute(
        child: const EnableNotificationScreen(),
        settings: settings,
      );
    case notificationOptionsScreenRoute:
      return createCustomPageRoute(
        child: const NotificationOptionsScreen(),
        settings: settings,
      );
    case selectLanguageScreenRoute:
      return createCustomPageRoute(
        child: const SelectLanguageScreen(),
        settings: settings,
      );
    // case noAddressScreenRoute:
    //   return createCustomPageRoute(
    //     child: const NoAddressScreen(),
    //     settings: settings,
    //   );
    case addressesScreenRoute:
      return createCustomPageRoute(
        child: const AddressesScreen(),
        settings: settings,
      );
    // case addNewAddressesScreenRoute:
    //   return createCustomPageRoute(
    //     child: const AddNewAddressScreen(),
    //     settings: settings,
    //   );
    case ordersScreenRoute:
      return createCustomPageRoute(
        child: const OrdersScreen(),
        settings: settings,
      );
    // case orderProcessingScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const OrderProcessingScreen(),
    //   );
    // case orderDetailsScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const OrderDetailsScreen(),
    //   );
    // case cancleOrderScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const CancleOrderScreen(),
    //   );
    // case deliveredOrdersScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const DelivereOrdersdScreen(),
    //   );
    // case cancledOrdersScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const CancledOrdersScreen(),
    //   );
    case preferencesScreenRoute:
      return createCustomPageRoute(
        child: const PreferencesScreen(),
        settings: settings,
      );
    // case emptyPaymentScreenRoute:
    //   return createCustomPageRoute(
    //     child: const EmptyPaymentScreen(),
    //     settings: settings,
    //   );
    case emptyWalletScreenRoute:
      return createCustomPageRoute(
        child: const EmptyWalletScreen(),
        settings: settings,
      );
    case walletScreenRoute:
      return createCustomPageRoute(
        child: const WalletScreen(),
        settings: settings,
      );
    case cartScreenRoute:
      return createCustomPageRoute(
        child: const CartScreen(),
        settings: settings,
      );
    // case paymentMethodScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const PaymentMethodScreen(),
    //   );
    // case addNewCardScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const AddNewCardScreen(),
    //   );
    // case thanksForOrderScreenRoute:
    //   return MaterialPageRoute(
    //     builder: (context) => const ThanksForOrderScreen(),
    //   );
    case businessPublishScreenRoute:
      return createCustomPageRoute(
        child: const BusinessPublishScreen(),
        settings: settings,
        transitionType: TransitionType.fade,
      );
    case businessSetupTutorialScreenRoute:
      return createCustomPageRoute(
        child: const BusinessSetupTutorialScreen(),
        settings: settings,
        transitionType: TransitionType.fade,
      );
    case myBusinessesScreenRoute:
      return createCustomPageRoute(
        child: const MyBusinessesScreen(),
        settings: settings,
      );
    case myOffersScreenRoute:
      return createCustomPageRoute(
        child: const MyOffersScreen(),
        settings: settings,
      );
    case createOfferScreenRoute:
      return createCustomPageRoute(
        child: const CreateOfferScreen(),
        settings: settings,
      );
    case conversationsScreenRoute:
      return createCustomPageRoute(
        child: const ConversationsScreen(),
        settings: settings,
      );
    case bookingScreenRoute:
      final args = settings.arguments as Map<String, dynamic>?;
      return createCustomPageRoute(
        child: BookingScreen(
          businessId: args?['businessId'] as String? ?? '',
          businessName: args?['businessName'] as String? ?? '',
          businessImage: args?['businessImage'] as String?,
        ),
        settings: settings,
      );
    default:
      return createCustomPageRoute(
        child: const OnBordingScreen(),
        settings: settings,
      );
  }
}
