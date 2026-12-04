// Example only. Copy this file to firebase_options.dart and put your own Firebase keys,
// or generate the real file with: flutterfire configure
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'REPLACE_ME', appId: 'REPLACE_ME', messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
  );
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_ME', appId: 'REPLACE_ME', messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_ME', appId: 'REPLACE_ME', messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
  );
}
