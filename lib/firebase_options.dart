// File generated from your google-services.json
// Do not edit manually.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Web is not configured. Add a web app in Firebase Console.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'iOS is not configured. Add an iOS app in Firebase Console.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBlp2JKp6ETNvZAIrr9Az_Rq3ouvJR2Jf0',
    appId: '1:92501046409:android:d1cedee901281081ad8258',
    messagingSenderId: '92501046409',
    projectId: 'mubs-chat-b3be1',
    storageBucket: 'mubs-chat-b3be1.firebasestorage.app',
  );
}
