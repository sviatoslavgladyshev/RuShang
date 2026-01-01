import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shop/l10n/app_localizations.dart';
import 'package:shop/route/route_constants.dart';
import 'package:shop/route/router.dart' as router;
import 'package:shop/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shop/firebase_options.dart';
import 'package:shop/services/user_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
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
    setState(() {
      _locale = locale;
    });
    _saveLocale(locale);
    // Also save to Firestore if user is logged in
    _updateLanguageInFirestore(locale.languageCode);
  }

  Future<void> _updateLanguageInFirestore(String languageCode) async {
    try {
      // Only update if user is authenticated
      await UserService.updateUserLanguage(languageCode);
    } catch (e) {
      // Silently fail if user is not authenticated or update fails
      // This is expected during onboarding or when not logged in
    }
  }

  Locale _getDeviceLocale() {
    final deviceLocale = PlatformDispatcher.instance.locale;
    final supportedLanguageCodes = AppLocalizations.supportedLocales
        .map((locale) => locale.languageCode)
        .toList();
    
    // Check if device locale is supported
    if (supportedLanguageCodes.contains(deviceLocale.languageCode)) {
      return Locale(deviceLocale.languageCode);
    }
    
    // Fallback to English if device locale is not supported
    return const Locale('en');
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('language_code');
    
    if (languageCode != null) {
      // Use saved preference if it exists
      setState(() {
        _locale = Locale(languageCode);
      });
    } else {
      // Use device locale if no preference is saved
      final deviceLocale = _getDeviceLocale();
      setState(() {
        _locale = deviceLocale;
      });
    }
  }

  Future<void> _saveLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale.languageCode);
  }

  @override
  void initState() {
    super.initState();
    // Initialize with device locale immediately (synchronously)
    _locale = _getDeviceLocale();
    // Then load saved preference if it exists (asynchronously)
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
      initialRoute: onbordingScreenRoute,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: _locale,
    );
  }
}
