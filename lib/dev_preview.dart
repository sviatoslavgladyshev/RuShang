/// Development Preview Configuration
/// 
/// Set [devPreviewRoute] to a route name to preview that specific screen on app start.
/// Set to `null` to use the normal app flow (entryPointScreenRoute).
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

import 'package:shop/route/route_constants.dart';

/// Set this to preview a specific screen, or null for normal app flow
/// 
/// Quick examples:
/// ```dart
/// const String? devPreviewRoute = null; // Normal app
/// const String? devPreviewRoute = accountScreenRoute; // Account screen
/// const String? devPreviewRoute = conversationsScreenRoute; // Messages
/// const String? devPreviewRoute = bookingsScreenRoute; // Bookings
/// ```
const String? devPreviewRoute = "loginScreenRoute"; // 👈 Change this to preview a screen

/// Get the initial route based on dev preview settings
String getInitialRoute() {
  return devPreviewRoute ?? entryPointScreenRoute;
}

/// Check if dev preview mode is active
bool isDevPreviewMode() {
  return devPreviewRoute != null;
}
