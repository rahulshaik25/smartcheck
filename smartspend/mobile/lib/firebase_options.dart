import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return const FirebaseOptions(
      apiKey: 'REPLACE_WITH_YOUR_FIREBASE_API_KEY',
      appId: 'REPLACE_WITH_YOUR_FIREBASE_APP_ID',
      messagingSenderId: 'REPLACE_WITH_YOUR_FIREBASE_MESSAGING_SENDER_ID',
      projectId: 'REPLACE_WITH_YOUR_FIREBASE_PROJECT_ID',
      authDomain: 'REPLACE_WITH_YOUR_FIREBASE_AUTH_DOMAIN',
      storageBucket: 'REPLACE_WITH_YOUR_FIREBASE_STORAGE_BUCKET',
      iosClientId: 'REPLACE_WITH_YOUR_IOS_CLIENT_ID',
      iosBundleId: 'com.example.smartspend',
      androidClientId: 'REPLACE_WITH_YOUR_ANDROID_CLIENT_ID',
      androidApplicationId: 'com.example.smartspend',
    );
  }
}
