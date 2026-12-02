import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

/// Firebase config for Broker Vault (project: brokervault-e083a).
/// Android only for now. Add iOS here when the App Store launch comes.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for $defaultTargetPlatform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD1byU_HTjkQ7jXRdaoj6-0qpRl45x1JfM',
    appId: '1:1084023543411:android:9c069ba4687393ac3e3c06',
    messagingSenderId: '1084023543411',
    projectId: 'brokervault-e083a',
    storageBucket: 'brokervault-e083a.firebasestorage.app',
  );
}