# Firebase Deployment

## Flutter Apps

Run each app from its own package:

```bash
cd apps/client_app
flutter run

cd ../business_app
flutter run
```

## Firebase Functions

Deploy both backends as separate Firebase codebases:

```bash
firebase deploy --only functions:client-backend
firebase deploy --only functions:business-backend
```

Or deploy everything together:

```bash
firebase deploy
```

## Notes

- Shared Firebase app configuration lives in `packages/shared_flutter/lib/firebase_options.dart`.
- Client and business functions share Firebase Admin helpers from `packages/shared_backend_core/`.
- Firestore and Storage rules remain at the repository root.
