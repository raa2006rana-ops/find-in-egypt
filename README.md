# Find In Egypt

A smart lost-and-found mobile app for Egypt, built with Flutter (Dart) and Firebase. University Wireless course project.

Users report lost or found items, get automatic match suggestions, contact each other, find Amanat (lost property) centers on a map, and request a local search team to look for a lost item in the area where it was lost.

## Features

- Sign up / login with email (Firebase Authentication), with mandatory contact info (phone or social link)
- Report Lost / Found items with photo, category, governorate, city and map location
- Search and filter reports, Edit report, Mark as Resolved
- Potential Matches between lost and found reports
- Contact the reporter (call, WhatsApp, link, email)
- Account information page and profile completeness
- Amanat Centers on an OpenStreetMap map (sample data, not real centers)
- Help Me Find It: a user requests a search team for their governorate. An approved team accepts, offers a fee (agreed and paid outside the app), searches, and marks the item Found. The request is removed automatically when found or cancelled.
- In-app notifications with an unread red dot

## Tech

Flutter, Dart, Firebase Auth, Cloud Firestore, flutter_map (OpenStreetMap), geolocator, image_picker, url_launcher.

## Run it

1. Install Flutter and Chrome.
2. Create your own Firebase project and enable Email/Password sign-in and Firestore.
3. Copy `lib/firebase_options.example.dart` to `lib/firebase_options.dart` and put your own keys, or run `flutterfire configure`. This file is not committed.
4. Publish `firestore.rules` in Firebase Console > Firestore > Rules.
5. Run:

```
flutter pub get
flutter run -d chrome --web-port 8365
```

## Search teams

A user registers a team in Help Me Find It > Team. The team receives requests only after the admin sets `approved` to `true` on its document in the `teams` collection in the Firebase Console.

## Notes

- Amanat center coordinates and phone numbers are sample data for the demo.
- No payments exist in the app. Fees are free text.

## Author

Rana Saad
