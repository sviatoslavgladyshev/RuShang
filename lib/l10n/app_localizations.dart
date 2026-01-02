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

  /// No description provided for @businessName.
  ///
  /// In ru, this message translates to:
  /// **'Название бизнеса'**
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

  /// No description provided for @publish.
  ///
  /// In ru, this message translates to:
  /// **'Опубликовать'**
  String get publish;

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
  /// **'Рекомендуем \nСпециально для вас'**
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
  /// **'Детали товара'**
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
  /// **'Информация о товаре'**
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
  /// **'Название предложения'**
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
  /// **'Выберите дату'**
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
