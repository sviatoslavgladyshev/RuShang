/// Development Preview Configuration
///
/// This file is the code-side switchboard for local UI work. Edit the constants
/// below, hot restart, and the phone will open the selected preview without
/// searching or tapping inside the dev preview hub.
///
/// To preview a registered screen/model by name:
/// ```dart
/// const bool? devPreviewEnabledInCode = true;
/// const String? devPreviewName = 'My Businesses';
/// ```
///
/// To preview a one-off component, add the component import to this file and
/// return it from [buildDevPreviewComponent]:
/// ```dart
/// const bool? devPreviewEnabledInCode = true;
/// const bool devPreviewComponentEnabled = true;
/// const String devPreviewComponentTitle = 'Verification Code Input';
///
/// Widget? buildDevPreviewComponent(BuildContext context) {
///   return VerificationCodeInput(onCompleted: (_) {});
/// }
/// ```
///
/// To hardcode specific UI states for any previewed screen/component:
/// ```dart
/// const String? devPreviewName = 'Sign Up (Business)';
/// const String? devPreviewArgsFromCode = 'step=2&mock=true';
/// ```
///
/// Set [devPreviewEnabledInCode] to `false` and clear [devPreviewName] when you
/// want the normal app flow again. Command-line dart-defines still work too:
/// `RUSHANG_DEV_PREVIEW`, `RUSHANG_DEV_PREVIEW_ROUTE`, and
/// `RUSHANG_DEV_PREVIEW_NAME`, `RUSHANG_DEV_PREVIEW_ARGS`.
library;

import 'package:flutter/material.dart';
import 'package:expandly/app/product_context.dart';
import 'package:expandly/route/route_constants.dart';

/// Code-side preview enable.
///
/// - `true`: always enable preview mode.
/// - `false`: always disable preview mode, even if a code-side target is set.
/// - `null`: auto-enable only when a code-side target or component is set.
// ignore: unnecessary_nullable_for_final_variable_declarations
const bool? devPreviewEnabledInCode = true;

/// Code-side screen/model selector. Matches preview title or route in the dev
/// preview registry, case-insensitively.
///
/// Examples:
/// - 'My Businesses'
/// - 'Verification Code Input' if registered as a component below
/// - myBusinessesScreenRoute
// ignore: unnecessary_nullable_for_final_variable_declarations
const String? devPreviewName = 'Home (Business)';

/// Code-side direct route override. Prefer [devPreviewName] for screens that
/// need preview arguments, because the hub registry already provides samples.
const String? devPreviewRouteFromCode = null;

/// Code-side locale override for preview testing.
///
/// Examples:
/// - 'en'
/// - 'ru'
/// - 'zh'
///
/// Leave empty to use the saved or device locale.
// ignore: unnecessary_nullable_for_final_variable_declarations
const String? devPreviewLanguageCode = 'ru';

/// Optional code-side preview args as query string.
///
/// Example:
/// - 'step=2&mock=true'
/// - 'tab=offers&status=pending'
// ignore: unnecessary_nullable_for_final_variable_declarations
const String? devPreviewArgsFromCode = 'step=2&mock=true';

/// Enable the custom component preview entry below.
const bool devPreviewComponentEnabled = false;

/// Title shown in the hub and used by [devPreviewName].
const String devPreviewComponentTitle = 'Code Component Preview';

/// Product context used while rendering the custom component.
const RuShangProduct devPreviewComponentProduct = RuShangProduct.client;

/// Wrap custom components in an app scaffold so small widgets have a phone-safe
/// preview surface. Set to false if [buildDevPreviewComponent] returns a full
/// screen.
const bool devPreviewWrapComponent = true;

/// Enable with:
/// flutter run --dart-define=RUSHANG_DEV_PREVIEW=true
const bool devPreviewEnabled =
    bool.fromEnvironment('RUSHANG_DEV_PREVIEW', defaultValue: false);

/// Optional direct route when preview mode is enabled:
/// flutter run --dart-define=RUSHANG_DEV_PREVIEW=true --dart-define=RUSHANG_DEV_PREVIEW_ROUTE=home
const String devPreviewRoute =
    String.fromEnvironment('RUSHANG_DEV_PREVIEW_ROUTE', defaultValue: '');

/// Optional registered-preview name when preview mode is enabled:
/// flutter run --dart-define=RUSHANG_DEV_PREVIEW_NAME="My Businesses"
const String devPreviewNameFromEnvironment =
    String.fromEnvironment('RUSHANG_DEV_PREVIEW_NAME', defaultValue: '');

/// Optional preview args when preview mode is enabled:
/// flutter run --dart-define=RUSHANG_DEV_PREVIEW_ARGS="step=2&mock=true"
const String devPreviewArgsFromEnvironment =
  String.fromEnvironment('RUSHANG_DEV_PREVIEW_ARGS', defaultValue: '');

