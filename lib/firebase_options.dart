// File generated manually based on project credentials for Firebase.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC0s1Hmxx751uZjb2NUB3GuDdjPDu2YEwY',
    appId: '1:548875250243:web:b1dcaab712047d9d2c02f6',
    messagingSenderId: '548875250243',
    projectId: 'baraban-b501c',
    authDomain: 'baraban-b501c.firebaseapp.com',
    storageBucket: 'baraban-b501c.firebasestorage.app',
    measurementId: 'G-80PYVJ0EV8',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC0s1Hmxx751uZjb2NUB3GuDdjPDu2YEwY',
    appId: '1:548875250243:android:e7b8942b7c4ccefe2c02f6',
    messagingSenderId: '548875250243',
    projectId: 'baraban-b501c',
    storageBucket: 'baraban-b501c.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC0s1Hmxx751uZjb2NUB3GuDdjPDu2YEwY',
    appId: '1:548875250243:web:b1dcaab712047d9d2c02f6',
    messagingSenderId: '548875250243',
    projectId: 'baraban-b501c',
    storageBucket: 'baraban-b501c.firebasestorage.app',
    iosBundleId: 'com.example.migalaxyshop',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyC0s1Hmxx751uZjb2NUB3GuDdjPDu2YEwY',
    appId: '1:548875250243:web:b1dcaab712047d9d2c02f6',
    messagingSenderId: '548875250243',
    projectId: 'baraban-b501c',
    storageBucket: 'baraban-b501c.firebasestorage.app',
    iosBundleId: 'com.example.migalaxyshop',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyC0s1Hmxx751uZjb2NUB3GuDdjPDu2YEwY',
    appId: '1:548875250243:web:b1dcaab712047d9d2c02f6',
    messagingSenderId: '548875250243',
    projectId: 'baraban-b501c',
    authDomain: 'baraban-b501c.firebaseapp.com',
    storageBucket: 'baraban-b501c.firebasestorage.app',
    measurementId: 'G-80PYVJ0EV8',
  );
}
