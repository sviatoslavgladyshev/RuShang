# App Description: Russian Community Shanghai - E-Commerce & Business Directory

## Overview
A comprehensive Flutter-based mobile application designed for the Russian community in Shanghai. The app serves as both an e-commerce platform and a business directory, allowing users to discover restaurants, entertainment venues, services, and businesses while also enabling business owners to publish and manage their listings.

## Core Functionality

### User Types
The app supports two distinct user account types:
1. **Individual Users**: Browse, search, and discover businesses, save favorites, and manage personal preferences
2. **Business Accounts**: Publish business listings, manage multiple businesses, view partnership opportunities, and track visits/engagement

### Main Features

#### 1. Authentication & Onboarding
- **Onboarding Flow**: Interactive onboarding screens introducing app features (choose items, add to cart, pay online, track orders, find stores)
- **Login System**: Email/password authentication with "Forgot Password" functionality
- **Sign Up**: Registration with profile setup, verification code system, and terms & conditions acceptance
- **Biometric Security**: Support for fingerprint and Face ID authentication
- **Language Selection**: Multi-language support (currently Russian as default, with infrastructure for additional languages)

#### 2. Home Screen
- **Dynamic Content Sections**:
  - Promotional carousel with offers and categories
  - Popular products/businesses section
  - Flash sale section with time-limited offers
  - Best sellers showcase
  - Most popular items
  - Featured banners (e.g., "Новые места", "Русское сообщество Шанхай")
- **Business-Specific Features** (for business accounts):
  - "My Businesses" section displaying published listings
  - Partnership opportunities section
- **Quick Access**: Search and notification icons in app bar

#### 3. Discovery & Categories
- **Category Browsing**: Organized categories including:
  - Entertainment (Развлечения)
  - Restaurants (Рестораны)
  - Services (Услуги)
  - Businesses (Бизнесы)
- **Expandable Category Navigation**: Hierarchical category structure with expansion panels
- **Category-Specific Pages**: Dedicated screens for kids products, on-sale items, brand pages

#### 4. Search Functionality
- **Advanced Search**:
  - Recent search history
  - Search suggestions
  - Comprehensive filtering system:
    - Size filter
    - Color filter
    - Brand filter
    - Price range filter
    - Sort options
  - Search results with "no results" handling
- **Quick Search**: Accessible from app bar on all main screens

#### 5. Product/Business Details
- **Comprehensive Information Display**:
  - Product images gallery
  - Product availability tags (in stock, out of stock)
  - Notify when available feature
  - Product reviews and ratings
  - Add review functionality
  - Size guide
  - Shipping information
  - Return policy
  - Store pickup availability
  - Location-based store availability
- **Actions**:
  - Add to cart
  - Buy now (direct purchase)
  - Add to favorites/bookmarks
  - Share product
- **Quantity Selection**: Increment/decrement controls

#### 6. Shopping Cart & Checkout
- **Cart Management**:
  - View cart items
  - Update quantities
  - Remove items
  - Empty cart state
- **Checkout Process**:
  - Address selection/management
  - Review & payment screen
  - Multiple payment methods:
    - Credit/debit cards
    - Cash on delivery
    - Wallet/credit balance
  - Add new card functionality
  - Order confirmation ("Thanks for order" screen)

#### 7. Favorites & Bookmarks
- **For Individual Users**: Save favorite businesses/products
- **For Business Accounts**: "My Businesses" view showing published listings with filtering options:
  - Category filter
  - Location filter
  - Sort options

#### 8. Business Publishing (Business Accounts Only)
- **Publish Business Form**:
  - Business name
  - Description
  - Category selection
  - Address
  - Phone number
  - Website
  - Image selection
- **Business Management**:
  - View all published businesses
  - Edit business information
  - Track business performance

#### 9. Profile & Account Management
- **Profile Information**:
  - Edit profile screen
  - Profile picture management
  - Personal information updates
- **Account Features**:
  - Address management (add, edit, delete addresses)
  - Payment methods (cards management)
  - Wallet functionality:
    - View wallet balance
    - Wallet transaction history
    - Return/refund tracking
  - Order history:
    - Processing orders
    - Canceled orders
    - Delivered orders
    - Cancel order functionality with reason selection
  - Notification settings
  - Language preferences
  - Help & support (chat/FAQ)
  - Preferences/settings

#### 10. Notifications
- **Notification System**:
  - Notification list screen
  - Enable/disable notifications
  - Notification permission handling
  - Empty notification state
  - Notification settings/options

#### 11. Orders & Tracking
- **Order Management**:
  - View all orders
  - Order status tracking
  - Cancel orders with reason selection
  - Order details
