# Expandly - Business Discovery, Booking & Management

Expandly is a dual Flutter marketplace for local business discovery, service bookings, coupons, and B2B business connections.

## Dev Preview Mode

The shared package has a built-in dev preview hub for opening specific screens directly without navigating through the full app flow.

Code-side configuration lives in [packages/shared_flutter/lib/dev_preview.dart](/Volumes/DevelopmentSSD/RuShang/packages/shared_flutter/lib/dev_preview.dart).

Enable dev preview from code:

```dart
const bool? devPreviewEnabledInCode = true;
const String? devPreviewName = 'Onboarding';
const String? devPreviewRouteFromCode = null;
const String? devPreviewLanguageCode = 'ru';
const String? devPreviewArgsFromCode = null;
```

Hardcode a screen state (for UI work):

```dart
const bool? devPreviewEnabledInCode = true;
const String? devPreviewName = 'Sign Up (Business)';
const String? devPreviewArgsFromCode = 'step=2&mock=true';
```

You can also pick the dedicated hub entry: `Sign Up (Business · Step 2)`.

Auto-enable preview only when a target is set:

```dart
const bool? devPreviewEnabledInCode = null;
const String? devPreviewName = 'App Onboarding';
```

Disable dev preview completely:

```dart
const bool? devPreviewEnabledInCode = false;
const String? devPreviewName = null;
const String? devPreviewRouteFromCode = null;
const String? devPreviewLanguageCode = null;
```

You can also enable it from the command line:

```bash
flutter run --dart-define=RUSHANG_DEV_PREVIEW=true --dart-define=RUSHANG_DEV_PREVIEW_NAME="Onboarding"
```

Pass preview args from command line:

```bash
flutter run --dart-define=RUSHANG_DEV_PREVIEW=true --dart-define=RUSHANG_DEV_PREVIEW_NAME="Sign Up (Business)" --dart-define=RUSHANG_DEV_PREVIEW_ARGS="step=2&mock=true"
```

Notes:

- `App Onboarding` and `Onboarding` are separate preview targets in the hub.
- In dev preview, auth-gated screens use mock data and auth actions skip real sign-in.
- The client app no longer has a separate sign-up step after login; missing client profiles are bootstrapped automatically.

## Booking & Business Management Notes

The booking system is backed by Firebase Auth, Firestore, and HTTPS Cloud Functions. Firestore remains the source of truth, while server-side functions enforce the rules that must not be trusted to the client.

- `users/{userId}` stores profile identity and role/account type.
- `businesses/{businessId}` stores public marketplace profiles, with mirrored subcollections for `businessHours`, `services`, and `coupons`.
- `businessServices`, `availabilitySchedules`, and `coupons` remain top-level canonical collections for existing app compatibility, and are mirrored into the requested business subcollections on writes.
- `bookings/{bookingId}` stores client, business, service, `startTime`, `endTime`, status, pricing, coupon, and audit metadata.
- `couponRedemptions/{redemptionId}` is written only by backend transactions when a coupon-backed booking is created.
- `businessConnections/{connectionId}` stores B2B requests separately from client bookings, with requester/receiver aliases and connection status.

Core flows:

- Client app discovery reads active businesses, active services, active coupons, and generated booking slots.
- Available slots are generated from business hours, breaks, service duration, pending/confirmed bookings, and `maxBookingsPerSlot`.
- `POST /client/bookings` creates bookings transactionally, recalculates pricing/coupons, validates availability again, and writes coupon redemptions atomically.
- Business app screens manage profile, weekly hours, services, coupons, bookings, and B2B connections through backend APIs.
- Firestore rules block direct client writes to bookings/coupon redemptions and prevent users from editing businesses they do not own.

To test locally after deploying/emulating Firebase Functions:

1. Create/sign in as a business account and add a business profile.
2. Add weekly hours, at least one service with duration/capacity, and an optional active coupon.
3. Sign in as a client, open the business detail/booking flow, choose a generated slot, apply the coupon, and submit.
4. Return to the business app bookings tab to confirm/reject/complete, and use the offers/connections tab for B2B requests.

