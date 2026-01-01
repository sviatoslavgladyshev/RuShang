# Firebase Setup Instructions

This project has been configured to use Firebase. Follow these steps to complete the setup:

## Step 1: Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or select an existing project
3. Follow the setup wizard to create your project

## Step 2: Add Android App to Firebase

1. In Firebase Console, click the Android icon to add an Android app
2. Enter your package name: `com.example.shop`
3. Download the `google-services.json` file
4. Place it in: `android/app/google-services.json`

## Step 3: Add iOS App to Firebase

1. In Firebase Console, click the iOS icon to add an iOS app
2. Enter your bundle ID (check your iOS project settings)
3. Download the `GoogleService-Info.plist` file
4. Place it in: `ios/Runner/GoogleService-Info.plist`
5. Open Xcode and add the file to the Runner target

## Step 4: Install Dependencies

Run the following command to install Flutter dependencies:

```bash
flutter pub get
```

## Step 5: For iOS - Install Pods

If you're developing for iOS, run:

```bash
cd ios
pod install
cd ..
```

## Step 6: Verify Setup

The app should now be connected to Firebase. The following Firebase services are configured:

- **Firebase Core** - Base Firebase functionality
- **Firebase Auth** - User authentication
- **Cloud Firestore** - NoSQL database
- **Firebase Storage** - File storage
- **Firebase Analytics** - Analytics tracking

## Troubleshooting

- Make sure `google-services.json` is in `android/app/` directory
- Make sure `GoogleService-Info.plist` is added to the iOS project in Xcode
- Run `flutter clean` and `flutter pub get` if you encounter build issues
- For iOS, ensure you've run `pod install` in the `ios` directory