- **For Business Accounts**: "Visits" tracking instead of orders

## User Interface Design

### Design System

#### Color Scheme
- **Primary Color**: Purple (#7B61FF) - used for buttons, active states, and accents
- **Primary Material Color**: Extended purple palette with shades from 50-900
- **Text Colors**: 
  - Black (#16161E) for primary text
  - Gray scale variants (80%, 60%, 40%, 20%, 10%, 5% opacity) for secondary text
- **Background**: Clean white background for light theme
- **Accent Colors**: Used for special offers, discounts, and highlights

#### Typography
- **Primary Font**: "Plus Jakarta" (Regular, Medium, Bold weights)
- **Display Font**: "Grandis Extended" (Thin, Regular, Medium, Bold, Black weights)
- Font sizes and weights optimized for readability across all screen sizes

#### UI Components
- **Buttons**:
  - Elevated buttons with rounded corners (primary actions)
  - Outlined buttons (secondary actions)
  - Text buttons (tertiary actions)
  - Floating action button for business publishing (business accounts)
- **Cards**: Elevated cards with rounded corners for content sections
- **Navigation**: Bottom navigation bar with 4 main sections (Home, Categories, Favorites/My Businesses, Profile)
- **App Bar**: Clean, minimal app bar with search and notification icons
- **Forms**: Consistent input fields with validation
- **Loading States**: Custom loading animations (skeleton screens, shimmer effects)

#### Layout & Spacing
- Consistent padding system (defaultPadding constant)
- Rounded corners (defaultBorderRadious)
- Smooth page transitions using FadeThroughTransition
- Scrollable content with CustomScrollView and Slivers for performance

#### Visual Elements
- **Icons**: Custom SVG icons for all major actions and features
- **Images**: Support for network images with caching
- **Illustrations**: Custom illustrations for empty states and onboarding
- **Banners**: Multiple banner styles for promotions and featured content
- **Badges**: For notifications, discounts, and status indicators

### Screen Organization
- **100+ Screens** covering all e-commerce and business directory needs
- **Modular Component Structure**: Reusable components for consistency
- **Route Management**: Centralized routing system
- **State Management**: Local state management with StatefulWidget

### Responsive Design
- Optimized for both Android and iOS
- Safe area handling for notched devices
- Adaptive layouts for different screen sizes

## Technical Stack

### Framework & Language
- **Flutter**: Cross-platform mobile development
- **Dart**: Programming language (SDK >=3.2.0 <4.0.0)

### Key Dependencies
- `flutter_svg`: SVG icon rendering
- `cached_network_image`: Optimized image loading
- `flutter_rating_bar`: Product rating display
- `animations`: Smooth page transitions
- `url_launcher`: External link handling
- `form_field_validator`: Form validation
- `flutter_localizations`: Internationalization support

### Architecture
- **Component-Based**: Modular, reusable components
- **Screen-Based Navigation**: Named routes with route constants
- **Theme System**: Centralized theming with light/dark theme support (dark theme infrastructure included)
- **Localization**: ARB files for multi-language support (Russian, with extensibility for more languages)

## Special Features

### Business Account Enhancements
- Floating action button for quick business publishing
- Customized navigation labels ("Мой бизнес" instead of app title)
- Partnership opportunities section
- Business performance tracking
- "My Businesses" management screen

### User Experience Enhancements
- Custom loading animations (YouTube/LinkedIn style skeleton screens)
- Smooth page transitions
- Empty state illustrations
- Error handling screens (no internet, server error, etc.)
- Permission handling (notifications, location)

### Localization
- Russian language as primary/default
- Infrastructure for additional languages (English, French, German, Italian, Japanese, Hindi flags included)
- ARB file-based localization system

## Target Use Cases

1. **Individual Users**:
   - Discover Russian-friendly businesses in Shanghai
   - Find restaurants, entertainment, and services
   - Save favorite places
   - Get directions and contact information

2. **Business Owners**:
   - Publish business listings
   - Reach the Russian community in Shanghai
   - Manage multiple business locations
   - Track customer engagement
   - Explore partnership opportunities

## Development Status
- **Template Status**: Complete Flutter e-commerce template
- **Backend Integration**: UI ready, requires backend connection (Firebase, WordPress, or custom API)
- **Theme Support**: Light theme implemented, dark theme infrastructure available
- **Platform Support**: Android and iOS ready

This app provides a complete, production-ready UI for an e-commerce and business directory platform specifically tailored for the Russian community in Shanghai, with special features for both individual users and business owners.

