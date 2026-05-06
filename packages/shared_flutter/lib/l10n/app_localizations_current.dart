/// Provides a global [AppLocalizations] instance for code that runs outside
/// the widget tree (e.g. service classes, repositories).
///
/// [AppLocalizationsCurrent.instance] is set by [_MyAppState] whenever the
/// locale changes, so it always reflects the active language.
/// It falls back to English on first launch before the app shell is ready.
library;

import 'package:expandly/l10n/app_localizations.dart';
import 'package:expandly/l10n/app_localizations_en.dart';

class AppLocalizationsCurrent {
  AppLocalizationsCurrent._();

  static AppLocalizations _instance = AppLocalizationsEn();

  /// The current [AppLocalizations] instance.
  ///
  /// Use this in service classes that have no [BuildContext]:
  /// ```dart
  /// throw SomeException(AppLocalizationsCurrent.instance.authenticationRequired);
  /// ```
  static AppLocalizations get instance => _instance;

  /// Called by the app shell whenever the locale changes.
  static void update(AppLocalizations localizations) {
    _instance = localizations;
  }
}
