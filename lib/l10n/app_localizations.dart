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
  /// In ru, this message translates to:
  /// **'РуШан'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get home;

  /// No description provided for @categories.
  ///
  /// In ru, this message translates to:
  /// **'Категории'**
  String get categories;

  /// No description provided for @favorites.
  ///
  /// In ru, this message translates to:
  /// **'Избранное'**
  String get favorites;

  /// No description provided for @search.
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get search;

  /// No description provided for @profile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profile;

  /// No description provided for @popularPlaces.
  ///
  /// In ru, this message translates to:
  /// **'Популярные места'**
  String get popularPlaces;

  /// No description provided for @recommendedPlaces.
  ///
  /// In ru, this message translates to:
  /// **'Рекомендуемые места'**
  String get recommendedPlaces;

  /// No description provided for @bestPlaces.
  ///
  /// In ru, this message translates to:
  /// **'Лучшие места'**
  String get bestPlaces;

  /// No description provided for @mostPopular.
  ///
  /// In ru, this message translates to:
  /// **'Самые популярные'**
  String get mostPopular;

  /// No description provided for @allCategories.
  ///
  /// In ru, this message translates to:
  /// **'Все категории'**
  String get allCategories;

  /// No description provided for @entertainment.
  ///
  /// In ru, this message translates to:
  /// **'Развлечения'**
  String get entertainment;

  /// No description provided for @restaurants.
  ///
  /// In ru, this message translates to:
  /// **'Рестораны'**
  String get restaurants;

  /// No description provided for @services.
  ///
  /// In ru, this message translates to:
  /// **'Услуги'**
  String get services;

  /// No description provided for @businesses.
  ///
  /// In ru, this message translates to:
  /// **'Бизнесы'**
  String get businesses;

  /// No description provided for @welcomeBack.
  ///
  /// In ru, this message translates to:
  /// **'Добро пожаловать!'**
  String get welcomeBack;

  /// No description provided for @loginDescription.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, используя данные, которые вы указали при регистрации.'**
  String get loginDescription;

  /// No description provided for @forgotPassword.
  ///
  /// In ru, this message translates to:
  /// **'Забыли пароль?'**
  String get forgotPassword;

  /// No description provided for @login.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get login;

  /// No description provided for @noAccount.
  ///
  /// In ru, this message translates to:
  /// **'Нет аккаунта?'**
  String get noAccount;

  /// No description provided for @signUp.
  ///
  /// In ru, this message translates to:
  /// **'Зарегистрироваться'**
  String get signUp;

  /// No description provided for @emailAddress.
  ///
  /// In ru, this message translates to:
  /// **'Email адрес'**
  String get emailAddress;

  /// No description provided for @password.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get password;

  /// No description provided for @findPlace.
  ///
  /// In ru, this message translates to:
  /// **'Найти место...'**
  String get findPlace;

  /// No description provided for @account.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт'**
  String get account;

  /// No description provided for @myPlaces.
  ///
  /// In ru, this message translates to:
  /// **'Мои места'**
  String get myPlaces;

  /// No description provided for @addresses.
  ///
  /// In ru, this message translates to:
  /// **'Адреса'**
  String get addresses;

  /// No description provided for @settings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settings;

  /// No description provided for @personalization.
  ///
  /// In ru, this message translates to:
  /// **'Персонализация'**
  String get personalization;

  /// No description provided for @notifications.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get notifications;

  /// No description provided for @off.
  ///
  /// In ru, this message translates to:
  /// **'Выкл'**
  String get off;

  /// No description provided for @language.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get language;

  /// No description provided for @location.
  ///
  /// In ru, this message translates to:
  /// **'Местоположение'**
  String get location;

  /// No description provided for @helpSupport.
  ///
  /// In ru, this message translates to:
  /// **'Помощь и поддержка'**
  String get helpSupport;

  /// No description provided for @getHelp.
  ///
  /// In ru, this message translates to:
  /// **'Получить помощь'**
  String get getHelp;

  /// No description provided for @faq.
  ///
  /// In ru, this message translates to:
  /// **'Часто задаваемые вопросы'**
  String get faq;

  /// No description provided for @logOut.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logOut;

  /// No description provided for @skip.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить'**
  String get skip;

  /// No description provided for @wallet.
  ///
  /// In ru, this message translates to:
  /// **'Кошелек'**
  String get wallet;

  /// No description provided for @walletHistory.
  ///
  /// In ru, this message translates to:
  /// **'История кошелька'**
  String get walletHistory;

  /// Return text for wallet
  ///
  /// In ru, this message translates to:
  /// **'Возврат'**
  String get returnText;

  /// No description provided for @visit.
  ///
  /// In ru, this message translates to:
  /// **'Посещение'**
  String get visit;

  /// No description provided for @letsGetStarted.
  ///
  /// In ru, this message translates to:
  /// **'Давайте начнем!'**
  String get letsGetStarted;

  /// No description provided for @signUpDescription.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите ваши данные для создания аккаунта.'**
  String get signUpDescription;

  /// No description provided for @agreeWith.
  ///
  /// In ru, this message translates to:
  /// **'Я согласен с'**
  String get agreeWith;

  /// No description provided for @termsOfService.
  ///
  /// In ru, this message translates to:
  /// **'Условиями использования'**
  String get termsOfService;

  /// No description provided for @privacyPolicy.
  ///
  /// In ru, this message translates to:
  /// **'политикой конфиденциальности'**
  String get privacyPolicy;

  /// Continue button text
  ///
  /// In ru, this message translates to:
  /// **'Продолжить'**
  String get continueButton;

  /// No description provided for @haveAccount.
  ///
  /// In ru, this message translates to:
  /// **'У вас уже есть аккаунт?'**
  String get haveAccount;

  /// No description provided for @fullName.
  ///
  /// In ru, this message translates to:
  /// **'Полное имя'**
  String get fullName;

  /// No description provided for @confirmPassword.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердите пароль'**
  String get confirmPassword;

  /// No description provided for @enterFullName.
  ///
  /// In ru, this message translates to:
  /// **'Введите ваше полное имя'**
  String get enterFullName;

  /// No description provided for @enterPassword.
  ///
  /// In ru, this message translates to:
  /// **'Введите пароль'**
  String get enterPassword;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердите пароль'**
  String get confirmPasswordHint;

  /// No description provided for @agreeToTermsError.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, согласитесь с условиями использования и политикой конфиденциальности'**
  String get agreeToTermsError;

  /// No description provided for @newItemsFreeShipping.
  ///
  /// In ru, this message translates to:
  /// **'Новые места \nБесплатно'**
  String get newItemsFreeShipping;

  /// No description provided for @blackFriday.
  ///
  /// In ru, this message translates to:
  /// **'Черная \nпятница'**
  String get blackFriday;

  /// No description provided for @collection.
  ///
  /// In ru, this message translates to:
  /// **'Коллекция'**
  String get collection;

  /// No description provided for @grabYoursNow.
  ///
  /// In ru, this message translates to:
  /// **'Получите \nсейчас'**
  String get grabYoursNow;

  /// No description provided for @summerSale.
  ///
  /// In ru, this message translates to:
  /// **'ЛЕТНЯЯ \nРАСПРОДАЖА'**
  String get summerSale;

  /// No description provided for @specialOffer.
  ///
  /// In ru, this message translates to:
  /// **'СПЕЦИАЛЬНОЕ ПРЕДЛОЖЕНИЕ'**
  String get specialOffer;

  /// No description provided for @shopNow.
  ///
  /// In ru, this message translates to:
  /// **'Смотреть сейчас'**
  String get shopNow;

  /// Discount percentage text
  ///
  /// In ru, this message translates to:
  /// **'{percent}% скидка'**
  String percentOff(int percent);

  /// Up to discount percentage
  ///
  /// In ru, this message translates to:
  /// **'ДО {percent}% СКИДКА'**
  String upToPercentOff(int percent);

  /// No description provided for @requiredField.
  ///
  /// In ru, this message translates to:
  /// **'Обязательное поле'**
  String get requiredField;

  /// No description provided for @minimumCharacters.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 8 символов'**
  String get minimumCharacters;

  /// No description provided for @passwordRequirements.
  ///
  /// In ru, this message translates to:
  /// **'Должен содержать буквы, цифры и спец. символы'**
  String get passwordRequirements;

  /// No description provided for @passwordHelperText.
  ///
  /// In ru, this message translates to:
  /// **'Буквы, цифры и спец. символы'**
  String get passwordHelperText;

  /// No description provided for @invalidEmail.
  ///
  /// In ru, this message translates to:
  /// **'Неверный email'**
  String get invalidEmail;

  /// No description provided for @accountType.
  ///
  /// In ru, this message translates to:
  /// **'Тип аккаунта'**
  String get accountType;

  /// No description provided for @individual.
  ///
  /// In ru, this message translates to:
  /// **'Частное лицо'**
  String get individual;

  /// No description provided for @business.
  ///
  /// In ru, this message translates to:
  /// **'Бизнес'**
  String get business;

  /// No description provided for @selectAccountType.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, выберите тип аккаунта'**
  String get selectAccountType;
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
