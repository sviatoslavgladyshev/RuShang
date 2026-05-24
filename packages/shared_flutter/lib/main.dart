import 'dart:ui';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:expandly/app/product_context.dart';
import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/l10n/app_localizations_current.dart';
import 'package:expandly/route/router.dart' as router;
import 'package:expandly/theme/app_theme.dart';
import 'package:expandly/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expandly/services/user_service.dart';
import 'package:expandly/utils/translation_service.dart';
import 'package:expandly/dev_preview.dart';
import 'package:expandly/firebase_options.dart';
import 'package:expandly/services/auth_service.dart';
import 'package:expandly/services/notification_service.dart';

Future<void> bootstrapRuShangApp(RuShangProduct product) async {
  WidgetsFlutterBinding.ensureInitialized();
  ProductContext.configure(product);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  var dotenvLoaded = false;
  for (final envPath in const ['.env', '../../.env']) {
    try {
      await dotenv.load(fileName: envPath);
      dotenvLoaded = true;
      break;
    } catch (_) {
      // Try the next known asset location.
    }
  }
  if (!dotenvLoaded) {
    debugPrint('Warning: Could not load .env file from known asset paths.');
  }

  final translateApiKey =
      (dotenvLoaded ? (dotenv.env['GOOGLE_TRANSLATE_API_KEY'] ?? '') : '')
              .isNotEmpty
          ? (dotenv.env['GOOGLE_TRANSLATE_API_KEY'] ?? '')
          : const String.fromEnvironment('GOOGLE_TRANSLATE_API_KEY',
              defaultValue: '');
  if (translateApiKey.isNotEmpty) {
    TranslationService.setApiKey(translateApiKey);
  }

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await AuthService.initialize();
  await NotificationService.initializeAppLaunchHandling();

  runApp(MyApp(product: product));
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    required this.product,
  });

  final RuShangProduct product;

  @override
  State<MyApp> createState() => _MyAppState();

  // ignore: library_private_types_in_public_api
  static _MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>();
}

class _MyAppState extends State<MyApp> {
  late Locale _locale;
  ThemeMode _themeMode = ThemeMode.light;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;

  void setLocale(Locale locale) {
    setState(() => _locale = locale);
    _saveLocale(locale);
    _updateLanguageInFirestore(locale.languageCode);
    // Keep the service-layer holder in sync.
    final l10n = AppLocalizations.of(context);
    if (l10n != null) AppLocalizationsCurrent.update(l10n);
  }

  void setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    _saveThemeMode(mode);
    _updateStatusBar(mode);
  }

  void _updateStatusBar(ThemeMode mode) {
    final isDark = mode == ThemeMode.dark;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: isDark ? backgroundDarkColor : Colors.white,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
    ));
  }

  Future<void> _updateLanguageInFirestore(String languageCode) async {
    try {
      await UserService.updateUserLanguage(languageCode);
    } catch (_) {}
  }

  Locale _getDeviceLocale() {
    final deviceLocale = PlatformDispatcher.instance.locale;
    final supportedLanguageCodes = AppLocalizations.supportedLocales
        .map((locale) => locale.languageCode)
        .toList();

    if (supportedLanguageCodes.contains(deviceLocale.languageCode)) {
      return Locale(deviceLocale.languageCode);
    }

    return const Locale('en');
  }

  Future<void> _loadLocale() async {
    final previewLocale = configuredDevPreviewLocale;
    if (isDevPreviewMode() && previewLocale != null) {
      setState(() => _locale = previewLocale);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('language_code');

    if (languageCode != null) {
      setState(() => _locale = Locale(languageCode));
    } else {
      final deviceLocale = _getDeviceLocale();
      setState(() => _locale = deviceLocale);
    }
  }

  Future<void> _saveLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale.languageCode);
  }

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final themeModeIndex = prefs.getInt('theme_mode');
    if (themeModeIndex != null) {
      final mode = ThemeMode.values[themeModeIndex];
      setState(() => _themeMode = mode);
      _updateStatusBar(mode);
    }
  }

  Future<void> _saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', mode.index);
  }

  @override
  void initState() {
    super.initState();
    _locale = configuredDevPreviewLocale ?? _getDeviceLocale();
    _loadLocale();
    _loadThemeMode();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _themeMode == ThemeMode.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: isDark ? backgroundDarkColor : Colors.white,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
      child: WidgetsApp(
        color: isDark ? backgroundDarkColor : Colors.white,
        onGenerateTitle: (_) => ProductContext.appTitle,
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
          return PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, animation, secondaryAnimation) =>
                builder(context),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) => child,
          );
        },
        onGenerateRoute: ProductContext.isBusinessApp
            ? router.generateBusinessRoute
            : router.generateClientRoute,
        initialRoute: getInitialRoute(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: _locale,
        builder: (context, child) {
          // Keep the service-layer locale holder up to date on every rebuild.
          final l10n = AppLocalizations.of(context);
          if (l10n != null) AppLocalizationsCurrent.update(l10n);

          final themeData = isDark
              ? AppTheme.darkTheme(context, locale: _locale)
              : AppTheme.lightTheme(context, locale: _locale);
          return Theme(
            data: themeData,
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}
