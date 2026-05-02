/// Development Preview Configuration
///
/// Set [devPreviewRoute] to a route name to preview that specific screen on app start.
/// Set to `null` to use the normal app flow (entryPointScreenRoute).
///
/// When [devPreviewRoute] is empty and preview mode is enabled, the app opens
/// DevPreviewHubScreen: a UI workshop with client, business, shared, and model
/// previews. The hub can open business screens from the client app and client
/// screens from the business app by temporarily switching ProductContext for
/// that preview route.
///
/// Example usage:
/// ```dart
/// // Preview a specific screen
/// const String? devPreviewRoute = accountScreenRoute;
///
/// // Use normal app flow
/// const String? devPreviewRoute = null;
/// ```
///
/// Common routes for development:
/// - null - Normal app flow (entryPointScreenRoute)
/// - entryPointScreenRoute - Main app with bottom navigation
/// - homeScreenRoute - Home screen only
/// - accountScreenRoute - Account/Profile screen
/// - conversationsScreenRoute - Messages screen
/// - bookingsScreenRoute - Bookings screen
/// - discoverScreenRoute - Discover screen
/// - profileScreenRoute - Profile screen
/// - loginScreenRoute - Login screen
/// - signUpScreenRoute - Sign up screen
/// - myOffersScreenRoute - My Offers screen
/// - createOfferScreenRoute - Create Offer screen
///
/// Note: Some routes require arguments (like chatScreenRoute, productDetailsScreenRoute).
/// For those, you may need to modify the router or create a wrapper screen.
/// See route_constants.dart for all available routes.
library;

import 'package:expandly/route/route_constants.dart';

/// Enable with:
/// flutter run --dart-define=RUSHANG_DEV_PREVIEW=true
const bool devPreviewEnabled =
    bool.fromEnvironment('RUSHANG_DEV_PREVIEW', defaultValue: false);

/// Optional direct route when preview mode is enabled:
/// flutter run --dart-define=RUSHANG_DEV_PREVIEW=true --dart-define=RUSHANG_DEV_PREVIEW_ROUTE=home
const String devPreviewRoute =
    String.fromEnvironment('RUSHANG_DEV_PREVIEW_ROUTE', defaultValue: '');

/// Get the initial route based on dev preview settings
String getInitialRoute() {
  if (!devPreviewEnabled) return authCheckScreenRoute;
  if (devPreviewRoute.isNotEmpty) return devPreviewRoute;
  return devPreviewHubScreenRoute;
}

/// Check if dev preview mode is active
bool isDevPreviewMode() {
  return devPreviewEnabled;
}
