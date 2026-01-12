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

  /// No description provided for @legalServices.
  ///
  /// In ru, this message translates to:
  /// **'Юридические услуги'**
  String get legalServices;

  /// No description provided for @businesses.
  ///
  /// In ru, this message translates to:
  /// **'Бизнесы'**
  String get businesses;

  /// No description provided for @shops.
  ///
  /// In ru, this message translates to:
  /// **'Магазины'**
  String get shops;

  /// No description provided for @education.
  ///
  /// In ru, this message translates to:
  /// **'Образование'**
  String get education;

  /// No description provided for @health.
  ///
  /// In ru, this message translates to:
  /// **'Здоровье'**
  String get health;

  /// No description provided for @sports.
  ///
  /// In ru, this message translates to:
  /// **'Спорт'**
  String get sports;

  /// No description provided for @beauty.
  ///
  /// In ru, this message translates to:
  /// **'Красота'**
  String get beauty;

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

  /// Placeholder text for email or phone input field
  ///
  /// In ru, this message translates to:
  /// **'Email или телефон'**
  String get emailOrPhone;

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

  /// No description provided for @profileTermsOfService.
  ///
  /// In ru, this message translates to:
  /// **'Условия использования'**
  String get profileTermsOfService;

  /// No description provided for @profilePrivacyPolicy.
  ///
  /// In ru, this message translates to:
  /// **'Политика конфиденциальности'**
  String get profilePrivacyPolicy;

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

  /// No description provided for @firstName.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get firstName;

  /// Метка поля названия бизнеса при регистрации
  ///
  /// In ru, this message translates to:
  /// **'Название бизнеса *'**
  String get businessName;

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

  /// No description provided for @enterFirstName.
  ///
  /// In ru, this message translates to:
  /// **'Введите ваше имя'**
  String get enterFirstName;

  /// No description provided for @enterBusinessName.
  ///
  /// In ru, this message translates to:
  /// **'Введите название бизнеса'**
  String get enterBusinessName;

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

  /// No description provided for @onboardingTitle0.
  ///
  /// In ru, this message translates to:
  /// **'Найдите места для \nразвлечений и услуг'**
  String get onboardingTitle0;

  /// No description provided for @onboardingDescription0.
  ///
  /// In ru, this message translates to:
  /// **'Здесь вы найдете богатое разнообразие мест: рестораны, развлечения, услуги и бизнесы для русской общины в Шанхае.'**
  String get onboardingDescription0;

  /// No description provided for @onboardingTitle1.
  ///
  /// In ru, this message translates to:
  /// **'Сохраняйте любимые \nместа'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDescription1.
  ///
  /// In ru, this message translates to:
  /// **'Добавляйте любые места в избранное, чтобы не пропустить их в будущем.'**
  String get onboardingDescription1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In ru, this message translates to:
  /// **'Отзывы и рейтинги'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDescription2.
  ///
  /// In ru, this message translates to:
  /// **'Читайте отзывы и оценки других пользователей, чтобы выбрать лучшее место.'**
  String get onboardingDescription2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In ru, this message translates to:
  /// **'Карта и навигация'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDescription3.
  ///
  /// In ru, this message translates to:
  /// **'Легко находите места на карте и получайте информацию о том, как до них добраться.'**
  String get onboardingDescription3;

  /// No description provided for @onboardingTitle4.
  ///
  /// In ru, this message translates to:
  /// **'Близлежащие места'**
  String get onboardingTitle4;

  /// No description provided for @onboardingDescription4.
  ///
  /// In ru, this message translates to:
  /// **'Легко находите близлежащие места, просматривайте информацию о них и получайте контакты.'**
  String get onboardingDescription4;

  /// No description provided for @phoneNumber.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get phoneNumber;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In ru, this message translates to:
  /// **'Введите номер телефона'**
  String get enterPhoneNumber;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In ru, this message translates to:
  /// **'Неверный номер телефона'**
  String get invalidPhoneNumber;

  /// No description provided for @loginWithEmail.
  ///
  /// In ru, this message translates to:
  /// **'Войти по Email'**
  String get loginWithEmail;

  /// No description provided for @loginWithPhone.
  ///
  /// In ru, this message translates to:
  /// **'Войти по телефону'**
  String get loginWithPhone;

  /// No description provided for @signUpWithEmail.
  ///
  /// In ru, this message translates to:
  /// **'Регистрация по Email'**
  String get signUpWithEmail;

  /// No description provided for @signUpWithPhone.
  ///
  /// In ru, this message translates to:
  /// **'Регистрация по телефону'**
  String get signUpWithPhone;

  /// No description provided for @authenticationMethod.
  ///
  /// In ru, this message translates to:
  /// **'Способ аутентификации'**
  String get authenticationMethod;

  /// No description provided for @verificationCode.
  ///
  /// In ru, this message translates to:
  /// **'Код подтверждения'**
  String get verificationCode;

  /// No description provided for @enterVerificationCode.
  ///
  /// In ru, this message translates to:
  /// **'Введите код подтверждения'**
  String get enterVerificationCode;

  /// No description provided for @verificationCodeSent.
  ///
  /// In ru, this message translates to:
  /// **'Код подтверждения отправлен'**
  String get verificationCodeSent;

  /// No description provided for @verificationCodeSentTo.
  ///
  /// In ru, this message translates to:
  /// **'Мы отправили код подтверждения на'**
  String get verificationCodeSentTo;

  /// No description provided for @resendCode.
  ///
  /// In ru, this message translates to:
  /// **'Отправить код повторно'**
  String get resendCode;

  /// Обратный отсчет для повторной отправки кода
  ///
  /// In ru, this message translates to:
  /// **'Отправить код повторно через {seconds}с'**
  String resendCodeIn(int seconds);

  /// No description provided for @verify.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить'**
  String get verify;

  /// No description provided for @step.
  ///
  /// In ru, this message translates to:
  /// **'Шаг'**
  String get step;

  /// No description provided for @stepOf.
  ///
  /// In ru, this message translates to:
  /// **'из'**
  String get stepOf;

  /// No description provided for @step1.
  ///
  /// In ru, this message translates to:
  /// **'Основная информация'**
  String get step1;

  /// No description provided for @step2.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждение'**
  String get step2;

  /// No description provided for @step3.
  ///
  /// In ru, this message translates to:
  /// **'Пароль и условия'**
  String get step3;

  /// No description provided for @next.
  ///
  /// In ru, this message translates to:
  /// **'Далее'**
  String get next;

  /// No description provided for @back.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get back;

  /// No description provided for @invalidVerificationCode.
  ///
  /// In ru, this message translates to:
  /// **'Неверный код подтверждения'**
  String get invalidVerificationCode;

  /// No description provided for @codeExpired.
  ///
  /// In ru, this message translates to:
  /// **'Код подтверждения истек'**
  String get codeExpired;

  /// No description provided for @pleaseEnterCode.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите код подтверждения'**
  String get pleaseEnterCode;

  /// No description provided for @verificationCodeSentTitle.
  ///
  /// In ru, this message translates to:
  /// **'Код подтверждения отправлен!'**
  String get verificationCodeSentTitle;

  /// No description provided for @verificationCodeEmailMessage.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, проверьте свою почту и введите 6-значный код ниже:'**
  String get verificationCodeEmailMessage;

  /// No description provided for @verificationCodePhoneMessage.
  ///
  /// In ru, this message translates to:
  /// **'Введите 6-значный код ниже:'**
  String get verificationCodePhoneMessage;

  /// Сообщение о проверке электронной почты для кода подтверждения
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, проверьте вашу электронную почту {email} для получения 6-значного кода подтверждения.'**
  String checkEmailForCode(String email);

  /// No description provided for @checkSpamFolder.
  ///
  /// In ru, this message translates to:
  /// **'Если вы не получили его, проверьте папку со спамом.'**
  String get checkSpamFolder;

  /// No description provided for @rememberMe.
  ///
  /// In ru, this message translates to:
  /// **'Запомнить меня'**
  String get rememberMe;

  /// No description provided for @passwordsMatch.
  ///
  /// In ru, this message translates to:
  /// **'Пароли совпадают'**
  String get passwordsMatch;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In ru, this message translates to:
  /// **'Пароли не совпадают'**
  String get passwordsDoNotMatch;

  /// No description provided for @preferences.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get preferences;

  /// No description provided for @selectLanguage.
  ///
  /// In ru, this message translates to:
  /// **'Выберите язык'**
  String get selectLanguage;

  /// No description provided for @cookiePreferences.
  ///
  /// In ru, this message translates to:
  /// **'Настройки cookie'**
  String get cookiePreferences;

  /// No description provided for @analytics.
  ///
  /// In ru, this message translates to:
  /// **'Аналитика'**
  String get analytics;

  /// No description provided for @analyticsDescription.
  ///
  /// In ru, this message translates to:
  /// **'Файлы cookie аналитики помогают нам улучшать приложение, собирая и сообщая информацию о том, как вы его используете. Они собирают информацию таким образом, который не позволяет напрямую идентифицировать кого-либо.'**
  String get analyticsDescription;

  /// No description provided for @personalizationDescription.
  ///
  /// In ru, this message translates to:
  /// **'Файлы cookie персонализации собирают информацию о вашем использовании этого приложения, чтобы отображать контент и опыт, которые актуальны для вас.'**
  String get personalizationDescription;

  /// No description provided for @marketing.
  ///
  /// In ru, this message translates to:
  /// **'Маркетинг'**
  String get marketing;

  /// No description provided for @marketingDescription.
  ///
  /// In ru, this message translates to:
  /// **'Маркетинговые файлы cookie собирают информацию о вашем использовании этого и других приложений, чтобы включать рекламу и другой маркетинг, который более актуален для вас.'**
  String get marketingDescription;

  /// No description provided for @socialMediaCookies.
  ///
  /// In ru, this message translates to:
  /// **'Файлы cookie социальных сетей'**
  String get socialMediaCookies;

  /// No description provided for @socialMediaCookiesDescription.
  ///
  /// In ru, this message translates to:
  /// **'Эти файлы cookie устанавливаются рядом сервисов социальных сетей, которые мы добавили на сайт, чтобы вы могли делиться нашим контентом с друзьями и сетями.'**
  String get socialMediaCookiesDescription;

  /// No description provided for @myBusinesses.
  ///
  /// In ru, this message translates to:
  /// **'Мои бизнесы'**
  String get myBusinesses;

  /// No description provided for @myBusiness.
  ///
  /// In ru, this message translates to:
  /// **'Мой бизнес'**
  String get myBusiness;

  /// No description provided for @businessAccount.
  ///
  /// In ru, this message translates to:
  /// **'Бизнес аккаунт'**
  String get businessAccount;

  /// No description provided for @visits.
  ///
  /// In ru, this message translates to:
  /// **'Посещения'**
  String get visits;

  /// No description provided for @noResultsFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get noResultsFound;

  /// No description provided for @newPlaces.
  ///
  /// In ru, this message translates to:
  /// **'Новые \nместа'**
  String get newPlaces;

  /// No description provided for @recommended.
  ///
  /// In ru, this message translates to:
  /// **'РЕКОМЕНДУЕМ'**
  String get recommended;

  /// No description provided for @russianCommunity.
  ///
  /// In ru, this message translates to:
  /// **'Русское \nсообщество'**
  String get russianCommunity;

  /// No description provided for @shanghai.
  ///
  /// In ru, this message translates to:
  /// **'Шанхай'**
  String get shanghai;

  /// No description provided for @community.
  ///
  /// In ru, this message translates to:
  /// **'СООБЩЕСТВО'**
  String get community;

  /// No description provided for @category.
  ///
  /// In ru, this message translates to:
  /// **'Категория'**
  String get category;

  /// Заголовок диалога выбора категории
  ///
  /// In ru, this message translates to:
  /// **'Выбрать категорию'**
  String get selectCategory;

  /// No description provided for @allLocations.
  ///
  /// In ru, this message translates to:
  /// **'Все местоположения'**
  String get allLocations;

  /// No description provided for @sortBy.
  ///
  /// In ru, this message translates to:
  /// **'Сортировка'**
  String get sortBy;

  /// No description provided for @noSort.
  ///
  /// In ru, this message translates to:
  /// **'Без сортировки'**
  String get noSort;

  /// No description provided for @sortByRating.
  ///
  /// In ru, this message translates to:
  /// **'По рейтингу'**
  String get sortByRating;

  /// No description provided for @sortByReviews.
  ///
  /// In ru, this message translates to:
  /// **'По количеству отзывов'**
  String get sortByReviews;

  /// No description provided for @sortByName.
  ///
  /// In ru, this message translates to:
  /// **'По названию'**
  String get sortByName;

  /// No description provided for @applyFilters.
  ///
  /// In ru, this message translates to:
  /// **'Применить фильтры'**
  String get applyFilters;

  /// No description provided for @filters.
  ///
  /// In ru, this message translates to:
  /// **'Фильтры'**
  String get filters;

  /// No description provided for @myPublishedBusinesses.
  ///
  /// In ru, this message translates to:
  /// **'Мои опубликованные бизнесы'**
  String get myPublishedBusinesses;

  /// No description provided for @businessPublishedSuccessfully.
  ///
  /// In ru, this message translates to:
  /// **'Бизнес успешно опубликован!'**
  String get businessPublishedSuccessfully;

  /// No description provided for @publishBusiness.
  ///
  /// In ru, this message translates to:
  /// **'Опубликовать бизнес'**
  String get publishBusiness;

  /// No description provided for @businessInformation.
  ///
  /// In ru, this message translates to:
  /// **'Информация о бизнесе'**
  String get businessInformation;

  /// No description provided for @businessNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название бизнеса *'**
  String get businessNameLabel;

  /// No description provided for @enterBusinessNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите название вашего бизнеса'**
  String get enterBusinessNameHint;

  /// No description provided for @pleaseEnterBusinessName.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите название бизнеса'**
  String get pleaseEnterBusinessName;

  /// No description provided for @pleaseSelectCategory.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, выберите категорию'**
  String get pleaseSelectCategory;

  /// No description provided for @descriptionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Описание *'**
  String get descriptionLabel;

  /// No description provided for @describeBusinessHint.
  ///
  /// In ru, this message translates to:
  /// **'Опишите ваш бизнес или услуги'**
  String get describeBusinessHint;

  /// No description provided for @pleaseEnterDescription.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите описание'**
  String get pleaseEnterDescription;

  /// No description provided for @contactInformation.
  ///
  /// In ru, this message translates to:
  /// **'Контактная информация'**
  String get contactInformation;

  /// No description provided for @addressLabel.
  ///
  /// In ru, this message translates to:
  /// **'Адрес *'**
  String get addressLabel;

  /// No description provided for @enterAddressHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите адрес вашего бизнеса'**
  String get enterAddressHint;

  /// No description provided for @pleaseEnterAddress.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите адрес'**
  String get pleaseEnterAddress;

  /// No description provided for @phoneLabel.
  ///
  /// In ru, this message translates to:
  /// **'Телефон *'**
  String get phoneLabel;

  /// No description provided for @pleaseEnterPhone.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите телефон'**
  String get pleaseEnterPhone;

  /// No description provided for @websiteLabel.
  ///
  /// In ru, this message translates to:
  /// **'Веб-сайт (необязательно)'**
  String get websiteLabel;

  /// No description provided for @imageLabel.
  ///
  /// In ru, this message translates to:
  /// **'Изображение'**
  String get imageLabel;

  /// No description provided for @imageUrlLabel.
  ///
  /// In ru, this message translates to:
  /// **'URL изображения (необязательно)'**
  String get imageUrlLabel;

  /// Заголовок экрана публикации товара или услуги
  ///
  /// In ru, this message translates to:
  /// **'Опубликовать товар/услугу'**
  String get publishProductService;

  /// Заголовок раздела информации о товаре/услуге
  ///
  /// In ru, this message translates to:
  /// **'Информация о товаре/услуге'**
  String get productServiceInformation;

  /// Метка поля названия товара/услуги
  ///
  /// In ru, this message translates to:
  /// **'Название товара/услуги *'**
  String get productServiceName;

  /// Сообщение валидации для названия товара/услуги
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите название товара/услуги'**
  String get pleaseEnterProductServiceName;

  /// Подсказка для поля названия товара/услуги
  ///
  /// In ru, this message translates to:
  /// **'Введите название товара или услуги'**
  String get enterProductServiceNameHint;

  /// Сообщение валидации для названия бизнеса при регистрации
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите название бизнеса'**
  String get pleaseEnterBusinessNameSignup;

  /// Подсказка для поля названия бизнеса при регистрации
  ///
  /// In ru, this message translates to:
  /// **'Введите название вашего бизнеса'**
  String get enterBusinessNameHintSignup;

  /// Текст кнопки для завершения регистрации бизнеса
  ///
  /// In ru, this message translates to:
  /// **'Завершить регистрацию'**
  String get completeRegistration;

  /// Сообщение, отображаемое на экране обучения настройке бизнеса
  ///
  /// In ru, this message translates to:
  /// **'Завершите настройку бизнеса, чтобы начать работу'**
  String get completeBusinessSetupToGetStarted;

  /// Текст кнопки для пропуска настройки бизнеса на данный момент
  ///
  /// In ru, this message translates to:
  /// **'Позже'**
  String get completeLater;

  /// Текст кнопки для завершения настройки бизнеса из профиля
  ///
  /// In ru, this message translates to:
  /// **'Настроить бизнес'**
  String get completeBusinessSetup;

  /// Текст кнопки публикации
  ///
  /// In ru, this message translates to:
  /// **'Опубликовать'**
  String get publish;

  /// Сообщение, отображаемое когда нет рекомендаций
  ///
  /// In ru, this message translates to:
  /// **'Рекомендации недоступны'**
  String get noRecommendations;

  /// No description provided for @favoritesEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Избранное пусто'**
  String get favoritesEmpty;

  /// No description provided for @addToFavorites.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте места в избранное'**
  String get addToFavorites;

  /// No description provided for @noPublishedBusinesses.
  ///
  /// In ru, this message translates to:
  /// **'У вас пока нет опубликованных бизнесов'**
  String get noPublishedBusinesses;

  /// No description provided for @recommendedForYou.
  ///
  /// In ru, this message translates to:
  /// **'Рекомендовано для вас'**
  String get recommendedForYou;

  /// No description provided for @noRatings.
  ///
  /// In ru, this message translates to:
  /// **'Нет оценок'**
  String get noRatings;

  /// No description provided for @editProfile.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать профиль'**
  String get editProfile;

  /// No description provided for @name.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get name;

  /// No description provided for @enterYourName.
  ///
  /// In ru, this message translates to:
  /// **'Введите ваше имя'**
  String get enterYourName;

  /// No description provided for @enterYourEmail.
  ///
  /// In ru, this message translates to:
  /// **'Введите ваш email'**
  String get enterYourEmail;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @nameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Имя обязательно'**
  String get nameRequired;

  /// No description provided for @failedToSave.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить'**
  String get failedToSave;

  /// No description provided for @reset.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить'**
  String get reset;

  /// No description provided for @noResults.
  ///
  /// In ru, this message translates to:
  /// **'Нет результатов'**
  String get noResults;

  /// No description provided for @passwordRecovery.
  ///
  /// In ru, this message translates to:
  /// **'Восстановление пароля'**
  String get passwordRecovery;

  /// No description provided for @enterEmailForRecovery.
  ///
  /// In ru, this message translates to:
  /// **'Введите ваш email для восстановления пароля'**
  String get enterEmailForRecovery;

  /// No description provided for @send.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get send;

  /// No description provided for @placeDetails.
  ///
  /// In ru, this message translates to:
  /// **'Детали места'**
  String get placeDetails;

  /// No description provided for @locationInformation.
  ///
  /// In ru, this message translates to:
  /// **'Информация о местоположении'**
  String get locationInformation;

  /// No description provided for @notificationsEnabled.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления включены'**
  String get notificationsEnabled;

  /// No description provided for @emailNotifications.
  ///
  /// In ru, this message translates to:
  /// **'Email уведомления'**
  String get emailNotifications;

  /// No description provided for @enable.
  ///
  /// In ru, this message translates to:
  /// **'Включить'**
  String get enable;

  /// No description provided for @reviews.
  ///
  /// In ru, this message translates to:
  /// **'Отзывы'**
  String get reviews;

  /// No description provided for @information.
  ///
  /// In ru, this message translates to:
  /// **'Информация'**
  String get information;

  /// No description provided for @order.
  ///
  /// In ru, this message translates to:
  /// **'Заказ'**
  String get order;

  /// No description provided for @getFullCode.
  ///
  /// In ru, this message translates to:
  /// **'Получить полный код'**
  String get getFullCode;

  /// No description provided for @continueShopping.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить покупки'**
  String get continueShopping;

  /// No description provided for @checkout.
  ///
  /// In ru, this message translates to:
  /// **'Оформить заказ'**
  String get checkout;

  /// No description provided for @chargeBalance.
  ///
  /// In ru, this message translates to:
  /// **'+ Пополнить баланс'**
  String get chargeBalance;

  /// No description provided for @all.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get all;

  /// No description provided for @searchCountries.
  ///
  /// In ru, this message translates to:
  /// **'Поиск стран...'**
  String get searchCountries;

  /// No description provided for @cvv.
  ///
  /// In ru, this message translates to:
  /// **'CVV'**
  String get cvv;

  /// No description provided for @pleaseEnterValidPhone.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите действительный номер телефона'**
  String get pleaseEnterValidPhone;

  /// No description provided for @pleaseEnterValidEmail.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите действительный email адрес'**
  String get pleaseEnterValidEmail;

  /// No description provided for @phoneNumberMissing.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона отсутствует. Пожалуйста, вернитесь назад и введите номер телефона снова.'**
  String get phoneNumberMissing;

  /// No description provided for @enableNotifications.
  ///
  /// In ru, this message translates to:
  /// **'Включить уведомления'**
  String get enableNotifications;

  /// No description provided for @noReviews.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет отзывов'**
  String get noReviews;

  /// No description provided for @reviewsWillAppearHere.
  ///
  /// In ru, this message translates to:
  /// **'Отзывы появятся здесь, когда клиенты оставят их.'**
  String get reviewsWillAppearHere;

  /// No description provided for @placeInformation.
  ///
  /// In ru, this message translates to:
  /// **'Информация о месте'**
  String get placeInformation;

  /// No description provided for @noSavedPlaces.
  ///
  /// In ru, this message translates to:
  /// **'Нет сохраненных мест'**
  String get noSavedPlaces;

  /// No description provided for @savedPlacesWillAppearHere.
  ///
  /// In ru, this message translates to:
  /// **'Ваши сохраненные места появятся здесь'**
  String get savedPlacesWillAppearHere;

  /// No description provided for @shippingInformation.
  ///
  /// In ru, this message translates to:
  /// **'Информация о доставке'**
  String get shippingInformation;

  /// Дата размещения заказа
  ///
  /// In ru, this message translates to:
  /// **'Размещено {date}'**
  String placedOn(String date);

  /// No description provided for @addedToCart.
  ///
  /// In ru, this message translates to:
  /// **'Добавлено в корзину'**
  String get addedToCart;

  /// No description provided for @clickCheckoutToComplete.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите кнопку оформления заказа, чтобы завершить процесс покупки.'**
  String get clickCheckoutToComplete;

  /// No description provided for @turnOnLocationServices.
  ///
  /// In ru, this message translates to:
  /// **'Включите службы геолокации в настройках устройства, чтобы искать магазины по текущему местоположению. Вы все еще можете искать по стране/региону, городу или почтовому индексу.'**
  String get turnOnLocationServices;

  /// No description provided for @locationServicesTurnedOff.
  ///
  /// In ru, this message translates to:
  /// **'Ваши службы геолокации отключены.'**
  String get locationServicesTurnedOff;

  /// No description provided for @storePickupAvailability.
  ///
  /// In ru, this message translates to:
  /// **'Доступность самовывоза'**
  String get storePickupAvailability;

  /// No description provided for @yourCurrentBalance.
  ///
  /// In ru, this message translates to:
  /// **'Ваш текущий баланс'**
  String get yourCurrentBalance;

  /// No description provided for @emptyWalletHistory.
  ///
  /// In ru, this message translates to:
  /// **'Пустая история кошелька'**
  String get emptyWalletHistory;

  /// No description provided for @emptyWalletDescription.
  ///
  /// In ru, this message translates to:
  /// **'История транзакций вашего кошелька появится здесь после первой транзакции.'**
  String get emptyWalletDescription;

  /// No description provided for @ordered.
  ///
  /// In ru, this message translates to:
  /// **'Заказано'**
  String get ordered;

  /// No description provided for @processing.
  ///
  /// In ru, this message translates to:
  /// **'Обработка'**
  String get processing;

  /// No description provided for @packed.
  ///
  /// In ru, this message translates to:
  /// **'Упаковано'**
  String get packed;

  /// No description provided for @shipped.
  ///
  /// In ru, this message translates to:
  /// **'Отправлено'**
  String get shipped;

  /// No description provided for @delivered.
  ///
  /// In ru, this message translates to:
  /// **'Доставлено'**
  String get delivered;

  /// No description provided for @canceled.
  ///
  /// In ru, this message translates to:
  /// **'Отменено'**
  String get canceled;

  /// Текст количества отзывов
  ///
  /// In ru, this message translates to:
  /// **'На основе {count} отзывов'**
  String basedOnReviews(int count);

  /// Текст рейтинга звезд
  ///
  /// In ru, this message translates to:
  /// **'{count} звезд'**
  String starRating(int count);

  /// No description provided for @failedToSendVerificationCode.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось отправить код подтверждения'**
  String get failedToSendVerificationCode;

  /// No description provided for @invalidPhoneNumberFormat.
  ///
  /// In ru, this message translates to:
  /// **'Неверный формат номера телефона. Пожалуйста, проверьте ваш номер.'**
  String get invalidPhoneNumberFormat;

  /// No description provided for @tooManyVerificationAttempts.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много попыток подтверждения'**
  String get tooManyVerificationAttempts;

  /// No description provided for @tooManyAttemptsMessage.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много попыток подтверждения. Пожалуйста, подождите 1-2 часа перед повторной попыткой или попробуйте с другого устройства или сети.'**
  String get tooManyAttemptsMessage;

  /// No description provided for @smsQuotaExceeded.
  ///
  /// In ru, this message translates to:
  /// **'Превышена квота SMS'**
  String get smsQuotaExceeded;

  /// No description provided for @smsQuotaExceededMessage.
  ///
  /// In ru, this message translates to:
  /// **'Превышена квота отправки SMS. Пожалуйста, свяжитесь со службой поддержки или попробуйте позже.'**
  String get smsQuotaExceededMessage;

  /// No description provided for @phoneNumberRequired.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона обязателен'**
  String get phoneNumberRequired;

  /// No description provided for @verificationCodeSentToPhone.
  ///
  /// In ru, this message translates to:
  /// **'Код подтверждения отправлен!'**
  String get verificationCodeSentToPhone;

  /// Сообщение, показываемое при отправке кода подтверждения на телефон
  ///
  /// In ru, this message translates to:
  /// **'Код отправлен на: {phoneNumber}\n\nПожалуйста, проверьте ваши SMS сообщения. Код должен прийти в течение нескольких секунд.'**
  String codeSentToPhoneMessage(String phoneNumber);

  /// No description provided for @errorOccurred.
  ///
  /// In ru, this message translates to:
  /// **'Произошла ошибка. Пожалуйста, попробуйте снова.'**
  String get errorOccurred;

  /// No description provided for @failedToSaveUserData.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить вашу информацию. Пожалуйста, попробуйте позже.'**
  String get failedToSaveUserData;

  /// No description provided for @unexpectedError.
  ///
  /// In ru, this message translates to:
  /// **'Произошла непредвиденная ошибка. Пожалуйста, попробуйте снова или свяжитесь со службой поддержки, если проблема сохраняется.'**
  String get unexpectedError;

  /// No description provided for @translate.
  ///
  /// In ru, this message translates to:
  /// **'Перевести'**
  String get translate;

  /// No description provided for @translating.
  ///
  /// In ru, this message translates to:
  /// **'Перевод...'**
  String get translating;

  /// No description provided for @createPost.
  ///
  /// In ru, this message translates to:
  /// **'Создать публикацию'**
  String get createPost;

  /// No description provided for @whatWouldYouLikeToPost.
  ///
  /// In ru, this message translates to:
  /// **'Что вы хотите опубликовать?'**
  String get whatWouldYouLikeToPost;

  /// No description provided for @chooseContentType.
  ///
  /// In ru, this message translates to:
  /// **'Выберите тип контента, который хотите опубликовать'**
  String get chooseContentType;

  /// No description provided for @postTypeEvent.
  ///
  /// In ru, this message translates to:
  /// **'Событие'**
  String get postTypeEvent;

  /// No description provided for @postTypeEventSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Мастерская, встреча, распродажа'**
  String get postTypeEventSubtitle;

  /// No description provided for @postTypeService.
  ///
  /// In ru, this message translates to:
  /// **'Услуга'**
  String get postTypeService;

  /// No description provided for @postTypeServiceSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Консультация, ремонт и т.д.'**
  String get postTypeServiceSubtitle;

  /// No description provided for @postTypeProduct.
  ///
  /// In ru, this message translates to:
  /// **'Товар'**
  String get postTypeProduct;

  /// No description provided for @postTypeProductSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Продажа товаров и предметов'**
  String get postTypeProductSubtitle;

  /// No description provided for @postTypeRequest.
  ///
  /// In ru, this message translates to:
  /// **'Запрос'**
  String get postTypeRequest;

  /// No description provided for @postTypeRequestSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Запросите материалы/помощь'**
  String get postTypeRequestSubtitle;

  /// No description provided for @pleaseSelectTypeFirst.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, сначала выберите тип'**
  String get pleaseSelectTypeFirst;

  /// No description provided for @requestFromBusiness.
  ///
  /// In ru, this message translates to:
  /// **'Запрос от (бизнеса) *'**
  String get requestFromBusiness;

  /// No description provided for @whatDoYouNeed.
  ///
  /// In ru, this message translates to:
  /// **'Что вам нужно? *'**
  String get whatDoYouNeed;

  /// No description provided for @whatDoYouNeedHint.
  ///
  /// In ru, this message translates to:
  /// **'Напр., Ищу канцелярские товары'**
  String get whatDoYouNeedHint;

  /// No description provided for @preferredDateRange.
  ///
  /// In ru, this message translates to:
  /// **'Предпочитаемый диапазон дат'**
  String get preferredDateRange;

  /// No description provided for @preferredTime.
  ///
  /// In ru, this message translates to:
  /// **'Предпочтительное время'**
  String get preferredTime;

  /// No description provided for @image_chooseFromGallery.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать из галереи'**
  String get image_chooseFromGallery;

  /// No description provided for @image_uploadFromFile.
  ///
  /// In ru, this message translates to:
  /// **'Загрузить файл'**
  String get image_uploadFromFile;

  /// No description provided for @image_takePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Сделать фото'**
  String get image_takePhoto;

  /// No description provided for @image_removeImage.
  ///
  /// In ru, this message translates to:
  /// **'Удалить изображение'**
  String get image_removeImage;

  /// No description provided for @image_changeImage.
  ///
  /// In ru, this message translates to:
  /// **'Изменить изображение'**
  String get image_changeImage;

  /// No description provided for @image_uploadImage.
  ///
  /// In ru, this message translates to:
  /// **'Загрузить изображение'**
  String get image_uploadImage;

  /// No description provided for @image_tapToReplaceOrPreview.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите, чтобы заменить или просмотреть'**
  String get image_tapToReplaceOrPreview;

  /// No description provided for @image_chooseFromGalleryOrCamera.
  ///
  /// In ru, this message translates to:
  /// **'Выберите из галереи или камеры'**
  String get image_chooseFromGalleryOrCamera;

  /// No description provided for @image_tapToUpload.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите для загрузки'**
  String get image_tapToUpload;

  /// No description provided for @image_uploading.
  ///
  /// In ru, this message translates to:
  /// **'Загрузка...'**
  String get image_uploading;

  /// No description provided for @upload.
  ///
  /// In ru, this message translates to:
  /// **'Загрузить'**
  String get upload;

  /// No description provided for @remove.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get remove;

  /// No description provided for @translationFailed.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка перевода'**
  String get translationFailed;

  /// No description provided for @originalText.
  ///
  /// In ru, this message translates to:
  /// **'Оригинальный текст'**
  String get originalText;

  /// No description provided for @translatedText.
  ///
  /// In ru, this message translates to:
  /// **'Переведенный текст'**
  String get translatedText;

  /// No description provided for @showOriginal.
  ///
  /// In ru, this message translates to:
  /// **'Показать оригинал'**
  String get showOriginal;

  /// No description provided for @verificationCodeExpired.
  ///
  /// In ru, this message translates to:
  /// **'Код подтверждения истек. Пожалуйста, запросите новый.'**
  String get verificationCodeExpired;

  /// No description provided for @verificationError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка подтверждения. Пожалуйста, попробуйте снова.'**
  String get verificationError;

  /// No description provided for @emailNotVerifiedYet.
  ///
  /// In ru, this message translates to:
  /// **'Email еще не подтвержден'**
  String get emailNotVerifiedYet;

  /// Инструкции по подтверждению email
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, нажмите на ссылку подтверждения в письме, отправленном на {email}, затем нажмите \"Проверить снова\".'**
  String emailVerificationInstructions(String email);

  /// No description provided for @failedToPickImage.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось выбрать изображение. Пожалуйста, попробуйте снова.'**
  String get failedToPickImage;

  /// No description provided for @businessLogo.
  ///
  /// In ru, this message translates to:
  /// **'Логотип бизнеса'**
  String get businessLogo;

  /// No description provided for @invalidImageFormat.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, выберите файл JPG или PNG.'**
  String get invalidImageFormat;

  /// No description provided for @buyNow.
  ///
  /// In ru, this message translates to:
  /// **'Купить сейчас'**
  String get buyNow;

  /// No description provided for @unitPrice.
  ///
  /// In ru, this message translates to:
  /// **'Цена за единицу'**
  String get unitPrice;

  /// No description provided for @totalPrice.
  ///
  /// In ru, this message translates to:
  /// **'Общая цена'**
  String get totalPrice;

  /// No description provided for @addToCart.
  ///
  /// In ru, this message translates to:
  /// **'Добавить в корзину'**
  String get addToCart;

  /// No description provided for @productDetails.
  ///
  /// In ru, this message translates to:
  /// **'Детали услуги'**
  String get productDetails;

  /// No description provided for @returns.
  ///
  /// In ru, this message translates to:
  /// **'Возвраты'**
  String get returns;

  /// No description provided for @youMayAlsoLike.
  ///
  /// In ru, this message translates to:
  /// **'Вам также может понравиться'**
  String get youMayAlsoLike;

  /// No description provided for @productInfo.
  ///
  /// In ru, this message translates to:
  /// **'Информация об услуге'**
  String get productInfo;

  /// Количество отзывов в скобках
  ///
  /// In ru, this message translates to:
  /// **'({count} отзывов)'**
  String reviewsCount(int count);

  /// No description provided for @size.
  ///
  /// In ru, this message translates to:
  /// **'Размер'**
  String get size;

  /// No description provided for @bust.
  ///
  /// In ru, this message translates to:
  /// **'Обхват груди'**
  String get bust;

  /// No description provided for @waist.
  ///
  /// In ru, this message translates to:
  /// **'Талия'**
  String get waist;

  /// No description provided for @hips.
  ///
  /// In ru, this message translates to:
  /// **'Бедра'**
  String get hips;

  /// No description provided for @sizeGuide.
  ///
  /// In ru, this message translates to:
  /// **'Таблица размеров'**
  String get sizeGuide;

  /// No description provided for @selectSizeToCheck.
  ///
  /// In ru, this message translates to:
  /// **'Выберите размер, чтобы проверить наличие в магазинах и варианты самовывоза.'**
  String get selectSizeToCheck;

  /// No description provided for @checkStores.
  ///
  /// In ru, this message translates to:
  /// **'Проверить магазины'**
  String get checkStores;

  /// No description provided for @showTranslated.
  ///
  /// In ru, this message translates to:
  /// **'Показать перевод'**
  String get showTranslated;

  /// No description provided for @availableInStock.
  ///
  /// In ru, this message translates to:
  /// **'В наличии'**
  String get availableInStock;

  /// No description provided for @currentlyUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Временно недоступно'**
  String get currentlyUnavailable;

  /// No description provided for @selectSize.
  ///
  /// In ru, this message translates to:
  /// **'Выберите размер'**
  String get selectSize;

  /// No description provided for @quantity.
  ///
  /// In ru, this message translates to:
  /// **'Количество'**
  String get quantity;

  /// No description provided for @selectColor.
  ///
  /// In ru, this message translates to:
  /// **'Выберите цвет'**
  String get selectColor;

  /// No description provided for @returnPolicy.
  ///
  /// In ru, this message translates to:
  /// **'Бесплатный предоплаченный возврат и обмен для заказов, отправленных в США. Получите возврат средств быстрее с помощью простого онлайн-возврата и распечатайте БЕСПЛАТНУЮ предоплаченную этикетку возврата SmartLabel@ онлайн! Верните или обменяйте любой неиспользованный или дефектный товар по почте или в одном из наших магазинов в США или Канаде. Товары, изготовленные на заказ, не могут быть отменены, обменены или возвращены.'**
  String get returnPolicy;

  /// No description provided for @autoLocate.
  ///
  /// In ru, this message translates to:
  /// **'Автоматическое определение'**
  String get autoLocate;

  /// No description provided for @currentLocation.
  ///
  /// In ru, this message translates to:
  /// **'Текущее местоположение'**
  String get currentLocation;

  /// No description provided for @searchLocations.
  ///
  /// In ru, this message translates to:
  /// **'Поиск местоположений...'**
  String get searchLocations;

  /// No description provided for @selectLocation.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать местоположение'**
  String get selectLocation;

  /// Название приложения, отображаемое рядом с логотипом
  ///
  /// In ru, this message translates to:
  /// **'Ориента'**
  String get appName;

  /// No description provided for @myOffers.
  ///
  /// In ru, this message translates to:
  /// **'Мои предложения'**
  String get myOffers;

  /// No description provided for @createOffer.
  ///
  /// In ru, this message translates to:
  /// **'Создать предложение'**
  String get createOffer;

  /// No description provided for @editOffer.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать предложение'**
  String get editOffer;

  /// No description provided for @newOffer.
  ///
  /// In ru, this message translates to:
  /// **'Новое предложение'**
  String get newOffer;

  /// No description provided for @offerDetails.
  ///
  /// In ru, this message translates to:
  /// **'Детали предложения'**
  String get offerDetails;

  /// No description provided for @offerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get offerTitle;

  /// No description provided for @enterOfferTitle.
  ///
  /// In ru, this message translates to:
  /// **'Введите название предложения'**
  String get enterOfferTitle;

  /// No description provided for @pleaseEnterOfferTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите название предложения'**
  String get pleaseEnterOfferTitle;

  /// No description provided for @enterOfferDescription.
  ///
  /// In ru, this message translates to:
  /// **'Опишите ваше предложение'**
  String get enterOfferDescription;

  /// No description provided for @pricing.
  ///
  /// In ru, this message translates to:
  /// **'Цены'**
  String get pricing;

  /// No description provided for @discountPercent.
  ///
  /// In ru, this message translates to:
  /// **'Скидка %'**
  String get discountPercent;

  /// No description provided for @promoCode.
  ///
  /// In ru, this message translates to:
  /// **'Промокод'**
  String get promoCode;

  /// No description provided for @originalPrice.
  ///
  /// In ru, this message translates to:
  /// **'Оригинальная цена'**
  String get originalPrice;

  /// No description provided for @offerPrice.
  ///
  /// In ru, this message translates to:
  /// **'Цена по акции'**
  String get offerPrice;

  /// No description provided for @validity.
  ///
  /// In ru, this message translates to:
  /// **'Срок действия'**
  String get validity;

  /// No description provided for @expirationDate.
  ///
  /// In ru, this message translates to:
  /// **'Дата окончания'**
  String get expirationDate;

  /// No description provided for @selectDate.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать дату'**
  String get selectDate;

  /// No description provided for @termsAndConditions.
  ///
  /// In ru, this message translates to:
  /// **'Условия и правила'**
  String get termsAndConditions;

  /// No description provided for @enterTerms.
  ///
  /// In ru, this message translates to:
  /// **'Введите условия и правила'**
  String get enterTerms;

  /// No description provided for @publishOffer.
  ///
  /// In ru, this message translates to:
  /// **'Опубликовать предложение'**
  String get publishOffer;

  /// No description provided for @updateOffer.
  ///
  /// In ru, this message translates to:
  /// **'Обновить предложение'**
  String get updateOffer;

  /// No description provided for @offerCreated.
  ///
  /// In ru, this message translates to:
  /// **'Предложение успешно создано!'**
  String get offerCreated;

  /// No description provided for @offerUpdated.
  ///
  /// In ru, this message translates to:
  /// **'Предложение успешно обновлено!'**
  String get offerUpdated;

  /// No description provided for @offerDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Предложение успешно удалено!'**
  String get offerDeleted;

  /// No description provided for @deleteOffer.
  ///
  /// In ru, this message translates to:
  /// **'Удалить предложение'**
  String get deleteOffer;

  /// No description provided for @deleteOfferConfirmation.
  ///
  /// In ru, this message translates to:
  /// **'Вы уверены, что хотите удалить это предложение?'**
  String get deleteOfferConfirmation;

  /// No description provided for @active.
  ///
  /// In ru, this message translates to:
  /// **'Активные'**
  String get active;

  /// No description provided for @expired.
  ///
  /// In ru, this message translates to:
  /// **'Истёкшие'**
  String get expired;

  /// No description provided for @noActiveOffers.
  ///
  /// In ru, this message translates to:
  /// **'Нет активных предложений'**
  String get noActiveOffers;

  /// No description provided for @noExpiredOffers.
  ///
  /// In ru, this message translates to:
  /// **'Нет истекших предложений'**
  String get noExpiredOffers;

  /// No description provided for @createFirstOffer.
  ///
  /// In ru, this message translates to:
  /// **'Создайте первое предложение, чтобы привлечь клиентов!'**
  String get createFirstOffer;

  /// No description provided for @connectionRequestsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Запросы на подключение'**
  String get connectionRequestsTitle;

  /// No description provided for @activeOffersTitle.
  ///
  /// In ru, this message translates to:
  /// **'Активные предложения'**
  String get activeOffersTitle;

  /// No description provided for @expiredOffersTitle.
  ///
  /// In ru, this message translates to:
  /// **'Истекшие предложения'**
  String get expiredOffersTitle;

  /// No description provided for @views.
  ///
  /// In ru, this message translates to:
  /// **'просмотров'**
  String get views;

  /// No description provided for @clicks.
  ///
  /// In ru, this message translates to:
  /// **'кликов'**
  String get clicks;

  /// No description provided for @daysLeft.
  ///
  /// In ru, this message translates to:
  /// **'дней осталось'**
  String get daysLeft;

  /// No description provided for @pause.
  ///
  /// In ru, this message translates to:
  /// **'Приостановить'**
  String get pause;

  /// No description provided for @activate.
  ///
  /// In ru, this message translates to:
  /// **'Активировать'**
  String get activate;

  /// No description provided for @messages.
  ///
  /// In ru, this message translates to:
  /// **'Сообщения'**
  String get messages;

  /// No description provided for @noMessages.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет сообщений'**
  String get noMessages;

  /// No description provided for @noMessagesBusinessDescription.
  ///
  /// In ru, this message translates to:
  /// **'Когда клиенты свяжутся с вами, их сообщения появятся здесь.'**
  String get noMessagesBusinessDescription;

  /// No description provided for @noMessagesUserDescription.
  ///
  /// In ru, this message translates to:
  /// **'Начните разговор с бизнесом, чтобы увидеть сообщения здесь.'**
  String get noMessagesUserDescription;

  /// No description provided for @pleaseLogin.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, войдите, чтобы просмотреть сообщения'**
  String get pleaseLogin;

  /// No description provided for @newMessage.
  ///
  /// In ru, this message translates to:
  /// **'Новое сообщение'**
  String get newMessage;

  /// No description provided for @sendingMessageTo.
  ///
  /// In ru, this message translates to:
  /// **'Отправка сообщения'**
  String get sendingMessageTo;

  /// No description provided for @yourMessage.
  ///
  /// In ru, this message translates to:
  /// **'Ваше сообщение'**
  String get yourMessage;

  /// No description provided for @writeYourMessage.
  ///
  /// In ru, this message translates to:
  /// **'Напишите ваше сообщение здесь...'**
  String get writeYourMessage;

  /// No description provided for @sendMessage.
  ///
  /// In ru, this message translates to:
  /// **'Отправить сообщение'**
  String get sendMessage;

  /// No description provided for @typeMessage.
  ///
  /// In ru, this message translates to:
  /// **'Введите сообщение...'**
  String get typeMessage;

  /// No description provided for @startConversation.
  ///
  /// In ru, this message translates to:
  /// **'Начните разговор'**
  String get startConversation;

  /// No description provided for @imageUrl.
  ///
  /// In ru, this message translates to:
  /// **'URL изображения'**
  String get imageUrl;

  /// No description provided for @offers.
  ///
  /// In ru, this message translates to:
  /// **'Акции'**
  String get offers;

  /// No description provided for @description.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get description;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать'**
  String get edit;

  /// No description provided for @bookAppointment.
  ///
  /// In ru, this message translates to:
  /// **'Забронировать встречу'**
  String get bookAppointment;

  /// No description provided for @selectTime.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать время'**
  String get selectTime;

  /// No description provided for @pleaseSelectDate.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, выберите дату'**
  String get pleaseSelectDate;

  /// No description provided for @pleaseSelectTime.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, выберите время'**
  String get pleaseSelectTime;

  /// No description provided for @pleaseSelectBusiness.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, выберите бизнес'**
  String get pleaseSelectBusiness;

  /// No description provided for @publishType.
  ///
  /// In ru, this message translates to:
  /// **'Тип публикации'**
  String get publishType;

  /// Метка для выпадающего списка выбора типа
  ///
  /// In ru, this message translates to:
  /// **'Выберите тип'**
  String get selectType;

  /// No description provided for @businessServiceProposal.
  ///
  /// In ru, this message translates to:
  /// **'Услуга'**
  String get businessServiceProposal;

  /// No description provided for @request.
  ///
  /// In ru, this message translates to:
  /// **'Запрос'**
  String get request;

  /// No description provided for @serviceRequestInformation.
  ///
  /// In ru, this message translates to:
  /// **'Информация о запросе на услугу'**
  String get serviceRequestInformation;

  /// No description provided for @loadingBusinesses.
  ///
  /// In ru, this message translates to:
  /// **'Загрузка бизнесов...'**
  String get loadingBusinesses;

  /// No description provided for @selectBusiness.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать бизнес'**
  String get selectBusiness;

  /// No description provided for @selectBusinessHint.
  ///
  /// In ru, this message translates to:
  /// **'Выберите бизнес'**
  String get selectBusinessHint;

  /// No description provided for @serviceName.
  ///
  /// In ru, this message translates to:
  /// **'Название услуги'**
  String get serviceName;

  /// No description provided for @enterServiceName.
  ///
  /// In ru, this message translates to:
  /// **'Введите название услуги'**
  String get enterServiceName;

  /// No description provided for @pleaseEnterServiceName.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите название услуги'**
  String get pleaseEnterServiceName;

  /// No description provided for @preferredDate.
  ///
  /// In ru, this message translates to:
  /// **'Предпочтительная дата'**
  String get preferredDate;

  /// No description provided for @enterBookingDescription.
  ///
  /// In ru, this message translates to:
  /// **'Введите описание бронирования или особые пожелания...'**
  String get enterBookingDescription;

  /// No description provided for @submitBooking.
  ///
  /// In ru, this message translates to:
  /// **'Отправить запрос'**
  String get submitBooking;

  /// No description provided for @bookingRequestSent.
  ///
  /// In ru, this message translates to:
  /// **'Запрос на бронирование успешно отправлен!'**
  String get bookingRequestSent;

  /// No description provided for @myRecentBookings.
  ///
  /// In ru, this message translates to:
  /// **'Мои недавние бронирования'**
  String get myRecentBookings;

  /// No description provided for @viewAll.
  ///
  /// In ru, this message translates to:
  /// **'Посмотреть все'**
  String get viewAll;

  /// No description provided for @pending.
  ///
  /// In ru, this message translates to:
  /// **'В ожидании'**
  String get pending;

  /// No description provided for @accepted.
  ///
  /// In ru, this message translates to:
  /// **'Принято'**
  String get accepted;

  /// No description provided for @inProgress.
  ///
  /// In ru, this message translates to:
  /// **'В процессе'**
  String get inProgress;

  /// No description provided for @completed.
  ///
  /// In ru, this message translates to:
  /// **'Завершено'**
  String get completed;

  /// No description provided for @rejected.
  ///
  /// In ru, this message translates to:
  /// **'Отклонено'**
  String get rejected;

  /// No description provided for @cancelled.
  ///
  /// In ru, this message translates to:
  /// **'Отменено'**
  String get cancelled;

  /// No description provided for @myBookings.
  ///
  /// In ru, this message translates to:
  /// **'Бронь'**
  String get myBookings;

  /// No description provided for @noBookings.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет бронирований'**
  String get noBookings;

  /// No description provided for @created.
  ///
  /// In ru, this message translates to:
  /// **'Создано'**
  String get created;

  /// No description provided for @bookingDetails.
  ///
  /// In ru, this message translates to:
  /// **'Детали бронирования'**
  String get bookingDetails;

  /// No description provided for @status.
  ///
  /// In ru, this message translates to:
  /// **'Статус'**
  String get status;

  /// No description provided for @serviceDetails.
  ///
  /// In ru, this message translates to:
  /// **'Детали услуги'**
  String get serviceDetails;

  /// No description provided for @service.
  ///
  /// In ru, this message translates to:
  /// **'Услуга'**
  String get service;

  /// No description provided for @scheduledDate.
  ///
  /// In ru, this message translates to:
  /// **'Запланированная дата'**
  String get scheduledDate;

  /// No description provided for @scheduledTime.
  ///
  /// In ru, this message translates to:
  /// **'Запланированное время'**
  String get scheduledTime;

  /// No description provided for @estimatedPrice.
  ///
  /// In ru, this message translates to:
  /// **'Предварительная цена'**
  String get estimatedPrice;

  /// No description provided for @finalPrice.
  ///
  /// In ru, this message translates to:
  /// **'Итоговая цена'**
  String get finalPrice;

  /// No description provided for @businessNotes.
  ///
  /// In ru, this message translates to:
  /// **'Заметки бизнеса'**
  String get businessNotes;

  /// No description provided for @customer.
  ///
  /// In ru, this message translates to:
  /// **'Клиент'**
  String get customer;

  /// No description provided for @general.
  ///
  /// In ru, this message translates to:
  /// **'Общие'**
  String get general;

  /// No description provided for @accountInformation.
  ///
  /// In ru, this message translates to:
  /// **'Информация об аккаунте'**
  String get accountInformation;

  /// No description provided for @b2bOffers.
  ///
  /// In ru, this message translates to:
  /// **'B2B Предложения'**
  String get b2bOffers;

  /// No description provided for @incoming.
  ///
  /// In ru, this message translates to:
  /// **'Входящие'**
  String get incoming;

  /// No description provided for @outgoing.
  ///
  /// In ru, this message translates to:
  /// **'Исходящие'**
  String get outgoing;

  /// No description provided for @noIncomingOffers.
  ///
  /// In ru, this message translates to:
  /// **'Нет входящих предложений'**
  String get noIncomingOffers;

  /// No description provided for @noOutgoingOffers.
  ///
  /// In ru, this message translates to:
  /// **'Нет исходящих предложений'**
  String get noOutgoingOffers;

  /// No description provided for @sendOffer.
  ///
  /// In ru, this message translates to:
  /// **'Отправить предложение'**
  String get sendOffer;

  /// No description provided for @bookService.
  ///
  /// In ru, this message translates to:
  /// **'Забронировать услугу'**
  String get bookService;

  /// No description provided for @noBusinessSelected.
  ///
  /// In ru, this message translates to:
  /// **'Бизнес не выбран'**
  String get noBusinessSelected;

  /// No description provided for @offerAccepted.
  ///
  /// In ru, this message translates to:
  /// **'Предложение принято'**
  String get offerAccepted;

  /// No description provided for @offerRejected.
  ///
  /// In ru, this message translates to:
  /// **'Предложение отклонено'**
  String get offerRejected;

  /// No description provided for @offerCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Предложение отменено'**
  String get offerCancelled;

  /// No description provided for @offerSentSuccessfully.
  ///
  /// In ru, this message translates to:
  /// **'Предложение успешно отправлено'**
  String get offerSentSuccessfully;

  /// No description provided for @reject.
  ///
  /// In ru, this message translates to:
  /// **'Отклонить'**
  String get reject;

  /// No description provided for @accept.
  ///
  /// In ru, this message translates to:
  /// **'Принять'**
  String get accept;

  /// No description provided for @partnership.
  ///
  /// In ru, this message translates to:
  /// **'Партнёрство'**
  String get partnership;

  /// No description provided for @collaboration.
  ///
  /// In ru, this message translates to:
  /// **'Сотрудничество'**
  String get collaboration;

  /// No description provided for @wholesale.
  ///
  /// In ru, this message translates to:
  /// **'Оптовая продажа'**
  String get wholesale;

  /// No description provided for @referral.
  ///
  /// In ru, this message translates to:
  /// **'Реферал'**
  String get referral;

  /// No description provided for @other.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get other;

  /// No description provided for @sendingTo.
  ///
  /// In ru, this message translates to:
  /// **'Отправка для'**
  String get sendingTo;

  /// No description provided for @offerType.
  ///
  /// In ru, this message translates to:
  /// **'Тип предложения'**
  String get offerType;

  /// No description provided for @title.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get title;

  /// No description provided for @pleaseEnterTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите название'**
  String get pleaseEnterTitle;

  /// No description provided for @offerDescription.
  ///
  /// In ru, this message translates to:
  /// **'Опишите ваше предложение...'**
  String get offerDescription;

  /// No description provided for @terms.
  ///
  /// In ru, this message translates to:
  /// **'Условия'**
  String get terms;

  /// No description provided for @offerTerms.
  ///
  /// In ru, this message translates to:
  /// **'Введите условия...'**
  String get offerTerms;

  /// No description provided for @proposedValue.
  ///
  /// In ru, this message translates to:
  /// **'Предлагаемая сумма'**
  String get proposedValue;

  /// No description provided for @timeline.
  ///
  /// In ru, this message translates to:
  /// **'Временная шкала'**
  String get timeline;

  /// No description provided for @discount.
  ///
  /// In ru, this message translates to:
  /// **'Скидка'**
  String get discount;

  /// No description provided for @from.
  ///
  /// In ru, this message translates to:
  /// **'От'**
  String get from;

  /// No description provided for @connectionRequestDetails.
  ///
  /// In ru, this message translates to:
  /// **'Запрос на подключение'**
  String get connectionRequestDetails;

  /// No description provided for @validUntil.
  ///
  /// In ru, this message translates to:
  /// **'Действительно до'**
  String get validUntil;

  /// No description provided for @respondedAt.
  ///
  /// In ru, this message translates to:
  /// **'Ответ получен'**
  String get respondedAt;

  /// No description provided for @responseMessage.
  ///
  /// In ru, this message translates to:
  /// **'Сообщение ответа'**
  String get responseMessage;

  /// No description provided for @businessId.
  ///
  /// In ru, this message translates to:
  /// **'ID бизнеса'**
  String get businessId;

  /// No description provided for @trendingNow.
  ///
  /// In ru, this message translates to:
  /// **'В тренде'**
  String get trendingNow;

  /// No description provided for @potentialPartners.
  ///
  /// In ru, this message translates to:
  /// **'Потенциальные партнёры'**
  String get potentialPartners;

  /// No description provided for @matchesYourPreferences.
  ///
  /// In ru, this message translates to:
  /// **'Соответствует вашим предпочтениям'**
  String get matchesYourPreferences;

  /// No description provided for @highlyRated.
  ///
  /// In ru, this message translates to:
  /// **'Высокий рейтинг'**
  String get highlyRated;

  /// No description provided for @popular.
  ///
  /// In ru, this message translates to:
  /// **'Популярный'**
  String get popular;

  /// No description provided for @nearYou.
  ///
  /// In ru, this message translates to:
  /// **'Рядом с вами'**
  String get nearYou;

  /// No description provided for @inYourArea.
  ///
  /// In ru, this message translates to:
  /// **'В вашем районе'**
  String get inYourArea;

  /// No description provided for @featured.
  ///
  /// In ru, this message translates to:
  /// **'Рекомендуемый'**
  String get featured;

  /// No description provided for @newBusiness.
  ///
  /// In ru, this message translates to:
  /// **'Новый'**
  String get newBusiness;

  /// No description provided for @hasOffers.
  ///
  /// In ru, this message translates to:
  /// **'Есть акции'**
  String get hasOffers;

  /// No description provided for @complementaryServices.
  ///
  /// In ru, this message translates to:
  /// **'Дополнительные услуги'**
  String get complementaryServices;

  /// No description provided for @sameIndustry.
  ///
  /// In ru, this message translates to:
  /// **'Та же отрасль'**
  String get sameIndustry;

  /// No description provided for @similarScale.
  ///
  /// In ru, this message translates to:
  /// **'Похожий масштаб'**
  String get similarScale;

  /// No description provided for @youMightAlsoLike.
  ///
  /// In ru, this message translates to:
  /// **'Вам также может понравиться'**
  String get youMightAlsoLike;

  /// No description provided for @basedOnYourHistory.
  ///
  /// In ru, this message translates to:
  /// **'На основе вашей истории'**
  String get basedOnYourHistory;

  /// No description provided for @similarBusinesses.
  ///
  /// In ru, this message translates to:
  /// **'Похожие компании'**
  String get similarBusinesses;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @pendingRequests.
  ///
  /// In ru, this message translates to:
  /// **'В ожидании'**
  String get pendingRequests;

  /// No description provided for @activeOffers.
  ///
  /// In ru, this message translates to:
  /// **'Предложения'**
  String get activeOffers;

  /// No description provided for @totalRequests.
  ///
  /// In ru, this message translates to:
  /// **'Запросы'**
  String get totalRequests;

  /// No description provided for @rating.
  ///
  /// In ru, this message translates to:
  /// **'Рейтинг'**
  String get rating;

  /// No description provided for @quickActions.
  ///
  /// In ru, this message translates to:
  /// **'Быстрые действия'**
  String get quickActions;

  /// No description provided for @serviceRequests.
  ///
  /// In ru, this message translates to:
  /// **'Запросы на услуги'**
  String get serviceRequests;

  /// Сообщение об ошибке, когда аккаунт пользователя не найден
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт с этим email не найден.'**
  String get userNotFound;

  /// No description provided for @statistics.
  ///
  /// In ru, this message translates to:
  /// **'Метрики'**
  String get statistics;

  /// No description provided for @partnershipSuggestions.
  ///
  /// In ru, this message translates to:
  /// **'Возможные партнеры'**
  String get partnershipSuggestions;

  /// Сообщение об ошибке, когда пароль неверен
  ///
  /// In ru, this message translates to:
  /// **'Неверный пароль.'**
  String get wrongPassword;

  /// Сообщение об ошибке, когда аккаунт пользователя отключен
  ///
  /// In ru, this message translates to:
  /// **'Этот аккаунт был отключен.'**
  String get userDisabled;

  /// Сообщение об ошибке при слишком большом количестве попыток входа
  ///
  /// In ru, this message translates to:
  /// **'Слишком много неудачных попыток. Пожалуйста, попробуйте позже.'**
  String get tooManyRequests;

  /// Общее сообщение об ошибке входа
  ///
  /// In ru, this message translates to:
  /// **'Вход не выполнен. Пожалуйста, попробуйте снова.'**
  String get signInFailed;

  /// Сообщение, когда вход по телефону не поддерживается на экране входа
  ///
  /// In ru, this message translates to:
  /// **'Вход по телефону требует проверки. Пожалуйста, используйте email.'**
  String get phoneSignInNotSupported;

  /// Label for the last message in a conversation
  ///
  /// In ru, this message translates to:
  /// **'Последнее сообщение'**
  String get lastMessage;

  /// Label for the original message before translation
  ///
  /// In ru, this message translates to:
  /// **'Оригинал'**
  String get originalMessage;

  /// Title for hidden messages section
  ///
  /// In ru, this message translates to:
  /// **'Скрытые сообщения'**
  String get hiddenMessages;

  /// Button to unhide a chat
  ///
  /// In ru, this message translates to:
  /// **'Показать'**
  String get unhideChat;

  /// Message shown when there are no messages in a conversation
  ///
  /// In ru, this message translates to:
  /// **'Пока нет сообщений'**
  String get noMessagesYet;

  /// Label for unread message count
  ///
  /// In ru, this message translates to:
  /// **'непрочитанных'**
  String get unread;

  /// Menu option to view user profile
  ///
  /// In ru, this message translates to:
  /// **'Просмотр профиля'**
  String get viewProfile;

  /// Menu option for more chat options
  ///
  /// In ru, this message translates to:
  /// **'Больше опций'**
  String get moreOptions;

  /// Camera option for image picker
  ///
  /// In ru, this message translates to:
  /// **'Камера'**
  String get camera;

  /// Gallery option for image picker
  ///
  /// In ru, this message translates to:
  /// **'Галерея'**
  String get gallery;

  /// Option to block a user
  ///
  /// In ru, this message translates to:
  /// **'Заблокировать пользователя'**
  String get blockUser;

  /// Option to delete a chat
  ///
  /// In ru, this message translates to:
  /// **'Удалить чат'**
  String get deleteChat;

  /// Option to report a user or chat
  ///
  /// In ru, this message translates to:
  /// **'Пожаловаться'**
  String get report;

  /// Message shown when image attachment is not yet implemented
  ///
  /// In ru, this message translates to:
  /// **'Функция прикрепления изображений скоро появится'**
  String get imageAttachmentComingSoon;

  /// Message shown when block user feature is not yet implemented
  ///
  /// In ru, this message translates to:
  /// **'Функция блокировки пользователя скоро появится'**
  String get blockUserComingSoon;

  /// Message shown when delete chat feature is not yet implemented
  ///
  /// In ru, this message translates to:
  /// **'Функция удаления чата скоро появится'**
  String get deleteChatComingSoon;

  /// Message shown when report feature is not yet implemented
  ///
  /// In ru, this message translates to:
  /// **'Функция жалобы скоро появится'**
  String get reportComingSoon;

  /// Message shown when user profile view is not yet implemented
  ///
  /// In ru, this message translates to:
  /// **'Просмотр профиля пользователя скоро появится'**
  String get userProfileComingSoon;

  /// Error message when message sending fails
  ///
  /// In ru, this message translates to:
  /// **'Не удалось отправить сообщение'**
  String get failedToSendMessage;

  /// Menu option to attach a file
  ///
  /// In ru, this message translates to:
  /// **'Прикрепить файл'**
  String get attachFile;

  /// Menu option to attach an image
  ///
  /// In ru, this message translates to:
  /// **'Прикрепить изображение'**
  String get attachImage;

  /// Menu option to attach a document
  ///
  /// In ru, this message translates to:
  /// **'Прикрепить документ'**
  String get attachDocument;

  /// Filter option to show all chats
  ///
  /// In ru, this message translates to:
  /// **'Все чаты'**
  String get allChats;

  /// Filter option to show only unread chats
  ///
  /// In ru, this message translates to:
  /// **'Только непрочитанные'**
  String get unreadOnly;

  /// Action to mark a chat as unread
  ///
  /// In ru, this message translates to:
  /// **'Пометить как непрочитанное'**
  String get markAsUnread;

  /// Action to hide a chat
  ///
  /// In ru, this message translates to:
  /// **'Скрыть чат'**
  String get hideChat;

  /// Indicator that message was delivered
  ///
  /// In ru, this message translates to:
  /// **'Доставлено'**
  String get messageDelivered;

  /// Indicator that message was read
  ///
  /// In ru, this message translates to:
  /// **'Прочитано'**
  String get messageRead;

  /// Indicator that message was sent
  ///
  /// In ru, this message translates to:
  /// **'Отправлено'**
  String get messageSent;

  /// Action to reply to a message
  ///
  /// In ru, this message translates to:
  /// **'Ответить'**
  String get reply;

  /// Action to forward a message
  ///
  /// In ru, this message translates to:
  /// **'Переслать'**
  String get forward;

  /// Action to copy a message
  ///
  /// In ru, this message translates to:
  /// **'Копировать'**
  String get copy;

  /// Action to delete a message
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get deleteMessage;

  /// Notification that message was copied
  ///
  /// In ru, this message translates to:
  /// **'Сообщение скопировано'**
  String get messageCopied;

  /// Confirmation question
  ///
  /// In ru, this message translates to:
  /// **'Вы уверены?'**
  String get areYouSure;

  /// No description provided for @selectDateRange.
  ///
  /// In ru, this message translates to:
  /// **'Выберите диапазон дат'**
  String get selectDateRange;

  /// No description provided for @startDate.
  ///
  /// In ru, this message translates to:
  /// **'Дата начала'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In ru, this message translates to:
  /// **'Дата окончания'**
  String get endDate;

  /// No description provided for @quickPresets.
  ///
  /// In ru, this message translates to:
  /// **'Быстрые предустановки'**
  String get quickPresets;

  /// No description provided for @done.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get done;

  /// No description provided for @sundayShort.
  ///
  /// In ru, this message translates to:
  /// **'Вс'**
  String get sundayShort;

  /// No description provided for @mondayShort.
  ///
  /// In ru, this message translates to:
  /// **'Пн'**
  String get mondayShort;

  /// No description provided for @tuesdayShort.
  ///
  /// In ru, this message translates to:
  /// **'Вт'**
  String get tuesdayShort;

  /// No description provided for @wednesdayShort.
  ///
  /// In ru, this message translates to:
  /// **'Ср'**
  String get wednesdayShort;

  /// No description provided for @thursdayShort.
  ///
  /// In ru, this message translates to:
  /// **'Чт'**
  String get thursdayShort;

  /// No description provided for @fridayShort.
  ///
  /// In ru, this message translates to:
  /// **'Пт'**
  String get fridayShort;

  /// No description provided for @saturdayShort.
  ///
  /// In ru, this message translates to:
  /// **'Сб'**
  String get saturdayShort;

  /// No description provided for @january.
  ///
  /// In ru, this message translates to:
  /// **'Январь'**
  String get january;

  /// No description provided for @february.
  ///
  /// In ru, this message translates to:
  /// **'Февраль'**
  String get february;

  /// No description provided for @march.
  ///
  /// In ru, this message translates to:
  /// **'Март'**
  String get march;

  /// No description provided for @april.
  ///
  /// In ru, this message translates to:
  /// **'Апрель'**
  String get april;

  /// No description provided for @may.
  ///
  /// In ru, this message translates to:
  /// **'Май'**
  String get may;

  /// No description provided for @june.
  ///
  /// In ru, this message translates to:
  /// **'Июнь'**
  String get june;

  /// No description provided for @july.
  ///
  /// In ru, this message translates to:
  /// **'Июль'**
  String get july;

  /// No description provided for @august.
  ///
  /// In ru, this message translates to:
  /// **'Август'**
  String get august;

  /// No description provided for @september.
  ///
  /// In ru, this message translates to:
  /// **'Сентябрь'**
  String get september;

  /// No description provided for @october.
  ///
  /// In ru, this message translates to:
  /// **'Октябрь'**
  String get october;

  /// No description provided for @november.
  ///
  /// In ru, this message translates to:
  /// **'Ноябрь'**
  String get november;

  /// No description provided for @december.
  ///
  /// In ru, this message translates to:
  /// **'Декабрь'**
  String get december;

  /// No description provided for @selectMonthYear.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать месяц и год'**
  String get selectMonthYear;

  /// No description provided for @today.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In ru, this message translates to:
  /// **'Завтра'**
  String get tomorrow;

  /// No description provided for @week.
  ///
  /// In ru, this message translates to:
  /// **'Неделя'**
  String get week;

  /// No description provided for @weeks.
  ///
  /// In ru, this message translates to:
  /// **'Недели'**
  String get weeks;

  /// No description provided for @month.
  ///
  /// In ru, this message translates to:
  /// **'Месяц'**
  String get month;

  /// No description provided for @months.
  ///
  /// In ru, this message translates to:
  /// **'Месяцы'**
  String get months;

  /// No description provided for @days.
  ///
  /// In ru, this message translates to:
  /// **'дней'**
  String get days;

  /// No description provided for @morning.
  ///
  /// In ru, this message translates to:
  /// **'Утро'**
  String get morning;

  /// No description provided for @afternoon.
  ///
  /// In ru, this message translates to:
  /// **'День'**
  String get afternoon;

  /// No description provided for @evening.
  ///
  /// In ru, this message translates to:
  /// **'Вечер'**
  String get evening;

  /// No description provided for @night.
  ///
  /// In ru, this message translates to:
  /// **'Ночь'**
  String get night;

  /// No description provided for @monday.
  ///
  /// In ru, this message translates to:
  /// **'Понедельник'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In ru, this message translates to:
  /// **'Вторник'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In ru, this message translates to:
  /// **'Среда'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In ru, this message translates to:
  /// **'Четверг'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In ru, this message translates to:
  /// **'Пятница'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In ru, this message translates to:
  /// **'Суббота'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In ru, this message translates to:
  /// **'Воскресенье'**
  String get sunday;

  /// No description provided for @startTime.
  ///
  /// In ru, this message translates to:
  /// **'Время начала'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In ru, this message translates to:
  /// **'Время окончания'**
  String get endTime;

  /// No description provided for @ticketPrice.
  ///
  /// In ru, this message translates to:
  /// **'Цена билета'**
  String get ticketPrice;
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
