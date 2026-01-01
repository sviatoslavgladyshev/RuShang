// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Rushang';

  @override
  String get home => 'Home';

  @override
  String get categories => 'Categories';

  @override
  String get favorites => 'Favorites';

  @override
  String get search => 'Search';

  @override
  String get profile => 'Profile';

  @override
  String get popularPlaces => 'Popular Places';

  @override
  String get recommendedPlaces => 'Recommended Places';

  @override
  String get bestPlaces => 'Best Places';

  @override
  String get mostPopular => 'Most Popular';

  @override
  String get allCategories => 'All Categories';

  @override
  String get entertainment => 'Entertainment';

  @override
  String get restaurants => 'Restaurants';

  @override
  String get services => 'Services';

  @override
  String get businesses => 'Businesses';

  @override
  String get welcomeBack => 'Welcome back!';

  @override
  String get loginDescription =>
      'Log in with your data that you entered during your registration.';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get login => 'Log in';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get signUp => 'Sign up';

  @override
  String get emailAddress => 'Email address';

  @override
  String get emailOrPhone => 'Email or Phone';

  @override
  String get password => 'Password';

  @override
  String get findPlace => 'Find something...';

  @override
  String get account => 'Account';

  @override
  String get myPlaces => 'My Places';

  @override
  String get addresses => 'Addresses';

  @override
  String get settings => 'Settings';

  @override
  String get personalization => 'Personalization';

  @override
  String get notifications => 'Notifications';

  @override
  String get off => 'Off';

  @override
  String get language => 'Language';

  @override
  String get location => 'Location';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get getHelp => 'Get Help';

  @override
  String get faq => 'FAQ';

  @override
  String get logOut => 'Log Out';

  @override
  String get skip => 'Skip';

  @override
  String get wallet => 'Wallet';

  @override
  String get walletHistory => 'Wallet history';

  @override
  String get returnText => 'Return';

  @override
  String get visit => 'Visit';

  @override
  String get letsGetStarted => 'Let\'s get started!';

  @override
  String get signUpDescription =>
      'Please enter your valid data in order to create an account.';

  @override
  String get agreeWith => 'I agree with the';

  @override
  String get termsOfService => 'Terms of service';

  @override
  String get privacyPolicy => '& privacy policy.';

  @override
  String get continueButton => 'Continue';

  @override
  String get haveAccount => 'Do you have an account?';

  @override
  String get fullName => 'Full Name';

  @override
  String get firstName => 'First Name';

  @override
  String get businessName => 'Business Name';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get enterFullName => 'Enter your full name';

  @override
  String get enterFirstName => 'Enter your first name';

  @override
  String get enterBusinessName => 'Enter your business name';

  @override
  String get enterPassword => 'Enter password';

  @override
  String get confirmPasswordHint => 'Confirm password';

  @override
  String get agreeToTermsError =>
      'Please agree to the terms of service and privacy policy';

  @override
  String get newItemsFreeShipping => 'New items with \nFree shipping';

  @override
  String get blackFriday => 'Black \nfriday';

  @override
  String get collection => 'Collection';

  @override
  String get grabYoursNow => 'Grab \nyours now';

  @override
  String get summerSale => 'SUMMER \nSALE';

  @override
  String get specialOffer => 'SPECIAL OFFER';

  @override
  String get shopNow => 'Shop now';

  @override
  String percentOff(int percent) {
    return '$percent% off';
  }

  @override
  String upToPercentOff(int percent) {
    return 'UP TO $percent% OFF';
  }

  @override
  String get requiredField => 'Required field';

  @override
  String get minimumCharacters => 'Minimum 8 characters';

  @override
  String get passwordRequirements =>
      'Must contain letters, numbers and special symbols';

  @override
  String get passwordHelperText => 'Letters, numbers and special symbols';

  @override
  String get invalidEmail => 'Invalid email';

  @override
  String get accountType => 'Account Type';

  @override
  String get individual => 'Individual';

  @override
  String get business => 'Business';

  @override
  String get selectAccountType => 'Please select an account type';

  @override
  String get onboardingTitle0 => 'Find places for \nentertainment and services';

  @override
  String get onboardingDescription0 =>
      'Here you\'ll find a rich variety of places: restaurants, entertainment, services and businesses for the Russian community in Shanghai.';

  @override
  String get onboardingTitle1 => 'Save your favorite \nplaces';

  @override
  String get onboardingDescription1 =>
      'Add any places to favorites so you don\'t miss them in the future.';

  @override
  String get onboardingTitle2 => 'Reviews and ratings';

  @override
  String get onboardingDescription2 =>
      'Read reviews and ratings from other users to choose the best place.';

  @override
  String get onboardingTitle3 => 'Map and navigation';

  @override
  String get onboardingDescription3 =>
      'Easily find places on the map and get information on how to get there.';

  @override
  String get onboardingTitle4 => 'Nearby places';

  @override
  String get onboardingDescription4 =>
      'Easily find nearby places, view information about them and get contacts.';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get enterPhoneNumber => 'Enter your phone number';

  @override
  String get invalidPhoneNumber => 'Invalid phone number';

  @override
  String get loginWithEmail => 'Login with Email';

  @override
  String get loginWithPhone => 'Login with Phone';

  @override
  String get signUpWithEmail => 'Sign up with Email';

  @override
  String get signUpWithPhone => 'Sign up with Phone';

  @override
  String get authenticationMethod => 'Authentication Method';

  @override
  String get verificationCode => 'Verification Code';

  @override
  String get enterVerificationCode => 'Enter verification code';

  @override
  String get verificationCodeSent => 'Verification code sent';

  @override
  String get verificationCodeSentTo => 'We\'ve sent a verification code to';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendCodeIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get verify => 'Verify';

  @override
  String get step => 'Step';

  @override
  String get stepOf => 'of';

  @override
  String get step1 => 'Basic Information';

  @override
  String get step2 => 'Verification';

  @override
  String get step3 => 'Password & Terms';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get invalidVerificationCode => 'Invalid verification code';

  @override
  String get codeExpired => 'Verification code expired';

  @override
  String get pleaseEnterCode => 'Please enter the verification code';
}
