# Russian Community Shanghai - Business Directory & E-Commerce App

<p align="center">
  <img src="readme%20image/Build%20you%20shop%20app%20in%20days.png" alt="Russian Community Shanghai App" style="width: 500px; height: auto;">
</p>

<p align="center">
  A comprehensive Flutter mobile application designed for the Russian community in Shanghai. Discover restaurants, entertainment venues, services, and businesses while enabling business owners to publish and manage their listings.
</p>

<!-- Device image -->
</br >
</br >
<p align="center">
  <img src="readme image/Device_frame.png" alt="Russian Community Shanghai App - Home and Business Details" style="width: 1100px; height: auto;">
</p>
</br >
</br >

## About the App

**Russian Community Shanghai** is a dual-purpose mobile application that serves both as a business directory and e-commerce platform. The app helps the Russian community in Shanghai discover local businesses, restaurants, entertainment venues, and services, while also providing business owners with tools to publish and manage their listings.

### Key Features

- **For Individual Users**: Browse, search, and discover businesses; save favorites; manage personal preferences and orders
- **For Business Owners**: Publish business listings, manage multiple businesses, track visits/engagement, and explore partnership opportunities
- **100+ Screens**: Comprehensive UI covering all aspects of business discovery, e-commerce, and business management
- **Multi-language Support**: Russian (default) with infrastructure for additional languages
- **Modern UI/UX**: Clean, minimal design with smooth animations and custom loading states

<!-- Gif preview -->
</br >
</br >
<p align="center">
  <img src="readme image/FlutterShop_Intro.gif" alt="Russian Community Shanghai App Preview" style="width: 643px; height: auto;">
</p>
</br >
</br >

### Well Organized Project Structure

The project follows a clean, modular architecture making it easy to maintain and extend:

<!-- Full preview -->
</br >
</br >
<p align="center">
  <img src="https://public-files.gumroad.com/m3v3lyyipbzczcws5gcuhpbkmczk" alt="Russian Community Shanghai App Screens" style="width: 100%; height: auto;">
</p>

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
2. Run `flutter pub get` to install dependencies
3. Run `flutter run` to start the app

### Backend Integration
The UI is complete and ready for backend integration. Connect to your preferred backend:
- Firebase
- WordPress
- Custom REST API
- GraphQL API

## Project Structure

```
lib/
├── components/          # Reusable UI components
├── screens/            # All app screens organized by feature
│   ├── auth/          # Authentication screens
│   ├── home/          # Home screen and components
│   ├── business_publish/  # Business publishing (business accounts)
│   ├── product/       # Product/business detail screens
│   ├── search/        # Search functionality
│   ├── cart/          # Shopping cart and checkout
│   ├── profile/       # Profile and account management
│   └── ...
├── models/            # Data models
├── route/             # Navigation and routing
├── theme/             # Theme configuration
├── l10n/              # Localization files (ARB)
└── utils/             # Utility functions
```

## Features Summary

✅ **100+ Screens** covering all e-commerce and business directory needs  
✅ **Dual Account Types** - Individual users and business owners  
✅ **Business Publishing** - Complete business listing management  
✅ **Advanced Search** - With filters, suggestions, and history  
✅ **Shopping Cart** - Full checkout flow with multiple payment methods  
✅ **Order Management** - Track orders and manage history  
✅ **Wallet System** - Balance tracking and transaction history  
✅ **Multi-language** - Russian default with extensible localization  
✅ **Modern UI/UX** - Smooth animations and custom loading states  
✅ **Responsive Design** - Works on both Android and iOS  

## Contributing

This app is designed specifically for the Russian community in Shanghai. Contributions and improvements are welcome!

## License

[Add your license information here]



