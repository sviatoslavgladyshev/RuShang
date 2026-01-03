import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/route/router.dart' as router;
import 'package:shop/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shop/firebase_options.dart';
import 'package:shop/services/user_service.dart';
import 'package:shop/utils/translation_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    print('Warning: Could not load .env file: $e');
  }
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Try to get Google Translate API key from environment
  final translateApiKey = dotenv.env['GOOGLE_TRANSLATE_API_KEY'] ?? 
      const String.fromEnvironment('GOOGLE_TRANSLATE_API_KEY', defaultValue: '');
  if (translateApiKey.isNotEmpty) {
    TranslationService.setApiKey(translateApiKey);
  }

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();

  static _MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>();
}

class _MyAppState extends State<MyApp> {
  late Locale _locale;

  Locale get locale => _locale;

  void setLocale(Locale locale) {
    setState(() => _locale = locale);
    _saveLocale(locale);
    _updateLanguageInFirestore(locale.languageCode);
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

  @override
  void initState() {
    super.initState();
    _locale = _getDeviceLocale();
    _loadLocale();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rushang',
      theme: AppTheme.lightTheme(context),
      themeMode: ThemeMode.light,
      onGenerateRoute: router.generateRoute,
      initialRoute: authCheckScreenRoute,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: _locale,
    );
  }
}
