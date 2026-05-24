import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('zh')
  ];

  /// The app title
  ///
  /// In en, this message translates to:
  /// **'Expandly'**
  String get appTitle;

  /// The app name displayed next to the logo
  ///
  /// In en, this message translates to:
  /// **'Expandly'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// Bookings label
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get bookings;

  /// No description provided for @myBusinesses.
  ///
  /// In en, this message translates to:
  /// **'My Businesses'**
  String get myBusinesses;

  /// No description provided for @myBusiness.
  ///
  /// In en, this message translates to:
  /// **'My Business'**
  String get myBusiness;

  /// No description provided for @myOffers.
  ///
  /// In en, this message translates to:
  /// **'My Offers'**
  String get myOffers;

  /// No description provided for @popularPlaces.
  ///
  /// In en, this message translates to:
  /// **'Popular Places'**
  String get popularPlaces;

  /// No description provided for @recommendedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Recommended Places'**
  String get recommendedPlaces;

  /// No description provided for @bestPlaces.
  ///
  /// In en, this message translates to:
  /// **'Best Places'**
  String get bestPlaces;

  /// No description provided for @mostPopular.
  ///
  /// In en, this message translates to:
  /// **'Most Popular'**
  String get mostPopular;

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'RECOMMENDED'**
  String get recommended;

  /// No description provided for @newPlaces.
  ///
  /// In en, this message translates to:
  /// **'New \nplaces'**
  String get newPlaces;

  /// No description provided for @russianCommunity.
  ///
  /// In en, this message translates to:
  /// **'Russian \ncommunity'**
  String get russianCommunity;

  /// No description provided for @shanghai.
  ///
  /// In en, this message translates to:
  /// **'Shanghai'**
  String get shanghai;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'COMMUNITY'**
  String get community;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @findPlace.
  ///
  /// In en, this message translates to:
  /// **'Find something...'**
  String get findPlace;

  /// No description provided for @recommendedForYou.
  ///
  /// In en, this message translates to:
  /// **'Recommended For You'**
  String get recommendedForYou;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// Title for category selection dialog
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategory;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @allLocations.
  ///
  /// In en, this message translates to:
  /// **'All locations'**
  String get allLocations;

  /// No description provided for @entertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get entertainment;

  /// No description provided for @restaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get restaurants;

  /// No description provided for @services.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get services;

  /// No description provided for @legalServices.
  ///
  /// In en, this message translates to:
  /// **'Legal Services'**
  String get legalServices;

  /// No description provided for @businesses.
  ///
  /// In en, this message translates to:
  /// **'Businesses'**
  String get businesses;

  /// No description provided for @shops.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get shops;

  /// No description provided for @education.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get education;

  /// No description provided for @health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get health;

  /// No description provided for @sports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get sports;

  /// No description provided for @beauty.
  ///
  /// In en, this message translates to:
  /// **'Beauty'**
  String get beauty;

  /// No description provided for @food.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get food;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @noSort.
  ///
  /// In en, this message translates to:
  /// **'No sort'**
  String get noSort;

  /// No description provided for @sortByRating.
  ///
  /// In en, this message translates to:
  /// **'By rating'**
  String get sortByRating;

  /// No description provided for @sortByReviews.
  ///
  /// In en, this message translates to:
  /// **'By number of reviews'**
  String get sortByReviews;

  /// No description provided for @sortByName.
  ///
  /// In en, this message translates to:
  /// **'By name'**
  String get sortByName;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get applyFilters;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get welcomeBack;

  /// No description provided for @loginDescription.
  ///
  /// In en, this message translates to:
  /// **'Log in with your data that you entered during your registration.'**
  String get loginDescription;

  /// No description provided for @googleAuthDescription.
  ///
  /// In en, this message translates to:
  /// **'Use your Google account to continue into Expandly.'**
  String get googleAuthDescription;

  /// No description provided for @chooseAccountTypeDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose your account type, then continue with Google.'**
  String get chooseAccountTypeDescription;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// Button text for Google OAuth login
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// Button text for Google OAuth signup
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again.'**
  String get googleSignInFailed;

  /// No description provided for @googleAuthNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google Sign-In is not configured yet. Finish the Firebase setup first.'**
  String get googleAuthNotConfigured;

  /// No description provided for @passwordSignInRemoved.
  ///
  /// In en, this message translates to:
  /// **'Password sign-in has been removed. Use Continue with Google instead.'**
  String get passwordSignInRemoved;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// Placeholder text for email or phone input field
  ///
  /// In en, this message translates to:
  /// **'Email or Phone'**
  String get emailOrPhone;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Do you have an account?'**
  String get haveAccount;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @loginWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Login with Email'**
  String get loginWithEmail;

  /// No description provided for @loginWithPhone.
  ///
  /// In en, this message translates to:
  /// **'Login with Phone'**
  String get loginWithPhone;

  /// No description provided for @signUpWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign up with Email'**
  String get signUpWithEmail;

  /// No description provided for @signUpWithPhone.
  ///
  /// In en, this message translates to:
  /// **'Sign up with Phone'**
  String get signUpWithPhone;

  /// No description provided for @authenticationMethod.
  ///
  /// In en, this message translates to:
  /// **'Authentication Method'**
  String get authenticationMethod;

  /// Description shown on the login screen in the business app
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your business profile, bookings, coupons, and connections.'**
  String get loginScreenDescriptionBusiness;

  /// Description shown on the login screen in the client app
  ///
  /// In en, this message translates to:
  /// **'Sign in to discover places, manage bookings, and save your favorites.'**
  String get loginScreenDescriptionClient;

  /// Button text for Apple OAuth login
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// Button text for guest login
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// Divider text between login methods
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// Error shown when a business app user signs in with a client app account
  ///
  /// In en, this message translates to:
  /// **'This account belongs in the client app.'**
  String get wrongAppClientAccount;

  /// Error shown when a client app user signs in with a business app account
  ///
  /// In en, this message translates to:
  /// **'This account belongs in the business app.'**
  String get wrongAppBusinessAccount;

  /// Error shown when the user must sign in before continuing
  ///
  /// In en, this message translates to:
  /// **'Please sign in to continue.'**
  String get pleaseSignInToContinue;

  /// No description provided for @letsGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get started!'**
  String get letsGetStarted;

  /// No description provided for @signUpDescription.
  ///
  /// In en, this message translates to:
  /// **'Please enter your valid data in order to create an account.'**
  String get signUpDescription;

  /// No description provided for @agreeWith.
  ///
  /// In en, this message translates to:
  /// **'I agree with the'**
  String get agreeWith;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get termsOfService;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'& privacy policy.'**
  String get privacyPolicy;

  /// No description provided for @profileTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get profileTermsOfService;

  /// No description provided for @profilePrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get profilePrivacyPolicy;

  /// Continue button text
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterFullName;

  /// No description provided for @enterFirstName.
  ///
  /// In en, this message translates to:
  /// **'Enter your first name'**
  String get enterFirstName;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get enterPassword;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordHint;

  /// No description provided for @agreeToTermsError.
  ///
  /// In en, this message translates to:
  /// **'Please agree to the terms of service and privacy policy'**
  String get agreeToTermsError;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get stepOf;

  /// No description provided for @step1.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get step1;

  /// No description provided for @step2.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get step2;

  /// No description provided for @step3.
  ///
  /// In en, this message translates to:
  /// **'Password & Terms'**
  String get step3;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required field'**
  String get requiredField;

  /// No description provided for @minimumCharacters.
  ///
  /// In en, this message translates to:
  /// **'Minimum 8 characters'**
  String get minimumCharacters;

  /// No description provided for @passwordRequirements.
  ///
  /// In en, this message translates to:
  /// **'Must contain letters, numbers and special symbols'**
  String get passwordRequirements;

  /// No description provided for @passwordHelperText.
  ///
  /// In en, this message translates to:
  /// **'Letters, numbers and special symbols'**
  String get passwordHelperText;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get invalidEmail;

  /// No description provided for @passwordsMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords match'**
  String get passwordsMatch;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @accountType.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get accountType;

  /// No description provided for @individual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get individual;

  /// Business tab label
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get business;

  /// No description provided for @selectAccountType.
  ///
  /// In en, this message translates to:
  /// **'Please select an account type'**
  String get selectAccountType;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get enterPhoneNumber;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number'**
  String get invalidPhoneNumber;

  /// No description provided for @phoneNumberMissing.
  ///
  /// In en, this message translates to:
  /// **'Phone number is missing. Please go back and enter your phone number again.'**
  String get phoneNumberMissing;

  /// No description provided for @pleaseEnterValidPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number'**
  String get pleaseEnterValidPhone;

  /// No description provided for @pleaseEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get pleaseEnterValidEmail;

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get verificationCode;

  /// No description provided for @enterVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter verification code'**
  String get enterVerificationCode;

  /// No description provided for @verificationCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent'**
  String get verificationCodeSent;

  /// No description provided for @verificationCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a verification code to'**
  String get verificationCodeSentTo;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// Resend code countdown
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String resendCodeIn(int seconds);

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @invalidVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid verification code'**
  String get invalidVerificationCode;

  /// No description provided for @codeExpired.
  ///
  /// In en, this message translates to:
  /// **'Verification code expired'**
  String get codeExpired;

  /// No description provided for @pleaseEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter the verification code'**
  String get pleaseEnterCode;

  /// No description provided for @verificationCodeSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent!'**
  String get verificationCodeSentTitle;

  /// No description provided for @verificationCodeEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'Please check your inbox and enter the 6-digit code below:'**
  String get verificationCodeEmailMessage;

  /// No description provided for @verificationCodePhoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code below:'**
  String get verificationCodePhoneMessage;

  /// Message to check email for verification code
  ///
  /// In en, this message translates to:
  /// **'Please check your email at {email} for the 6-digit verification code.'**
  String checkEmailForCode(String email);

  /// No description provided for @checkSpamFolder.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t receive it, check your spam folder.'**
  String get checkSpamFolder;

  /// No description provided for @failedToSendVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Failed to send verification code'**
  String get failedToSendVerificationCode;

  /// No description provided for @invalidPhoneNumberFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number format. Please check your number.'**
  String get invalidPhoneNumberFormat;

  /// No description provided for @tooManyVerificationAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many verification attempts'**
  String get tooManyVerificationAttempts;

  /// No description provided for @tooManyAttemptsMessage.
  ///
  /// In en, this message translates to:
  /// **'Too many verification attempts have been made. Please wait 1-2 hours before trying again, or try from a different device or network.'**
  String get tooManyAttemptsMessage;

  /// No description provided for @smsQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'SMS quota exceeded'**
  String get smsQuotaExceeded;

  /// No description provided for @smsQuotaExceededMessage.
  ///
  /// In en, this message translates to:
  /// **'The SMS sending quota has been exceeded. Please contact support or try again later.'**
  String get smsQuotaExceededMessage;

  /// No description provided for @phoneNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get phoneNumberRequired;

  /// No description provided for @verificationCodeSentToPhone.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent!'**
  String get verificationCodeSentToPhone;

  /// No description provided for @verificationCodeSentToEmail.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent to your email!'**
  String get verificationCodeSentToEmail;

  /// Message shown when verification code is sent to phone
  ///
  /// In en, this message translates to:
  /// **'Code sent to: {phoneNumber}\n\nPlease check your SMS messages. The code should arrive within a few seconds.'**
  String codeSentToPhoneMessage(String phoneNumber);

  /// No description provided for @verificationCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'Verification code has expired. Please request a new one.'**
  String get verificationCodeExpired;

  /// No description provided for @verificationError.
  ///
  /// In en, this message translates to:
  /// **'Verification error. Please try again.'**
  String get verificationError;

  /// No description provided for @emailNotVerifiedYet.
  ///
  /// In en, this message translates to:
  /// **'Email not verified yet'**
  String get emailNotVerifiedYet;

  /// Instructions for email verification
  ///
  /// In en, this message translates to:
  /// **'Please click the verification link in the email sent to {email}, then tap \"Check Again\".'**
  String emailVerificationInstructions(String email);

  /// Error message when user account is not found
  ///
  /// In en, this message translates to:
  /// **'No account found with this email.'**
  String get userNotFound;

  /// Error message when password is incorrect
  ///
  /// In en, this message translates to:
  /// **'Incorrect password.'**
  String get wrongPassword;

  /// Error message when user account is disabled
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get userDisabled;

  /// Error message when too many login attempts
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Please try again later.'**
  String get tooManyRequests;

  /// Generic sign in error message
  ///
  /// In en, this message translates to:
  /// **'Sign in failed. Please try again.'**
  String get signInFailed;

  /// Message when phone sign in is not supported in login screen
  ///
  /// In en, this message translates to:
  /// **'Phone sign in requires verification. Please use email.'**
  String get phoneSignInNotSupported;

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred. Please try again.'**
  String get errorOccurred;

  /// No description provided for @failedToSaveUserData.
  ///
  /// In en, this message translates to:
  /// **'Unable to save your information. Please try again later.'**
  String get failedToSaveUserData;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again or contact support if the problem persists.'**
  String get unexpectedError;

  /// No description provided for @authenticationRequired.
  ///
  /// In en, this message translates to:
  /// **'Authentication required'**
  String get authenticationRequired;

  /// No description provided for @unauthorized.
  ///
  /// In en, this message translates to:
  /// **'Unauthorized'**
  String get unauthorized;

  /// No description provided for @invalid_token.
  ///
  /// In en, this message translates to:
  /// **'Invalid token'**
  String get invalid_token;

  /// No description provided for @authenticationTokenUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Authentication token unavailable'**
  String get authenticationTokenUnavailable;

  /// No description provided for @onboardingTitle0.
  ///
  /// In en, this message translates to:
  /// **'Find places for \nentertainment and services'**
  String get onboardingTitle0;

  /// No description provided for @onboardingDescription0.
  ///
  /// In en, this message translates to:
  /// **'Here you\'ll find a rich variety of places: restaurants, entertainment, services and businesses for the Russian community in Shanghai.'**
  String get onboardingDescription0;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Save your favorite \nplaces'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDescription1.
  ///
  /// In en, this message translates to:
  /// **'Add any places to favorites so you don\'t miss them in the future.'**
  String get onboardingDescription1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Reviews and ratings'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDescription2.
  ///
  /// In en, this message translates to:
  /// **'Read reviews and ratings from other users to choose the best place.'**
  String get onboardingDescription2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Map and navigation'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDescription3.
  ///
  /// In en, this message translates to:
  /// **'Easily find places on the map and get information on how to get there.'**
  String get onboardingDescription3;

  /// No description provided for @onboardingTitle4.
  ///
  /// In en, this message translates to:
  /// **'Nearby places'**
  String get onboardingTitle4;

  /// No description provided for @onboardingDescription4.
  ///
  /// In en, this message translates to:
  /// **'Easily find nearby places, view information about them and get contacts.'**
  String get onboardingDescription4;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourName;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterYourEmail;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @failedToSave.
  ///
  /// In en, this message translates to:
  /// **'Failed to save'**
  String get failedToSave;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @myPlaces.
  ///
  /// In en, this message translates to:
  /// **'My Places'**
  String get myPlaces;

  /// No description provided for @addresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get addresses;

  /// No description provided for @accountInformation.
  ///
  /// In en, this message translates to:
  /// **'Account Information'**
  String get accountInformation;

  /// No description provided for @noPublishedBusinesses.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any published businesses yet'**
  String get noPublishedBusinesses;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupport;

  /// No description provided for @getHelp.
  ///
  /// In en, this message translates to:
  /// **'Get Help'**
  String get getHelp;

  /// No description provided for @faq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get faq;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @personalization.
  ///
  /// In en, this message translates to:
  /// **'Personalization'**
  String get personalization;

  /// No description provided for @settingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Personalization cookies collect information about your use of this app in order to display content and experience that are relevant to you.'**
  String get settingsDescription;

  /// No description provided for @cookiePreferences.
  ///
  /// In en, this message translates to:
  /// **'Cookie Preferences'**
  String get cookiePreferences;

  /// No description provided for @analytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analytics;

  /// No description provided for @analyticsDescription.
  ///
  /// In en, this message translates to:
  /// **'Analytics cookies help us improve our application by collecting and reporting info on how you use it. They collect information in a way that does not directly identify anyone.'**
  String get analyticsDescription;

  /// No description provided for @marketing.
  ///
  /// In en, this message translates to:
  /// **'Marketing'**
  String get marketing;

  /// No description provided for @marketingDescription.
  ///
  /// In en, this message translates to:
  /// **'Marketing cookies collect information about your use of this and other apps to enable display ads and other marketing that is more relevant to you.'**
  String get marketingDescription;

  /// No description provided for @socialMediaCookies.
  ///
  /// In en, this message translates to:
  /// **'Social media cookies'**
  String get socialMediaCookies;

  /// No description provided for @socialMediaCookiesDescription.
  ///
  /// In en, this message translates to:
  /// **'These cookies are set by a range of social media services that we have added to the site to enable you to share our content with your friends and networks.'**
  String get socialMediaCookiesDescription;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotifications;

  /// No description provided for @notificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications Enabled'**
  String get notificationsEnabled;

  /// No description provided for @emailNotifications.
  ///
  /// In en, this message translates to:
  /// **'Email Notifications'**
  String get emailNotifications;

  /// No description provided for @enable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enable;

  /// No description provided for @businessAccount.
  ///
  /// In en, this message translates to:
  /// **'Business Account'**
  String get businessAccount;

  /// No description provided for @businessInformation.
  ///
  /// In en, this message translates to:
  /// **'Business Information'**
  String get businessInformation;

  /// No description provided for @myPublishedBusinesses.
  ///
  /// In en, this message translates to:
  /// **'My published businesses'**
  String get myPublishedBusinesses;

  /// No description provided for @businessPublishedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Business published successfully!'**
  String get businessPublishedSuccessfully;

  /// No description provided for @publishBusiness.
  ///
  /// In en, this message translates to:
  /// **'Publish Business'**
  String get publishBusiness;

  /// No description provided for @businessNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get businessNameLabel;

  /// No description provided for @enterBusinessNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your business name'**
  String get enterBusinessNameHint;

  /// No description provided for @pleaseEnterBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Please enter business name'**
  String get pleaseEnterBusinessName;

  /// No description provided for @pleaseSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Please select a category'**
  String get pleaseSelectCategory;

  /// No description provided for @pleaseSelectTargetAudience.
  ///
  /// In en, this message translates to:
  /// **'Please select your target audience'**
  String get pleaseSelectTargetAudience;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @describeBusinessHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your business or services'**
  String get describeBusinessHint;

  /// No description provided for @pleaseEnterDescription.
  ///
  /// In en, this message translates to:
  /// **'Please enter description'**
  String get pleaseEnterDescription;

  /// No description provided for @contactInformation.
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get contactInformation;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @enterAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your business address'**
  String get enterAddressHint;

  /// No description provided for @pleaseEnterAddress.
  ///
  /// In en, this message translates to:
  /// **'Please enter address'**
  String get pleaseEnterAddress;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @pleaseEnterPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter phone'**
  String get pleaseEnterPhone;

  /// No description provided for @websiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get websiteLabel;

  /// No description provided for @stepBusinessDetailsDescription.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your business and who you serve'**
  String get stepBusinessDetailsDescription;

  /// No description provided for @stepLogoDescription.
  ///
  /// In en, this message translates to:
  /// **'Add visual identity with your logo and photos'**
  String get stepLogoDescription;

  /// No description provided for @stepContactDescription.
  ///
  /// In en, this message translates to:
  /// **'Share how customers can reach you'**
  String get stepContactDescription;

  /// No description provided for @stepAvailabilityDescription.
  ///
  /// In en, this message translates to:
  /// **'Set your business hours and availability'**
  String get stepAvailabilityDescription;

  /// No description provided for @hintBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Enter your business name'**
  String get hintBusinessName;

  /// No description provided for @hintBusinessDescription.
  ///
  /// In en, this message translates to:
  /// **'Describe your business'**
  String get hintBusinessDescription;

  /// No description provided for @hintTargetAudience.
  ///
  /// In en, this message translates to:
  /// **'Select your target audience'**
  String get hintTargetAudience;

  /// No description provided for @hintWebsite.
  ///
  /// In en, this message translates to:
  /// **'https://example.com'**
  String get hintWebsite;

  /// No description provided for @hintTelegram.
  ///
  /// In en, this message translates to:
  /// **'@username or https://t.me/username'**
  String get hintTelegram;

  /// No description provided for @hintWeChat.
  ///
  /// In en, this message translates to:
  /// **'WeChat ID or phone number'**
  String get hintWeChat;

  /// No description provided for @hintWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'+1234567890'**
  String get hintWhatsApp;

  /// No description provided for @hintInstagram.
  ///
  /// In en, this message translates to:
  /// **'@username or profile URL'**
  String get hintInstagram;

  /// No description provided for @imageLabel.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get imageLabel;

  /// No description provided for @imageUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Image URL (optional)'**
  String get imageUrlLabel;

  /// Title for publishing product or service screen
  ///
  /// In en, this message translates to:
  /// **'Publish Product/Service'**
  String get publishProductService;

  /// Section title for product/service information
  ///
  /// In en, this message translates to:
  /// **'Product/Service Information'**
  String get productServiceInformation;

  /// Label for product/service name field
  ///
  /// In en, this message translates to:
  /// **'Product/Service Name *'**
  String get productServiceName;

  /// Validation message for product/service name
  ///
  /// In en, this message translates to:
  /// **'Please enter product/service name'**
  String get pleaseEnterProductServiceName;

  /// Hint text for product/service name field
  ///
  /// In en, this message translates to:
  /// **'Enter product or service name'**
  String get enterProductServiceNameHint;

  /// No description provided for @enterBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Enter your business name'**
  String get enterBusinessName;

  /// Label for business name field during signup
  ///
  /// In en, this message translates to:
  /// **'Business Name *'**
  String get businessName;

  /// Validation message for business name during signup
  ///
  /// In en, this message translates to:
  /// **'Please enter business name'**
  String get pleaseEnterBusinessNameSignup;

  /// Hint text for business name field during signup
  ///
  /// In en, this message translates to:
  /// **'Enter your business name'**
  String get enterBusinessNameHintSignup;

  /// Button text to complete business registration
  ///
  /// In en, this message translates to:
  /// **'Complete Registration'**
  String get completeRegistration;

  /// Message shown on business setup tutorial screen
  ///
  /// In en, this message translates to:
  /// **'Complete your business setup to get started'**
  String get completeBusinessSetupToGetStarted;

  /// Button text to skip business setup for now
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get completeLater;

  /// Button text to complete business setup from profile
  ///
  /// In en, this message translates to:
  /// **'Setup Business'**
  String get completeBusinessSetup;

  /// Description text shown above the business setup form
  ///
  /// In en, this message translates to:
  /// **'Complete your business profile to start connecting with customers and growing your business.'**
  String get businessSetupDescription;

  /// Label for target audience selection (B2C, B2B, Both)
  ///
  /// In en, this message translates to:
  /// **'Target Audience'**
  String get targetAudience;

  /// Business to Consumer option
  ///
  /// In en, this message translates to:
  /// **'Business to Consumer (B2C)'**
  String get b2c;

  /// Business to Business option
  ///
  /// In en, this message translates to:
  /// **'Business to Business (B2B)'**
  String get b2b;

  /// Both B2C and B2B option
  ///
  /// In en, this message translates to:
  /// **'Both (B2C and B2B)'**
  String get both;

  /// Telegram username field label
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get telegram;

  /// WeChat field label
  ///
  /// In en, this message translates to:
  /// **'WeChat'**
  String get wechat;

  /// Company photos field label
  ///
  /// In en, this message translates to:
  /// **'Company Photos'**
  String get companyPhotos;

  /// Add company photo button label
  ///
  /// In en, this message translates to:
  /// **'Add Company Photo'**
  String get addCompanyPhoto;

  /// Business availability times field label
  ///
  /// In en, this message translates to:
  /// **'Availability Times'**
  String get availability;

  /// Publish button text
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publish;

  /// No description provided for @chooseCategoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the category that best describes your business.'**
  String get chooseCategoryDescription;

  /// No description provided for @provideBusinessDetails.
  ///
  /// In en, this message translates to:
  /// **'Provide your business details.'**
  String get provideBusinessDetails;

  /// No description provided for @uploadLogoDescription.
  ///
  /// In en, this message translates to:
  /// **'Upload a logo to make your business stand out.'**
  String get uploadLogoDescription;

  /// No description provided for @tellUsAboutCustomers.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your customers.'**
  String get tellUsAboutCustomers;

  /// No description provided for @addContactInformation.
  ///
  /// In en, this message translates to:
  /// **'Add your contact information for customers to reach you.'**
  String get addContactInformation;

  /// No description provided for @completeBusinessProfile.
  ///
  /// In en, this message translates to:
  /// **'Add photos and set your availability to complete your business profile.'**
  String get completeBusinessProfile;

  /// No description provided for @businessLogo.
  ///
  /// In en, this message translates to:
  /// **'Business Logo'**
  String get businessLogo;

  /// No description provided for @invalidImageFormat.
  ///
  /// In en, this message translates to:
  /// **'Please select a JPG or PNG file.'**
  String get invalidImageFormat;

  /// No description provided for @imageFormatHint.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG up to 10MB'**
  String get imageFormatHint;

  /// No description provided for @failedToPickImage.
  ///
  /// In en, this message translates to:
  /// **'Unable to select image. Please try again.'**
  String get failedToPickImage;

  /// No description provided for @myBusinessesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No businesses yet'**
  String get myBusinessesEmptyTitle;

  /// No description provided for @myBusinessesEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Add your first listing here, then come back anytime to add another business under the same account.'**
  String get myBusinessesEmptyDescription;

  /// No description provided for @addBusiness.
  ///
  /// In en, this message translates to:
  /// **'Add business'**
  String get addBusiness;

  /// No description provided for @addBusinessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a polished listing customers can trust.'**
  String get addBusinessSubtitle;

  /// No description provided for @businessStatusVisibleVerified.
  ///
  /// In en, this message translates to:
  /// **'Visible · Verified'**
  String get businessStatusVisibleVerified;

  /// No description provided for @businessStatusVisible.
  ///
  /// In en, this message translates to:
  /// **'Visible'**
  String get businessStatusVisible;

  /// No description provided for @businessStatusHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get businessStatusHidden;

  /// No description provided for @noAddressAddedYet.
  ///
  /// In en, this message translates to:
  /// **'No address added yet'**
  String get noAddressAddedYet;

  /// No description provided for @viewListing.
  ///
  /// In en, this message translates to:
  /// **'View Listing'**
  String get viewListing;

  /// No description provided for @editAndHours.
  ///
  /// In en, this message translates to:
  /// **'Edit & Hours'**
  String get editAndHours;

  /// No description provided for @eyeBrowBusiness.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get eyeBrowBusiness;

  /// No description provided for @createBusinessIdentityTitle.
  ///
  /// In en, this message translates to:
  /// **'Make the first impression clear.'**
  String get createBusinessIdentityTitle;

  /// No description provided for @createBusinessIdentityDescription.
  ///
  /// In en, this message translates to:
  /// **'Add the essentials people scan first: name, category, and a short description.'**
  String get createBusinessIdentityDescription;

  /// No description provided for @eyeBrowPresence.
  ///
  /// In en, this message translates to:
  /// **'Presence'**
  String get eyeBrowPresence;

  /// No description provided for @createBusinessPresenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Share how people can reach you.'**
  String get createBusinessPresenceTitle;

  /// No description provided for @createBusinessPresenceDescription.
  ///
  /// In en, this message translates to:
  /// **'Address, phone, email, and website can all be refined later.'**
  String get createBusinessPresenceDescription;

  /// No description provided for @eyeBrowBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get eyeBrowBrand;

  /// No description provided for @createBusinessBrandTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a logo that feels recognizable.'**
  String get createBusinessBrandTitle;

  /// No description provided for @createBusinessBrandDescription.
  ///
  /// In en, this message translates to:
  /// **'A square logo or wordmark makes the listing feel finished from day one.'**
  String get createBusinessBrandDescription;

  /// No description provided for @createBusinessDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your business or services'**
  String get createBusinessDescriptionHint;

  /// No description provided for @createBusinessAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your business address'**
  String get createBusinessAddressHint;

  /// No description provided for @createBusinessPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get createBusinessPhoneHint;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @uploadLogo.
  ///
  /// In en, this message translates to:
  /// **'Upload logo'**
  String get uploadLogo;

  /// No description provided for @logoSelected.
  ///
  /// In en, this message translates to:
  /// **'Logo selected'**
  String get logoSelected;

  /// No description provided for @tapToChooseImage.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose an image.'**
  String get tapToChooseImage;

  /// No description provided for @tapToReplaceImage.
  ///
  /// In en, this message translates to:
  /// **'Tap to replace it.'**
  String get tapToReplaceImage;

  /// No description provided for @errorBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your business name'**
  String get errorBusinessName;

  /// No description provided for @errorBusinessCategory.
  ///
  /// In en, this message translates to:
  /// **'Please choose a category.'**
  String get errorBusinessCategory;

  /// No description provided for @errorWebsiteLink.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid website link'**
  String get errorWebsiteLink;

  /// No description provided for @exceptionBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business could not be created'**
  String get exceptionBusiness;

  /// No description provided for @createButton.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createButton;

  /// No description provided for @visits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get visits;

  /// No description provided for @conversion.
  ///
  /// In en, this message translates to:
  /// **'Conversion'**
  String get conversion;

  /// No description provided for @visitors.
  ///
  /// In en, this message translates to:
  /// **'Visitors'**
  String get visitors;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @views.
  ///
  /// In en, this message translates to:
  /// **'views'**
  String get views;

  /// No description provided for @clicks.
  ///
  /// In en, this message translates to:
  /// **'clicks'**
  String get clicks;

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'days left'**
  String get daysLeft;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @pendingRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingRequests;

  /// No description provided for @totalRequests.
  ///
  /// In en, this message translates to:
  /// **'Total Requests'**
  String get totalRequests;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @serviceRequests.
  ///
  /// In en, this message translates to:
  /// **'Service Requests'**
  String get serviceRequests;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Metrics'**
  String get statistics;

  /// No description provided for @recommendation.
  ///
  /// In en, this message translates to:
  /// **'Recommendation'**
  String get recommendation;

  /// No description provided for @partnershipSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Possible Partners'**
  String get partnershipSuggestions;

  /// Description text for metric detail screen
  ///
  /// In en, this message translates to:
  /// **'Detailed view and trends for {metric}. Use the timeframe selector to inspect historical data and key summary metrics below.'**
  String metricDetailDescription(String metric);

  /// 24 hour label
  ///
  /// In en, this message translates to:
  /// **'24h'**
  String get timeframe24h;

  /// 7 day label
  ///
  /// In en, this message translates to:
  /// **'7d'**
  String get timeframe7d;

  /// No description provided for @timeframe7.
  ///
  /// In en, this message translates to:
  /// **'7d'**
  String get timeframe7;

  /// 30 day label (duplicate key for compatibility)
  ///
  /// In en, this message translates to:
  /// **'30d'**
  String get timeframe30d;

  /// 30 day label
  ///
  /// In en, this message translates to:
  /// **'30d'**
  String get timeframe30;

  /// 90 day label (duplicate key for compatibility)
  ///
  /// In en, this message translates to:
  /// **'90d'**
  String get timeframe90d;

  /// 90 day label
  ///
  /// In en, this message translates to:
  /// **'90d'**
  String get timeframe90;

  /// Calendar barrier label
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// Custom label
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// Label showing how many points are displayed
  ///
  /// In en, this message translates to:
  /// **'Last {count} points'**
  String lastPoints(int count);

  /// No description provided for @updatedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Updated just now'**
  String get updatedJustNow;

  /// No description provided for @minLabel.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get minLabel;

  /// No description provided for @avgLabel.
  ///
  /// In en, this message translates to:
  /// **'Avg'**
  String get avgLabel;

  /// No description provided for @maxLabel.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get maxLabel;

  /// No description provided for @periodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get periodLabel;

  /// No description provided for @changeLabel.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeLabel;

  /// No description provided for @peakLabel.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get peakLabel;

  /// No description provided for @lowestLabel.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get lowestLabel;

  /// No description provided for @createOffer.
  ///
  /// In en, this message translates to:
  /// **'Create Offer'**
  String get createOffer;

  /// No description provided for @editOffer.
  ///
  /// In en, this message translates to:
  /// **'Edit Offer'**
  String get editOffer;

  /// No description provided for @newOffer.
  ///
  /// In en, this message translates to:
  /// **'New Offer'**
  String get newOffer;

  /// No description provided for @offerDetails.
  ///
  /// In en, this message translates to:
  /// **'Offer Details'**
  String get offerDetails;

  /// No description provided for @offerTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get offerTitle;

  /// No description provided for @enterOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter offer title'**
  String get enterOfferTitle;

  /// No description provided for @pleaseEnterOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter offer title'**
  String get pleaseEnterOfferTitle;

  /// No description provided for @enterOfferDescription.
  ///
  /// In en, this message translates to:
  /// **'Describe your offer'**
  String get enterOfferDescription;

  /// No description provided for @pricing.
  ///
  /// In en, this message translates to:
  /// **'Pricing'**
  String get pricing;

  /// No description provided for @discountPercent.
  ///
  /// In en, this message translates to:
  /// **'Discount %'**
  String get discountPercent;

  /// No description provided for @promoCode.
  ///
  /// In en, this message translates to:
  /// **'Promo Code'**
  String get promoCode;

  /// No description provided for @originalPrice.
  ///
  /// In en, this message translates to:
  /// **'Original Price'**
  String get originalPrice;

  /// No description provided for @offerPrice.
  ///
  /// In en, this message translates to:
  /// **'Offer Price'**
  String get offerPrice;

  /// No description provided for @validity.
  ///
  /// In en, this message translates to:
  /// **'Validity'**
  String get validity;

  /// No description provided for @expirationDate.
  ///
  /// In en, this message translates to:
  /// **'Expiration Date'**
  String get expirationDate;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAndConditions;

  /// No description provided for @enterTerms.
  ///
  /// In en, this message translates to:
  /// **'Enter terms and conditions'**
  String get enterTerms;

  /// No description provided for @publishOffer.
  ///
  /// In en, this message translates to:
  /// **'Publish Offer'**
  String get publishOffer;

  /// No description provided for @updateOffer.
  ///
  /// In en, this message translates to:
  /// **'Update Offer'**
  String get updateOffer;

  /// No description provided for @offerCreated.
  ///
  /// In en, this message translates to:
  /// **'Offer created successfully!'**
  String get offerCreated;

  /// No description provided for @offerUpdated.
  ///
  /// In en, this message translates to:
  /// **'Offer updated successfully!'**
  String get offerUpdated;

  /// No description provided for @offerDeleted.
  ///
  /// In en, this message translates to:
  /// **'Offer deleted successfully!'**
  String get offerDeleted;

  /// No description provided for @deleteOffer.
  ///
  /// In en, this message translates to:
  /// **'Delete Offer'**
  String get deleteOffer;

  /// No description provided for @deleteOfferConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this offer?'**
  String get deleteOfferConfirmation;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @noActiveOffers.
  ///
  /// In en, this message translates to:
  /// **'No active offers'**
  String get noActiveOffers;

  /// No description provided for @noExpiredOffers.
  ///
  /// In en, this message translates to:
  /// **'No expired offers'**
  String get noExpiredOffers;

  /// No description provided for @createFirstOffer.
  ///
  /// In en, this message translates to:
  /// **'Create your first offer to attract customers!'**
  String get createFirstOffer;

  /// No description provided for @activeOffersTitle.
  ///
  /// In en, this message translates to:
  /// **'Active Offers'**
  String get activeOffersTitle;

  /// No description provided for @expiredOffersTitle.
  ///
  /// In en, this message translates to:
  /// **'Expired Offers'**
  String get expiredOffersTitle;

  /// No description provided for @connectionRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection Requests'**
  String get connectionRequestsTitle;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @activeOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get activeOffers;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @b2bOffers.
  ///
  /// In en, this message translates to:
  /// **'B2B Offers'**
  String get b2bOffers;

  /// No description provided for @incoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get incoming;

  /// No description provided for @outgoing.
  ///
  /// In en, this message translates to:
  /// **'Outgoing'**
  String get outgoing;

  /// No description provided for @noIncomingOffers.
  ///
  /// In en, this message translates to:
  /// **'No incoming offers'**
  String get noIncomingOffers;

  /// No description provided for @noOutgoingOffers.
  ///
  /// In en, this message translates to:
  /// **'No outgoing offers'**
  String get noOutgoingOffers;

  /// No description provided for @sendOffer.
  ///
  /// In en, this message translates to:
  /// **'Send Offer'**
  String get sendOffer;

  /// No description provided for @bookService.
  ///
  /// In en, this message translates to:
  /// **'Book Service'**
  String get bookService;

  /// No description provided for @noBusinessSelected.
  ///
  /// In en, this message translates to:
  /// **'No business selected'**
  String get noBusinessSelected;

  /// No description provided for @offerAccepted.
  ///
  /// In en, this message translates to:
  /// **'Offer accepted'**
  String get offerAccepted;

  /// No description provided for @offerRejected.
  ///
  /// In en, this message translates to:
  /// **'Offer rejected'**
  String get offerRejected;

  /// No description provided for @offerCancelled.
  ///
  /// In en, this message translates to:
  /// **'Offer cancelled'**
  String get offerCancelled;

  /// No description provided for @offerSentSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Offer sent successfully'**
  String get offerSentSuccessfully;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @partnership.
  ///
  /// In en, this message translates to:
  /// **'Partnership'**
  String get partnership;

  /// No description provided for @collaboration.
  ///
  /// In en, this message translates to:
  /// **'Collaboration'**
  String get collaboration;

  /// No description provided for @wholesale.
  ///
  /// In en, this message translates to:
  /// **'Wholesale'**
  String get wholesale;

  /// No description provided for @referral.
  ///
  /// In en, this message translates to:
  /// **'Referral'**
  String get referral;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @sendingTo.
  ///
  /// In en, this message translates to:
  /// **'Sending to'**
  String get sendingTo;

  /// No description provided for @offerType.
  ///
  /// In en, this message translates to:
  /// **'Offer Type'**
  String get offerType;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @pleaseEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title'**
  String get pleaseEnterTitle;

  /// No description provided for @offerDescription.
  ///
  /// In en, this message translates to:
  /// **'Describe your offer...'**
  String get offerDescription;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get terms;

  /// No description provided for @offerTerms.
  ///
  /// In en, this message translates to:
  /// **'Enter terms and conditions...'**
  String get offerTerms;

  /// No description provided for @proposedValue.
  ///
  /// In en, this message translates to:
  /// **'Proposed Value'**
  String get proposedValue;

  /// No description provided for @timeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timeline;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @connectionRequestDetails.
  ///
  /// In en, this message translates to:
  /// **'Connection Request'**
  String get connectionRequestDetails;

  /// No description provided for @validUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid Until'**
  String get validUntil;

  /// No description provided for @respondedAt.
  ///
  /// In en, this message translates to:
  /// **'Responded At'**
  String get respondedAt;

  /// No description provided for @responseMessage.
  ///
  /// In en, this message translates to:
  /// **'Response Message'**
  String get responseMessage;

  /// No description provided for @businessId.
  ///
  /// In en, this message translates to:
  /// **'Business ID'**
  String get businessId;

  /// No description provided for @trendingNow.
  ///
  /// In en, this message translates to:
  /// **'Trending Now'**
  String get trendingNow;

  /// No description provided for @potentialPartners.
  ///
  /// In en, this message translates to:
  /// **'Potential Partners'**
  String get potentialPartners;

  /// No description provided for @matchesYourPreferences.
  ///
  /// In en, this message translates to:
  /// **'Matches your preferences'**
  String get matchesYourPreferences;

  /// No description provided for @highlyRated.
  ///
  /// In en, this message translates to:
  /// **'Highly rated'**
  String get highlyRated;

  /// No description provided for @popular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get popular;

  /// No description provided for @nearYou.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get nearYou;

  /// No description provided for @inYourArea.
  ///
  /// In en, this message translates to:
  /// **'In your area'**
  String get inYourArea;

  /// No description provided for @featured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get featured;

  /// No description provided for @newBusiness.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newBusiness;

  /// No description provided for @hasOffers.
  ///
  /// In en, this message translates to:
  /// **'Has offers'**
  String get hasOffers;

  /// No description provided for @complementaryServices.
  ///
  /// In en, this message translates to:
  /// **'Complementary services'**
  String get complementaryServices;

  /// No description provided for @sameIndustry.
  ///
  /// In en, this message translates to:
  /// **'Same industry'**
  String get sameIndustry;

  /// No description provided for @similarScale.
  ///
  /// In en, this message translates to:
  /// **'Similar scale'**
  String get similarScale;

  /// No description provided for @partnerDetails.
  ///
  /// In en, this message translates to:
  /// **'Partner Details'**
  String get partnerDetails;

  /// No description provided for @whyRecommended.
  ///
  /// In en, this message translates to:
  /// **'Why Recommended'**
  String get whyRecommended;

  /// No description provided for @partnershipOpportunity.
  ///
  /// In en, this message translates to:
  /// **'Partnership Opportunity'**
  String get partnershipOpportunity;

  /// No description provided for @considerCollaboration.
  ///
  /// In en, this message translates to:
  /// **'This business could be a great collaboration partner'**
  String get considerCollaboration;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get scanQr;

  /// No description provided for @couponUsageCount.
  ///
  /// In en, this message translates to:
  /// **'Used {count} times'**
  String couponUsageCount(int count);

  /// No description provided for @discountPercentLabel.
  ///
  /// In en, this message translates to:
  /// **'{value}% off'**
  String discountPercentLabel(String value);

  /// No description provided for @discountAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'{value} off'**
  String discountAmountLabel(String value);

  /// No description provided for @similarTargetMarket.
  ///
  /// In en, this message translates to:
  /// **'Similar target market'**
  String get similarTargetMarket;

  /// No description provided for @geographicProximity.
  ///
  /// In en, this message translates to:
  /// **'Geographic proximity'**
  String get geographicProximity;

  /// No description provided for @successfulPastCollaborations.
  ///
  /// In en, this message translates to:
  /// **'Successful past collaborations'**
  String get successfulPastCollaborations;

  /// No description provided for @industryLeader.
  ///
  /// In en, this message translates to:
  /// **'Industry leader'**
  String get industryLeader;

  /// No description provided for @growthPotential.
  ///
  /// In en, this message translates to:
  /// **'Growth potential'**
  String get growthPotential;

  /// No description provided for @youMightAlsoLike.
  ///
  /// In en, this message translates to:
  /// **'You Might Also Like'**
  String get youMightAlsoLike;

  /// No description provided for @basedOnYourHistory.
  ///
  /// In en, this message translates to:
  /// **'Based on your history'**
  String get basedOnYourHistory;

  /// No description provided for @similarBusinesses.
  ///
  /// In en, this message translates to:
  /// **'Similar Businesses'**
  String get similarBusinesses;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Message shown when there are no recommendations
  ///
  /// In en, this message translates to:
  /// **'No recommendations available'**
  String get noRecommendations;

  /// No description provided for @noMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessages;

  /// No description provided for @noMessagesBusinessDescription.
  ///
  /// In en, this message translates to:
  /// **'When customers contact you, their messages will appear here.'**
  String get noMessagesBusinessDescription;

  /// No description provided for @noMessagesUserDescription.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation with a business to see messages here.'**
  String get noMessagesUserDescription;

  /// No description provided for @pleaseLogin.
  ///
  /// In en, this message translates to:
  /// **'Please log in to view messages'**
  String get pleaseLogin;

  /// No description provided for @newMessage.
  ///
  /// In en, this message translates to:
  /// **'New Message'**
  String get newMessage;

  /// No description provided for @sendingMessageTo.
  ///
  /// In en, this message translates to:
  /// **'Sending message to'**
  String get sendingMessageTo;

  /// No description provided for @yourMessage.
  ///
  /// In en, this message translates to:
  /// **'Your Message'**
  String get yourMessage;

  /// No description provided for @writeYourMessage.
  ///
  /// In en, this message translates to:
  /// **'Write your message here...'**
  String get writeYourMessage;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send Message'**
  String get sendMessage;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessage;

  /// No description provided for @startConversation.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation'**
  String get startConversation;

  /// Notification title for a new chat message
  ///
  /// In en, this message translates to:
  /// **'New message from {name}'**
  String newMessageFrom(String name);

  /// Validation message when trying to send an empty chat message
  ///
  /// In en, this message translates to:
  /// **'Write a message before sending.'**
  String get messageRequired;

  /// Error message when a chat cannot be opened
  ///
  /// In en, this message translates to:
  /// **'Unable to open chat.'**
  String get failedToOpenChat;

  /// Label for the last message in a conversation
  ///
  /// In en, this message translates to:
  /// **'Last Message'**
  String get lastMessage;

  /// Label for the original message before translation
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get originalMessage;

  /// Title for hidden messages section
  ///
  /// In en, this message translates to:
  /// **'Hidden Messages'**
  String get hiddenMessages;

  /// Button to unhide a chat
  ///
  /// In en, this message translates to:
  /// **'Unhide'**
  String get unhideChat;

  /// Message shown when there are no messages in a conversation
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYet;

  /// Label for unread message count
  ///
  /// In en, this message translates to:
  /// **'unread'**
  String get unread;

  /// Menu option to view user profile
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewProfile;

  /// Menu option for more chat options
  ///
  /// In en, this message translates to:
  /// **'More Options'**
  String get moreOptions;

  /// Camera option for image picker
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// Gallery option for image picker
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// Option to block a user
  ///
  /// In en, this message translates to:
  /// **'Block User'**
  String get blockUser;

  /// Option to delete a chat
  ///
  /// In en, this message translates to:
  /// **'Delete Chat'**
  String get deleteChat;

  /// Option to report a user or chat
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// Message shown when image attachment is not yet implemented
  ///
  /// In en, this message translates to:
  /// **'Image attachment feature coming soon'**
  String get imageAttachmentComingSoon;

  /// Message shown when block user feature is not yet implemented
  ///
  /// In en, this message translates to:
  /// **'Block user feature coming soon'**
  String get blockUserComingSoon;

  /// Message shown when delete chat feature is not yet implemented
  ///
  /// In en, this message translates to:
  /// **'Delete chat feature coming soon'**
  String get deleteChatComingSoon;

  /// Message shown when report feature is not yet implemented
  ///
  /// In en, this message translates to:
  /// **'Report feature coming soon'**
  String get reportComingSoon;

  /// Message shown when user profile view is not yet implemented
  ///
  /// In en, this message translates to:
  /// **'User profile view coming soon'**
  String get userProfileComingSoon;

  /// Error message when message sending fails
  ///
  /// In en, this message translates to:
  /// **'Failed to send message'**
  String get failedToSendMessage;

  /// Menu option to attach a file
  ///
  /// In en, this message translates to:
  /// **'Attach File'**
  String get attachFile;

  /// Menu option to attach an image
  ///
  /// In en, this message translates to:
  /// **'Attach Image'**
  String get attachImage;

  /// Menu option to attach a document
  ///
  /// In en, this message translates to:
  /// **'Attach Document'**
  String get attachDocument;

  /// Filter option to show all chats
  ///
  /// In en, this message translates to:
  /// **'All Chats'**
  String get allChats;

  /// Filter option to show only unread chats
  ///
  /// In en, this message translates to:
  /// **'Unread Only'**
  String get unreadOnly;

  /// Action to mark a chat as unread
  ///
  /// In en, this message translates to:
  /// **'Mark as Unread'**
  String get markAsUnread;

  /// Action to hide a chat
  ///
  /// In en, this message translates to:
  /// **'Hide Chat'**
  String get hideChat;

  /// Indicator that message was delivered
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get messageDelivered;

  /// Indicator that message was read
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get messageRead;

  /// Indicator that message was sent
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get messageSent;

  /// Action to reply to a message
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// Action to forward a message
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get forward;

  /// Action to copy a message
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// Action to delete a message
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteMessage;

  /// Notification that message was copied
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get messageCopied;

  /// No description provided for @bookAppointment.
  ///
  /// In en, this message translates to:
  /// **'Book Appointment'**
  String get bookAppointment;

  /// No description provided for @pleaseSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Please select a date'**
  String get pleaseSelectDate;

  /// No description provided for @pleaseSelectTime.
  ///
  /// In en, this message translates to:
  /// **'Please select a time'**
  String get pleaseSelectTime;

  /// No description provided for @pleaseSelectBusiness.
  ///
  /// In en, this message translates to:
  /// **'Please select a business'**
  String get pleaseSelectBusiness;

  /// No description provided for @publishType.
  ///
  /// In en, this message translates to:
  /// **'Publish Type'**
  String get publishType;

  /// Label for type selection dropdown
  ///
  /// In en, this message translates to:
  /// **'Select Type'**
  String get selectType;

  /// No description provided for @businessServiceProposal.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get businessServiceProposal;

  /// No description provided for @request.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get request;

  /// No description provided for @serviceRequestInformation.
  ///
  /// In en, this message translates to:
  /// **'Service Request Information'**
  String get serviceRequestInformation;

  /// No description provided for @loadingBusinesses.
  ///
  /// In en, this message translates to:
  /// **'Loading businesses...'**
  String get loadingBusinesses;

  /// No description provided for @selectBusiness.
  ///
  /// In en, this message translates to:
  /// **'Select Business'**
  String get selectBusiness;

  /// No description provided for @selectBusinessHint.
  ///
  /// In en, this message translates to:
  /// **'Select a business'**
  String get selectBusinessHint;

  /// No description provided for @serviceName.
  ///
  /// In en, this message translates to:
  /// **'Service Name'**
  String get serviceName;

  /// No description provided for @enterServiceName.
  ///
  /// In en, this message translates to:
  /// **'Enter service name'**
  String get enterServiceName;

  /// No description provided for @pleaseEnterServiceName.
  ///
  /// In en, this message translates to:
  /// **'Please enter service name'**
  String get pleaseEnterServiceName;

  /// No description provided for @preferredDate.
  ///
  /// In en, this message translates to:
  /// **'Preferred Date'**
  String get preferredDate;

  /// No description provided for @preferredTime.
  ///
  /// In en, this message translates to:
  /// **'Preferred Time'**
  String get preferredTime;

  /// No description provided for @preferredDateRange.
  ///
  /// In en, this message translates to:
  /// **'Preferred Date Range'**
  String get preferredDateRange;

  /// No description provided for @enterBookingDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter booking description or special requests...'**
  String get enterBookingDescription;

  /// No description provided for @submitBooking.
  ///
  /// In en, this message translates to:
  /// **'Submit Booking'**
  String get submitBooking;

  /// No description provided for @bookingRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Booking request sent successfully!'**
  String get bookingRequestSent;

  /// No description provided for @partySize.
  ///
  /// In en, this message translates to:
  /// **'Party size'**
  String get partySize;

  /// No description provided for @guest.
  ///
  /// In en, this message translates to:
  /// **'guest'**
  String get guest;

  /// No description provided for @guests.
  ///
  /// In en, this message translates to:
  /// **'guests'**
  String get guests;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @bookingNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Add notes or special requests'**
  String get bookingNotesHint;

  /// No description provided for @bookingDateHint.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get bookingDateHint;

  /// No description provided for @bookingTimeHint.
  ///
  /// In en, this message translates to:
  /// **'HH:MM'**
  String get bookingTimeHint;

  /// No description provided for @selectService.
  ///
  /// In en, this message translates to:
  /// **'Select service'**
  String get selectService;

  /// No description provided for @noAvailableTimes.
  ///
  /// In en, this message translates to:
  /// **'No available times for this date.'**
  String get noAvailableTimes;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmBooking;

  /// No description provided for @rejectBooking.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectBooking;

  /// No description provided for @bookingUpdated.
  ///
  /// In en, this message translates to:
  /// **'Booking updated.'**
  String get bookingUpdated;

  /// No description provided for @failedToUpdateBooking.
  ///
  /// In en, this message translates to:
  /// **'Failed to update booking.'**
  String get failedToUpdateBooking;

  /// No description provided for @enterValidBookingDate.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid date.'**
  String get enterValidBookingDate;

  /// No description provided for @enterValidBookingTime.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid time.'**
  String get enterValidBookingTime;

  /// No description provided for @chooseServiceToSeeTimes.
  ///
  /// In en, this message translates to:
  /// **'Choose a service to see available times.'**
  String get chooseServiceToSeeTimes;

  /// No description provided for @myRecentBookings.
  ///
  /// In en, this message translates to:
  /// **'My Recent Bookings'**
  String get myRecentBookings;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get myBookings;

  /// No description provided for @noBookings.
  ///
  /// In en, this message translates to:
  /// **'No bookings yet'**
  String get noBookings;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @accepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get accepted;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get inProgress;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// Confirmed status label
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmed;

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get created;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @bookingDetails.
  ///
  /// In en, this message translates to:
  /// **'Booking Details'**
  String get bookingDetails;

  /// No description provided for @serviceDetails.
  ///
  /// In en, this message translates to:
  /// **'Service Details'**
  String get serviceDetails;

  /// No description provided for @service.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get service;

  /// No description provided for @scheduledDate.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Date'**
  String get scheduledDate;

  /// No description provided for @scheduledTime.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Time'**
  String get scheduledTime;

  /// No description provided for @estimatedPrice.
  ///
  /// In en, this message translates to:
  /// **'Estimated Price'**
  String get estimatedPrice;

  /// No description provided for @finalPrice.
  ///
  /// In en, this message translates to:
  /// **'Final Price'**
  String get finalPrice;

  /// No description provided for @businessNotes.
  ///
  /// In en, this message translates to:
  /// **'Business Notes'**
  String get businessNotes;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @productDetails.
  ///
  /// In en, this message translates to:
  /// **'Service Details'**
  String get productDetails;

  /// No description provided for @productInfo.
  ///
  /// In en, this message translates to:
  /// **'Service info'**
  String get productInfo;

  /// No description provided for @returns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get returns;

  /// No description provided for @youMayAlsoLike.
  ///
  /// In en, this message translates to:
  /// **'You may also like'**
  String get youMayAlsoLike;

  /// No description provided for @buyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get buyNow;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPrice;

  /// No description provided for @totalPrice.
  ///
  /// In en, this message translates to:
  /// **'Total price'**
  String get totalPrice;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCart;

  /// Review count in parentheses
  ///
  /// In en, this message translates to:
  /// **'({count} Reviews)'**
  String reviewsCount(int count);

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @bust.
  ///
  /// In en, this message translates to:
  /// **'Bust'**
  String get bust;

  /// No description provided for @waist.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get waist;

  /// No description provided for @hips.
  ///
  /// In en, this message translates to:
  /// **'Hips'**
  String get hips;

  /// No description provided for @sizeGuide.
  ///
  /// In en, this message translates to:
  /// **'Size guide'**
  String get sizeGuide;

  /// No description provided for @storePickupAvailability.
  ///
  /// In en, this message translates to:
  /// **'Store pickup availability'**
  String get storePickupAvailability;

  /// No description provided for @selectSizeToCheck.
  ///
  /// In en, this message translates to:
  /// **'Select a size to check store availability and In-Store pickup options.'**
  String get selectSizeToCheck;

  /// No description provided for @checkStores.
  ///
  /// In en, this message translates to:
  /// **'Check stores'**
  String get checkStores;

  /// No description provided for @availableInStock.
  ///
  /// In en, this message translates to:
  /// **'Available in stock'**
  String get availableInStock;

  /// No description provided for @currentlyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Currently unavailable'**
  String get currentlyUnavailable;

  /// No description provided for @selectSize.
  ///
  /// In en, this message translates to:
  /// **'Select Size'**
  String get selectSize;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @selectColor.
  ///
  /// In en, this message translates to:
  /// **'Select Color'**
  String get selectColor;

  /// No description provided for @returnPolicy.
  ///
  /// In en, this message translates to:
  /// **'Free pre-paid returns and exchanges for orders shipped to the US. Get refunded faster with easy online returns and print a FREE pre-paid return SmartLabel@ online! Return or exchange any unused or defective merchandise by mail or at one of our US or Canada store locations. Made to order items cannot be canceled, exchange or returned.'**
  String get returnPolicy;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No Reviews Yet'**
  String get noReviews;

  /// No description provided for @reviewsWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Reviews will appear here when customers leave feedback.'**
  String get reviewsWillAppearHere;

  /// No description provided for @noRatings.
  ///
  /// In en, this message translates to:
  /// **'No ratings'**
  String get noRatings;

  /// Review count text
  ///
  /// In en, this message translates to:
  /// **'Based on {count} Reviews'**
  String basedOnReviews(int count);

  /// Star rating text
  ///
  /// In en, this message translates to:
  /// **'{count} Star'**
  String starRating(int count);

  /// No description provided for @imageUrl.
  ///
  /// In en, this message translates to:
  /// **'Image URL'**
  String get imageUrl;

  /// No description provided for @image_chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get image_chooseFromGallery;

  /// No description provided for @image_uploadFromFile.
  ///
  /// In en, this message translates to:
  /// **'Upload from file'**
  String get image_uploadFromFile;

  /// No description provided for @image_takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get image_takePhoto;

  /// No description provided for @image_removeImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get image_removeImage;

  /// No description provided for @image_changeImage.
  ///
  /// In en, this message translates to:
  /// **'Change image'**
  String get image_changeImage;

  /// No description provided for @image_uploadImage.
  ///
  /// In en, this message translates to:
  /// **'Upload image'**
  String get image_uploadImage;

  /// No description provided for @image_tapToReplaceOrPreview.
  ///
  /// In en, this message translates to:
  /// **'Tap to replace or preview'**
  String get image_tapToReplaceOrPreview;

  /// No description provided for @image_chooseFromGalleryOrCamera.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery or camera'**
  String get image_chooseFromGalleryOrCamera;

  /// No description provided for @image_tapToUpload.
  ///
  /// In en, this message translates to:
  /// **'Tap to upload'**
  String get image_tapToUpload;

  /// No description provided for @image_uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get image_uploading;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @translate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translate;

  /// No description provided for @translating.
  ///
  /// In en, this message translates to:
  /// **'Translating...'**
  String get translating;

  /// No description provided for @translationFailed.
  ///
  /// In en, this message translates to:
  /// **'Translation failed'**
  String get translationFailed;

  /// No description provided for @originalText.
  ///
  /// In en, this message translates to:
  /// **'Original text'**
  String get originalText;

  /// No description provided for @translatedText.
  ///
  /// In en, this message translates to:
  /// **'Translated text'**
  String get translatedText;

  /// No description provided for @showOriginal.
  ///
  /// In en, this message translates to:
  /// **'Show original'**
  String get showOriginal;

  /// No description provided for @showTranslated.
  ///
  /// In en, this message translates to:
  /// **'Show translated'**
  String get showTranslated;

  /// No description provided for @createPost.
  ///
  /// In en, this message translates to:
  /// **'Create Post'**
  String get createPost;

  /// No description provided for @whatWouldYouLikeToPost.
  ///
  /// In en, this message translates to:
  /// **'What would you like to post?'**
  String get whatWouldYouLikeToPost;

  /// No description provided for @chooseContentType.
  ///
  /// In en, this message translates to:
  /// **'Choose the type of content you want to share'**
  String get chooseContentType;

  /// No description provided for @postTypeEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get postTypeEvent;

  /// No description provided for @postTypeEventSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Workshop, meetup, sale'**
  String get postTypeEventSubtitle;

  /// No description provided for @postTypeService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get postTypeService;

  /// No description provided for @postTypeServiceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Consulting, repair, etc.'**
  String get postTypeServiceSubtitle;

  /// No description provided for @postTypeProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get postTypeProduct;

  /// No description provided for @postTypeProductSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sell goods & items'**
  String get postTypeProductSubtitle;

  /// No description provided for @postTypeRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get postTypeRequest;

  /// No description provided for @postTypeRequestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for supplies/help'**
  String get postTypeRequestSubtitle;

  /// No description provided for @pleaseSelectTypeFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select a type first'**
  String get pleaseSelectTypeFirst;

  /// No description provided for @requestFromBusiness.
  ///
  /// In en, this message translates to:
  /// **'Request From (Business) *'**
  String get requestFromBusiness;

  /// No description provided for @whatDoYouNeed.
  ///
  /// In en, this message translates to:
  /// **'What do you need? *'**
  String get whatDoYouNeed;

  /// No description provided for @whatDoYouNeedHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Looking for office supplies'**
  String get whatDoYouNeedHint;

  /// No description provided for @autoLocate.
  ///
  /// In en, this message translates to:
  /// **'Auto Locate'**
  String get autoLocate;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current Location'**
  String get currentLocation;

  /// No description provided for @searchLocations.
  ///
  /// In en, this message translates to:
  /// **'Search locations...'**
  String get searchLocations;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get selectLocation;

  /// No description provided for @turnOnLocationServices.
  ///
  /// In en, this message translates to:
  /// **'Turn on Location Services in your device Settings to search for stores by current location. You can still search by Country/Region, City or Zip Code.'**
  String get turnOnLocationServices;

  /// No description provided for @locationServicesTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Your Location Services are turned off.'**
  String get locationServicesTurnedOff;

  /// No description provided for @placeDetails.
  ///
  /// In en, this message translates to:
  /// **'Place Details'**
  String get placeDetails;

  /// No description provided for @locationInformation.
  ///
  /// In en, this message translates to:
  /// **'Location Information'**
  String get locationInformation;

  /// No description provided for @placeInformation.
  ///
  /// In en, this message translates to:
  /// **'Place Information'**
  String get placeInformation;

  /// No description provided for @noSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'No saved places'**
  String get noSavedPlaces;

  /// No description provided for @savedPlacesWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Your saved places will appear here'**
  String get savedPlacesWillAppearHere;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @walletHistory.
  ///
  /// In en, this message translates to:
  /// **'Wallet history'**
  String get walletHistory;

  /// Return text for wallet
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get returnText;

  /// No description provided for @yourCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Your current balance'**
  String get yourCurrentBalance;

  /// No description provided for @emptyWalletHistory.
  ///
  /// In en, this message translates to:
  /// **'Empty wallet history'**
  String get emptyWalletHistory;

  /// No description provided for @emptyWalletDescription.
  ///
  /// In en, this message translates to:
  /// **'Your wallet transaction history will appear here once you make your first transaction.'**
  String get emptyWalletDescription;

  /// No description provided for @chargeBalance.
  ///
  /// In en, this message translates to:
  /// **'+ Charge Balance'**
  String get chargeBalance;

  /// No description provided for @requestPayment.
  ///
  /// In en, this message translates to:
  /// **'Request payment'**
  String get requestPayment;

  /// No description provided for @paymentRequests.
  ///
  /// In en, this message translates to:
  /// **'Payment requests'**
  String get paymentRequests;

  /// No description provided for @paymentRequestAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get paymentRequestAmount;

  /// No description provided for @paymentRequestAmountHint.
  ///
  /// In en, this message translates to:
  /// **'Enter amount'**
  String get paymentRequestAmountHint;

  /// No description provided for @submitPaymentRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit request'**
  String get submitPaymentRequest;

  /// No description provided for @paymentRequestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Payment request submitted.'**
  String get paymentRequestSubmitted;

  /// No description provided for @paymentRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment request failed. Please try again.'**
  String get paymentRequestFailed;

  /// No description provided for @walletLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load wallet.'**
  String get walletLoadFailed;

  /// No description provided for @invalidPaymentAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount.'**
  String get invalidPaymentAmount;

  /// No description provided for @noPaymentRequests.
  ///
  /// In en, this message translates to:
  /// **'No payment requests yet.'**
  String get noPaymentRequests;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// Payment request creation date
  ///
  /// In en, this message translates to:
  /// **'Requested on {date}'**
  String requestedOn(String date);

  /// No description provided for @continueShopping.
  ///
  /// In en, this message translates to:
  /// **'Continue shopping'**
  String get continueShopping;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @addedToCart.
  ///
  /// In en, this message translates to:
  /// **'Added to cart'**
  String get addedToCart;

  /// No description provided for @clickCheckoutToComplete.
  ///
  /// In en, this message translates to:
  /// **'Click the checkout button to complete the purchase process.'**
  String get clickCheckoutToComplete;

  /// No description provided for @ordered.
  ///
  /// In en, this message translates to:
  /// **'Ordered'**
  String get ordered;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get processing;

  /// No description provided for @packed.
  ///
  /// In en, this message translates to:
  /// **'Packed'**
  String get packed;

  /// No description provided for @shipped.
  ///
  /// In en, this message translates to:
  /// **'Shipped'**
  String get shipped;

  /// No description provided for @delivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// No description provided for @canceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get canceled;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @getFullCode.
  ///
  /// In en, this message translates to:
  /// **'Get full code'**
  String get getFullCode;

  /// No description provided for @shippingInformation.
  ///
  /// In en, this message translates to:
  /// **'Shipping Information'**
  String get shippingInformation;

  /// Order placed date
  ///
  /// In en, this message translates to:
  /// **'Placed on {date}'**
  String placedOn(String date);

  /// No description provided for @cvv.
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get cvv;

  /// No description provided for @searchCountries.
  ///
  /// In en, this message translates to:
  /// **'Search countries...'**
  String get searchCountries;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @selectTime.
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get selectTime;

  /// Title for date range picker modal
  ///
  /// In en, this message translates to:
  /// **'Select Date Range'**
  String get selectDateRange;

  /// Label for start date in range picker
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// Label for end date in range picker
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// Header for quick preset date ranges
  ///
  /// In en, this message translates to:
  /// **'Quick Presets'**
  String get quickPresets;

  /// Done button text
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// Short form of Sunday
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sundayShort;

  /// Short form of Monday
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get mondayShort;

  /// Short form of Tuesday
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get tuesdayShort;

  /// Short form of Wednesday
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get wednesdayShort;

  /// Short form of Thursday
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get thursdayShort;

  /// Short form of Friday
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get fridayShort;

  /// Short form of Saturday
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get saturdayShort;

  /// No description provided for @january.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get january;

  /// No description provided for @february.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get february;

  /// No description provided for @march.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get march;

  /// No description provided for @april.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get april;

  /// No description provided for @may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get may;

  /// No description provided for @june.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get june;

  /// No description provided for @july.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get july;

  /// No description provided for @august.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get august;

  /// No description provided for @september.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get september;

  /// No description provided for @october.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get october;

  /// No description provided for @november.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get november;

  /// No description provided for @december.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get december;

  /// No description provided for @selectMonthYear.
  ///
  /// In en, this message translates to:
  /// **'Select Month & Year'**
  String get selectMonthYear;

  /// No description provided for @selectMonth.
  ///
  /// In en, this message translates to:
  /// **'Select Month'**
  String get selectMonth;

  /// No description provided for @selectYear.
  ///
  /// In en, this message translates to:
  /// **'Select Year'**
  String get selectYear;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @weeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get weeks;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @months.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get months;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @afternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get afternoon;

  /// No description provided for @evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// No description provided for @night.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get night;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'End Time'**
  String get endTime;

  /// No description provided for @hour.
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get hour;

  /// No description provided for @minute.
  ///
  /// In en, this message translates to:
  /// **'Minute'**
  String get minute;

  /// No description provided for @ticketPrice.
  ///
  /// In en, this message translates to:
  /// **'Ticket Price'**
  String get ticketPrice;

  /// Apply settings to all selected days
  ///
  /// In en, this message translates to:
  /// **'Apply to all selected days'**
  String get applyToAllSelectedDays;

  /// Next button text
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Previous button text
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Previous button label
  ///
  /// In en, this message translates to:
  /// **'Prev'**
  String get prev;

  /// Step indicator text
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get step;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// OK button text
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Select option label
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// Details tab label
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @information.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get information;

  /// No description provided for @offers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get offers;

  /// No description provided for @visit.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get visit;

  /// No description provided for @newItemsFreeShipping.
  ///
  /// In en, this message translates to:
  /// **'New items with \nFree shipping'**
  String get newItemsFreeShipping;

  /// No description provided for @blackFriday.
  ///
  /// In en, this message translates to:
  /// **'Black \nfriday'**
  String get blackFriday;

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collection;

  /// No description provided for @grabYoursNow.
  ///
  /// In en, this message translates to:
  /// **'Grab \nyours now'**
  String get grabYoursNow;

  /// No description provided for @summerSale.
  ///
  /// In en, this message translates to:
  /// **'SUMMER \nSALE'**
  String get summerSale;

  /// No description provided for @specialOffer.
  ///
  /// In en, this message translates to:
  /// **'SPECIAL OFFER'**
  String get specialOffer;

  /// No description provided for @shopNow.
  ///
  /// In en, this message translates to:
  /// **'Shop now'**
  String get shopNow;

  /// Discount percentage text
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String percentOff(int percent);

  /// Up to discount percentage
  ///
  /// In en, this message translates to:
  /// **'UP TO {percent}% OFF'**
  String upToPercentOff(int percent);

  /// No description provided for @favoritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Favorites empty'**
  String get favoritesEmpty;

  /// No description provided for @addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add places to favorites'**
  String get addToFavorites;

  /// No description provided for @passwordRecovery.
  ///
  /// In en, this message translates to:
  /// **'Password Recovery'**
  String get passwordRecovery;

  /// No description provided for @enterEmailForRecovery.
  ///
  /// In en, this message translates to:
  /// **'Enter your email to recover your password'**
  String get enterEmailForRecovery;

  /// No description provided for @passwordResetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset link has been sent to your email.'**
  String get passwordResetEmailSent;

  /// Confirmation question
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// Message shown when a business has no services available for booking
  ///
  /// In en, this message translates to:
  /// **'This business has no bookable services yet.'**
  String get noBookableServices;

  /// Error shown when a scanned QR code is not a valid check-in QR code
  ///
  /// In en, this message translates to:
  /// **'This QR code is not a booking check-in code.'**
  String get invalidQrCodeMessage;

  /// Success message after a booking is checked in
  ///
  /// In en, this message translates to:
  /// **'Booking checked in successfully.'**
  String get bookingCheckedInSuccess;

  /// Confirmation message after archiving a chat
  ///
  /// In en, this message translates to:
  /// **'Chat archived'**
  String get chatArchived;

  /// Error message when archiving a chat fails
  ///
  /// In en, this message translates to:
  /// **'Failed to archive chat'**
  String get failedToArchiveChat;

  /// Error message when available booking times cannot be loaded
  ///
  /// In en, this message translates to:
  /// **'Unable to load available times.'**
  String get unableToLoadAvailableTimes;

  /// Message shown when no partner businesses are available for B2B offers
  ///
  /// In en, this message translates to:
  /// **'No eligible partner businesses are available yet.'**
  String get noEligiblePartnerBusinesses;

  /// Confirmation message when a coupon is applied
  ///
  /// In en, this message translates to:
  /// **'Coupon {code} applied'**
  String couponApplied(String code);

  /// Error shown when a business record has no id
  ///
  /// In en, this message translates to:
  /// **'This business is missing an id.'**
  String get businessMissingId;

  /// Button label to add a new bookable service
  ///
  /// In en, this message translates to:
  /// **'Add service'**
  String get addService;

  /// Sheet title when editing an existing bookable service
  ///
  /// In en, this message translates to:
  /// **'Edit service'**
  String get editService;

  /// Button label to create a new bookable service
  ///
  /// In en, this message translates to:
  /// **'Create service'**
  String get createService;

  /// Button label to save changes to an existing bookable service
  ///
  /// In en, this message translates to:
  /// **'Save service'**
  String get saveService;

  /// Hint text for the service price input field
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceHint;

  /// Hint text for the service duration input field
  ///
  /// In en, this message translates to:
  /// **'Duration minutes'**
  String get durationMinutesHint;

  /// Hint text for the max bookings per slot input field
  ///
  /// In en, this message translates to:
  /// **'Max per slot'**
  String get maxPerSlotHint;

  /// Label for the pricing model selector
  ///
  /// In en, this message translates to:
  /// **'Pricing model'**
  String get pricingModel;

  /// Pricing model option: fixed price per booking
  ///
  /// In en, this message translates to:
  /// **'Per booking'**
  String get perBooking;

  /// Pricing model option: price multiplied by party size
  ///
  /// In en, this message translates to:
  /// **'Per guest'**
  String get perGuest;

  /// Toggle label for whether a service requires manual approval
  ///
  /// In en, this message translates to:
  /// **'Requires approval'**
  String get requiresApproval;

  /// Validation error for an invalid or missing service price
  ///
  /// In en, this message translates to:
  /// **'Enter a valid service price.'**
  String get enterValidServicePrice;

  /// Validation error for an invalid or missing service duration
  ///
  /// In en, this message translates to:
  /// **'Enter a valid duration.'**
  String get enterValidDuration;

  /// Validation error for an invalid or missing slot capacity
  ///
  /// In en, this message translates to:
  /// **'Enter a valid slot capacity.'**
  String get enterValidSlotCapacity;

  /// Title of the business editor sheet
  ///
  /// In en, this message translates to:
  /// **'Manage {name}'**
  String manageBusiness(String name);

  /// Subtitle of the business editor sheet
  ///
  /// In en, this message translates to:
  /// **'Update your listing details and booking availability from one place.'**
  String get manageBusinessSubtitle;

  /// Badge shown when a business is verified
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// Section title for the business profile editor
  ///
  /// In en, this message translates to:
  /// **'Business profile'**
  String get businessProfile;

  /// Hint text for the business subcategory field
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get subcategory;

  /// Hint text for the cuisine or business type field
  ///
  /// In en, this message translates to:
  /// **'Cuisine or type'**
  String get cuisineOrType;

  /// Hint text for the price range field
  ///
  /// In en, this message translates to:
  /// **'Price range'**
  String get priceRange;

  /// Hint text for the latitude coordinate field
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// Hint text for the longitude coordinate field
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// Section title for contact details and discovery settings
  ///
  /// In en, this message translates to:
  /// **'Contact and discovery'**
  String get contactAndDiscovery;

  /// Hint text for the photo URLs input field
  ///
  /// In en, this message translates to:
  /// **'Photo URLs, comma separated'**
  String get photoUrlsHint;

  /// Hint text for the amenities input field
  ///
  /// In en, this message translates to:
  /// **'Amenities, comma separated'**
  String get amenitiesHint;

  /// Hint text for the tags input field
  ///
  /// In en, this message translates to:
  /// **'Tags, comma separated'**
  String get tagsHint;

  /// Hint text for the WhatsApp contact field
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// Hint text for the Instagram field
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get instagram;

  /// Label shown when the business listing is visible
  ///
  /// In en, this message translates to:
  /// **'Listing is visible to clients'**
  String get listingVisible;

  /// Label shown when the business listing is hidden
  ///
  /// In en, this message translates to:
  /// **'Listing is hidden from discovery'**
  String get listingHidden;

  /// Section title for the list of bookable services
  ///
  /// In en, this message translates to:
  /// **'Bookable services'**
  String get bookableServices;

  /// Description under the bookable services section header
  ///
  /// In en, this message translates to:
  /// **'These services are the authoritative booking and coupon pricing source.'**
  String get bookableServicesDescription;

  /// Placeholder shown when a business has no bookable services
  ///
  /// In en, this message translates to:
  /// **'No bookable services yet. Add at least one so clients can book with real pricing.'**
  String get noBookableServicesHint;

  /// Section title for the weekly schedule editor
  ///
  /// In en, this message translates to:
  /// **'Weekly availability'**
  String get weeklyAvailability;

  /// Hint text explaining the time format for the schedule editor
  ///
  /// In en, this message translates to:
  /// **'Use 24-hour time like 09:00 and 18:30. Leave break fields empty if you do not need them.'**
  String get weeklyAvailabilityHint;

  /// Button label to save all changes in the business editor
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// Label shown for a day that has no opening hours
  ///
  /// In en, this message translates to:
  /// **'Closed all day'**
  String get closedAllDay;

  /// Hint text for the opening time input field
  ///
  /// In en, this message translates to:
  /// **'Open 09:00'**
  String get openTimeHint;

  /// Hint text for the closing time input field
  ///
  /// In en, this message translates to:
  /// **'Close 18:00'**
  String get closeTimeHint;

  /// Label for the breaks section in the schedule editor
  ///
  /// In en, this message translates to:
  /// **'Breaks'**
  String get breaks;

  /// Button label to add a break period
  ///
  /// In en, this message translates to:
  /// **'Add break'**
  String get addBreak;

  /// Placeholder shown when a day has no break periods
  ///
  /// In en, this message translates to:
  /// **'No breaks'**
  String get noBreaks;

  /// Hint text for the break start time input field
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startHint;

  /// Hint text for the break end time input field
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get endHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