String get configuredDevPreviewName {
  if (devPreviewNameFromEnvironment.trim().isNotEmpty) {
    return devPreviewNameFromEnvironment.trim();
  }
  return devPreviewName?.trim() ?? '';
}

String get configuredDevPreviewRoute {
  if (devPreviewRoute.trim().isNotEmpty) return devPreviewRoute.trim();
  return devPreviewRouteFromCode?.trim() ?? '';
}

Locale? get configuredDevPreviewLocale {
  final languageCode = devPreviewLanguageCode?.trim().toLowerCase() ?? '';
  if (languageCode.isEmpty) return null;

  for (final locale in const [Locale('en'), Locale('ru'), Locale('zh')]) {
    if (locale.languageCode == languageCode) return locale;
  }

  return null;
}

Map<String, String> _parsePreviewArgs(String raw) {
  final normalized = raw.trim();
  if (normalized.isEmpty) return const <String, String>{};

  try {
    final parsed = Uri.splitQueryString(normalized);
    if (parsed.isNotEmpty) return parsed;
  } catch (_) {
    // Ignore invalid query strings and use a lightweight fallback below.
  }

  final fallback = <String, String>{};
  for (final part in normalized.split('&')) {
    final token = part.trim();
    if (token.isEmpty) continue;
    final eqIndex = token.indexOf('=');
    if (eqIndex <= 0) {
      fallback[token] = 'true';
      continue;
    }
    final key = token.substring(0, eqIndex).trim();
    final value = token.substring(eqIndex + 1).trim();
    if (key.isNotEmpty) fallback[key] = value;
  }
  return fallback;
}

Map<String, String> get configuredDevPreviewArgs {
  final fromEnv = devPreviewArgsFromEnvironment.trim();
  if (fromEnv.isNotEmpty) {
    return _parsePreviewArgs(fromEnv);
  }
  return _parsePreviewArgs(devPreviewArgsFromCode?.trim() ?? '');
}

/// Get the initial route based on dev preview settings
String getInitialRoute() {
  if (!isDevPreviewMode()) return authCheckScreenRoute;
  if (configuredDevPreviewRoute.isNotEmpty) return configuredDevPreviewRoute;
  return devPreviewHubScreenRoute;
}

/// Check if dev preview mode is active
bool isDevPreviewMode() {
  if (devPreviewEnabledInCode == false) return false;
  if (devPreviewEnabledInCode == true) return true;

  return devPreviewEnabled ||
      configuredDevPreviewName.isNotEmpty ||
      configuredDevPreviewRoute.isNotEmpty ||
      devPreviewComponentEnabled;
}

bool shouldBypassDevPreviewActions() {
  return isDevPreviewMode();
}

class DevPreviewArgsScope extends InheritedWidget {
  const DevPreviewArgsScope({
    super.key,
    required this.args,
    required super.child,
  });

  final Map<String, String> args;

  static DevPreviewArgsScope? maybeOf(BuildContext context) {
    return context.getElementForInheritedWidgetOfExactType<DevPreviewArgsScope>()
        ?.widget as DevPreviewArgsScope?;
  }

  @override
  bool updateShouldNotify(DevPreviewArgsScope oldWidget) {
    if (identical(oldWidget.args, args)) return false;
    if (oldWidget.args.length != args.length) return true;
    for (final entry in args.entries) {
      if (oldWidget.args[entry.key] != entry.value) return true;
    }
    return false;
  }
}

Map<String, String> devPreviewArgs(BuildContext context) {
  final scoped = DevPreviewArgsScope.maybeOf(context)?.args;
  if (scoped != null && scoped.isNotEmpty) return scoped;
  return configuredDevPreviewArgs;
}

String? devPreviewArg(BuildContext context, String key) {
  return devPreviewArgs(context)[key];
}

bool devPreviewArgAsBool(
  BuildContext context,
  String key, {
  bool defaultValue = false,
}) {
  final raw = devPreviewArg(context, key)?.trim().toLowerCase();
  if (raw == null || raw.isEmpty) return defaultValue;
  if (raw == '1' || raw == 'true' || raw == 'yes' || raw == 'on') {
    return true;
  }
  if (raw == '0' || raw == 'false' || raw == 'no' || raw == 'off') {
    return false;
  }
  return defaultValue;
}

int? devPreviewArgAsInt(BuildContext context, String key) {
  final raw = devPreviewArg(context, key);
  if (raw == null || raw.trim().isEmpty) return null;
  return int.tryParse(raw.trim());
}

/// Return a widget here to preview one component directly from code.
///
/// Keep returning `null` when you only want to use [devPreviewName] for existing
/// registered screens.
Widget? buildDevPreviewComponent(BuildContext context) {
  return null;
}
