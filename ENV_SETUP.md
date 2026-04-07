# Environment Variables Setup

This project uses environment variables to securely store API keys and sensitive configuration.

## Setup Instructions

1. **Copy the example file:**
   ```bash
   cp .env.example .env
   ```

2. **Edit `.env` file** and add your actual API keys and credentials:
   ```env
   # Google Places API Key
   GOOGLE_PLACES_API_KEY=your_actual_api_key_here
   
   # Email Configuration (for Firebase Functions)
   EMAIL_USER=your_email@gmail.com
   EMAIL_PASSWORD=your_email_password_here
   
   # Optional: Google Translate API Key
   GOOGLE_TRANSLATE_API_KEY=your_key_here
   ```

## Important Notes

- **Never commit `.env` to version control** - it's already in `.gitignore`
- The `.env.example` file is a template and can be committed
- For **Firebase Functions**, email credentials are managed via Firebase Functions params/secrets:
  - Set `EMAIL_USER`: `firebase functions:config:set email.user="your_email@gmail.com"`
  - Set `EMAIL_PASSWORD`: `firebase functions:secrets:set EMAIL_PASSWORD`

## Flutter App

The Flutter app loads environment variables from `.env` file on startup. Make sure:
- `.env` file exists in the project root
- `.env` is listed in both app asset sections:
  - `apps/client_app/pubspec.yaml`
  - `apps/business_app/pubspec.yaml`
- Run `flutter pub get` inside each app package after updating dependencies

## Firebase Functions

Firebase Functions use Firebase's built-in parameter and secret management:
- **Params** (for non-sensitive config): `firebase functions:config:set`
- **Secrets** (for sensitive data): `firebase functions:secrets:set`

The email triggers already use this system, so you don't need to add email credentials to `.env` for functions.
