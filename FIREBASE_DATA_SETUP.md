# Firebase Data Setup Guide

This guide explains how to populate Firebase Firestore with sample data for categories, businesses, and offers.

## Quick Start (Terminal)

```bash
# 1. Authenticate with Google Cloud (one-time setup)
gcloud auth application-default login --project orienta-cn

# 2. Navigate to functions directory
cd functions

# 3. Populate the data
npm run populate-data

# 4. Deploy Firestore rules and indexes
cd ..
firebase deploy --only firestore:rules,firestore:indexes
```

## Collections Structure

### Categories Collection (`categories`)
Each document should have:
- `title` (String): Category name in English
- `title_en`, `title_ru`, `title_zh` (String, optional): Translations
- `image` (String, optional): Image URL
- `svgSrc` (String, optional): SVG icon path
- `hasImage` (Boolean): Whether category has an image
- `order` (Number): Display order
- `parentId` (String, optional): For subcategories

### Businesses Collection (`businesses`)
Each document should have:
- `image` (String): Business image URL
- `title` (String): Business name
- `category` (String): Category name
- `description` (String): Business description
- `address` (String, optional): Business address
- `phone` (String, optional): Contact phone
- `website` (String, optional): Website URL
- `rating` (Number): Rating (0-5)
- `reviewCount` (Number): Number of reviews
- `isPopular` (Boolean): Show in popular section
- `isFeatured` (Boolean): Show in featured section
- `isRecommended` (Boolean): Show in recommended section
- `createdAt` (Timestamp): When the business was added

### Offers Collection (`offers`)
Each document should have:
- `image` (String): Offer image URL
- `title` (String, optional): Offer title
- `style` (String): Banner style ('style1', 'style2', 'style3', 'style4')
- `discountPercent` (Number, optional): Discount percentage
- `isActive` (Boolean): Whether offer is active
- `order` (Number): Display order
- `createdAt` (Timestamp): When the offer was added

## How to Populate Data

### Option 1: Using Terminal Script (Recommended)

The easiest way to populate data is using the Node.js script:

```bash
# Navigate to functions directory
cd functions

# Run the population script
npm run populate-data
```

This script will:
1. Clear any existing data in categories, businesses, and offers
2. Populate all sample data
3. Show a summary of what was added

**Prerequisites:**
- Google Cloud CLI (`gcloud`) installed
- Authenticated with `gcloud auth application-default login`

### Option 2: Using Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/project/orienta-cn/firestore)
2. Create collections: `categories`, `businesses`, `offers`
3. Add documents manually with the structure described above

### Option 3: Using the Flutter App

You can also call the `FirebaseDataPopulator` service from your Flutter app:

```dart
import 'package:shop/services/firebase_data_populator.dart';

// Populate all data
await FirebaseDataPopulator.populateAllData();
```

**Note:** This requires the user to be authenticated and have admin access.

## Sample Data Included

The populate script includes:
- **9 Categories**: Entertainment, Restaurants, Services, Shops, Businesses, Education, Health, Sports, Beauty
- **12 Businesses**: Mix of popular, featured, and recommended businesses
- **4 Offers**: Different banner styles for the carousel

## Firestore Indexes

The indexes are defined in `firestore.indexes.json` and deployed with:

```bash
firebase deploy --only firestore:indexes
```

Required indexes:
- `businesses`: `isPopular` + `rating` (desc)
- `businesses`: `isFeatured` + `rating` (desc)
- `businesses`: `isRecommended` + `rating` (desc)
- `businesses`: `category` + `rating` (desc)
- `categories`: `hasImage` + `order` (asc)
- `offers`: `isActive` + `order` (asc)

## Security Rules

The Firestore rules in `firestore.rules` allow public read access to:
- `categories`
- `businesses`
- `offers`

Write access is restricted to admin (via Firebase Console or Admin SDK).

## Adding More Data

To add more businesses, categories, or offers:

1. Use the Firebase Console or a dedicated Admin SDK script.
2. Add items to the respective collections (`categories`, `businesses`, `offers`).
3. Re-run the script or import flow you use for your Firebase project.

**Warning:** If your import script clears collections before seeding, remove that behavior before running it against production data.
