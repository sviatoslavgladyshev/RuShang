import 'package:flutter/material.dart';
import 'package:shop/theme/button_theme.dart';
import 'package:shop/theme/input_decoration_theme.dart';

import '../constants.dart';
import 'checkbox_themedata.dart';
import 'theme_data.dart';

class AppTheme {
  static ThemeData lightTheme(BuildContext context, {Locale? locale}) {
    final currentLocale = locale ?? Localizations.localeOf(context);
    final fontFamily = (currentLocale.languageCode == 'en' || currentLocale.languageCode == 'ru')
        ? "Inter"
        : "Plus Jakarta";
    
    return ThemeData(
      brightness: Brightness.light,
      fontFamily: fontFamily,
      primarySwatch: primaryMaterialColor,
      primaryColor: primaryColor,
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        onPrimary: blackColor,
        surface: Colors.white,
        onSurface: blackColor,
        background: Colors.white,
        secondary: successColor,
        onSecondary: Colors.white,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: successColor,
      ),
      scaffoldBackgroundColor: Colors.white,
      cardColor: Colors.white,
      iconTheme: const IconThemeData(color: blackColor),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: blackColor40),
      ),
      elevatedButtonTheme: elevatedButtonThemeData,
      textButtonTheme: textButtonThemeData,
      outlinedButtonTheme: outlinedButtonTheme(),
      inputDecorationTheme: lightInputDecorationTheme,
      checkboxTheme: checkboxThemeData.copyWith(
        side: const BorderSide(color: blackColor40),
      ),
      appBarTheme: appBarLightTheme,
      scrollbarTheme: scrollbarThemeData,
      dataTableTheme: dataTableLightThemeData,
    );
  }

  static ThemeData darkTheme(BuildContext context, {Locale? locale}) {
    final currentLocale = locale ?? Localizations.localeOf(context);
    final fontFamily = (currentLocale.languageCode == 'en' || currentLocale.languageCode == 'ru')
        ? "Inter"
        : "Plus Jakarta";
    
    return ThemeData(
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      primarySwatch: primaryMaterialColor,
      primaryColor: primaryColor,
      colorScheme: ColorScheme.dark(
        primary: primaryColor,
        onPrimary: Colors.black,
        surface: darkGreyColor,
        onSurface: Colors.white,
        background: backgroundDarkColor,
        secondary: successColor,
        onSecondary: Colors.black,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: successColor,
      ),
      scaffoldBackgroundColor: backgroundDarkColor,
      cardColor: darkGreyColor,
      iconTheme: const IconThemeData(color: Colors.white),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: whileColor80),
      ),
      elevatedButtonTheme: elevatedButtonThemeData,
      textButtonTheme: textButtonThemeData,
      outlinedButtonTheme: outlinedButtonTheme(borderColor: whileColor20),
      inputDecorationTheme: darkInputDecorationTheme,
      checkboxTheme: checkboxThemeData.copyWith(
        side: const BorderSide(color: whileColor40),
      ),
      appBarTheme: appBarDarkTheme,
      scrollbarTheme: scrollbarThemeData,
      dataTableTheme: dataTableDarkThemeData,
      dividerColor: whileColor20,
    );
  }
}