## About the App

**Expandly** is a dual-purpose mobile application that serves both as a business directory and e-commerce platform. The app helps communities discover local businesses, restaurants, entertainment venues, and services, while also providing business owners with tools to publish and manage their listings.

### Key Features

- **For Individual Users**: Browse, search, and discover businesses; save favorites; manage personal preferences and orders
- **For Business Owners**: Publish business listings, manage multiple businesses, track visits/engagement, and explore partnership opportunities
- **100+ Screens**: Comprehensive UI covering all aspects of business discovery, e-commerce, and business management
- **Multi-language Support**: Russian (default) with infrastructure for additional languages
- **Modern UI/UX**: Clean, minimal design with smooth animations and custom loading states

### Well Organized Project Structure

The project follows a clean, modular architecture making it easy to maintain and extend.

### Design Highlights

- **Custom Loading Animations**: Engaging skeleton screens and shimmer effects (similar to YouTube/LinkedIn) that keep users engaged during loading
- **Smooth Transitions**: Page transitions using FadeThroughTransition for a polished user experience
- **Modern Color Scheme**: Purple primary color (#7B61FF) with a clean, professional aesthetic
- **Typography**: Plus Jakarta and Grandis Extended fonts for excellent readability

## App Features & Screens

The app includes 100+ carefully crafted screens covering all aspects of business discovery and e-commerce functionality:

### Onboarding

- Onboarding Choose item
- Onboarding Add to cart
- Onboarding Pay online
- Onboarding Track order
- Onboarding Find store
- Notification permission
- Select language

### Authentication

- Log in
- Forgot password
  - Choose verification method
  - Verification code
- Set new password
- Done reset password
- Sign up
  - Setup profile
  - Verification code
- Successfully sign up
- Terms and conditions
- Enable fingerprint
- Enable face ID

### Product/Business Details

- **Product/Business page** with comprehensive information:
  - Product/business images gallery
  - Availability tags (in stock, out of stock)
  - Notify when available feature
  - Buy Now (direct purchase)
  - Product reviews and ratings
  - Add review functionality
  - Shipping methods
  - Product return policy
  - Product size guide
  - Store Pickup Availability
  - Location-based store availability
  - Added to cart message
  - Quantity selection controls

### Main Page

- **Home page** with dynamic content:
  - Promotional carousel with offers and categories
  - Popular businesses/products section
  - Flash sale section
  - Best sellers showcase
  - Most popular items
  - Featured banners
  - Business-specific sections (for business accounts):
    - "My Businesses" section
    - Partnership opportunities
- On sales page
- Kids product page
- Brand page
- **Discover Page (Categories)**:
  - Entertainment (Развлечения)
  - Restaurants (Рестораны)
  - Services (Услуги)
  - Businesses (Бизнесы)
  - Expandable category navigation
- **Bookmark/Favorites page**:
  - For individual users: Saved favorite businesses
  - For business accounts: "My Businesses" management with filtering

### Search

- Recent search (Search history)
- Search suggestions
- Search filters
  - Size filter
  - Color filter
  - Brand filter
  - Price filter
  - Sort by
- Search results
  - Product not found

### Cart

- Products on Cart
- Empty cart
- Choose address
- Review & payment
- Checkout / Payment method
  - Select card
  - Pay with cash
  - Use credit
- Thanks for order
- Add new card
- Scan card (Will be added soon)

### Profile & Account Management

- **Account Management**:
  - **Individual User Profile**: Standard profile with personal information
  - **Business Account Profile**: Enhanced profile with business management features
  - Edit profile with picture management
  - **Business Publishing** (Business accounts only):
    - Publish new business listings
    - Manage multiple businesses
    - Business information form (name, description, category, address, contact)
  - **My Businesses** screen (Business accounts):
    - View all published businesses
    - Filter by category and location
    - Sort options
- **Notifications**:
  - Notification list
  - Empty notification state
  - Enable/disable notifications
  - Notification settings and options
- **Settings & Preferences**:
  - Select Language (Russian default, multi-language support)
  - Addresses management (add, edit, delete)
  - Payment methods (cards management)
  - Wallet functionality:
    - View wallet balance
    - Wallet transaction history
    - Return/refund tracking
  - Help & Support (Chat/FAQ)
  - Preferences and personalization

### Orders & Tracking

- **Order Management**:
  - **For Individual Users**: "My Places" - order history and tracking
  - **For Business Accounts**: "Visits" - track customer visits and engagement
  - Processing orders
  - Cancel order with reason selection
  - Canceled orders
  - Delivered orders
  - Order details and tracking
  - Return orders (infrastructure ready)

### Return & Request (Will be added soon)

- Return order list
- Empty return order
- Return order
- Return detail

### Error & Permission

- Notification permission
- No notification
- Select language
- No internet
- Server error
- Location permissions
- No search result
- Empty order list
- No Address found
- Empty payment
- Empty wallet

## Technical Stack

### Framework & Dependencies
- **Flutter**: Cross-platform mobile development framework
- **Dart SDK**: >=3.2.0 <4.0.0
- **Key Packages**:
  - `flutter_svg`: SVG icon rendering
  - `cached_network_image`: Optimized image loading and caching
  - `flutter_rating_bar`: Product/business rating display
  - `animations`: Smooth page transitions
  - `url_launcher`: External link handling
  - `form_field_validator`: Form validation
  - `flutter_localizations`: Internationalization support

### Architecture
- **Component-Based**: Modular, reusable UI components
- **Screen-Based Navigation**: Named routes with centralized routing
- **Theme System**: Light theme implemented with dark theme infrastructure
- **Localization**: ARB file-based system (Russian default, extensible)

### Design System
- **Primary Color**: Purple (#7B61FF)
- **Typography**: Plus Jakarta (primary), Grandis Extended (display)
- **UI Components**: Consistent button styles, cards, forms, and navigation
- **Responsive**: Optimized for Android and iOS devices

## Getting Started

### Prerequisites
- Flutter SDK (>=3.2.0)
- Dart SDK
- Android Studio / Xcode (for platform-specific builds)

### Installation
1. Clone the repository
2. Run `flutter pub get` inside `apps/client_app`
3. Run `flutter pub get` inside `apps/business_app`
4. Run `flutter run` from the app you want to launch

### Backend Integration
Expandly is standardized on Firebase only:
- Firebase Auth
- Cloud Firestore
- Firebase Storage
- Firebase Functions

## Project Structure

```
apps/
├── client_app/            # Customer-facing Flutter app
└── business_app/          # Business-facing Flutter app
backends/
├── client_backend/        # Customer-facing Firebase Functions codebase
└── business_backend/      # Business-facing Firebase Functions codebase
packages/
├── shared_flutter/        # Shared Flutter UI, models, Firebase helpers, routing
├── shared_backend_core/   # Shared Firebase Admin backend helpers
└── flutter_customizable_calendar/
```

## Features Summary

✅ **100+ Screens** covering all e-commerce and business directory needs  
✅ **Two Product Apps** - Dedicated client and business app shells  
✅ **Business Publishing** - Complete business listing management  
✅ **Advanced Search** - With filters, suggestions, and history  
✅ **Shopping Cart** - Full checkout flow with multiple payment methods  
✅ **Order Management** - Track orders and manage history  
✅ **Wallet System** - Balance tracking and transaction history  
✅ **Multi-language** - Russian default with extensible localization  
✅ **Firebase-only Architecture** - No alternate cloud/provider branches  
✅ **Modern UI/UX** - Smooth animations and custom loading states  
✅ **Responsive Design** - Works on both Android and iOS  

## Contributing

This app is designed specifically for the Russian community in Shanghai. Contributions and improvements are welcome!

## License

[Add your license information here]
