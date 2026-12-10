// File generated from the Firebase console project styliq-64e58.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD_HV-xgosc7s5-rAIkShDHuXZcepW0uu8',
    appId: '1:1078889685748:web:2c33ef94e72a58d93634a1',
    messagingSenderId: '1078889685748',
    projectId: 'styliq-64e58',
    authDomain: 'styliq-64e58.firebaseapp.com',
    storageBucket: 'styliq-64e58.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD_ZtqX3mxLOL0ACtC_hBinhv9y5EaJrd8',
    appId: '1:1078889685748:android:0ef4931c1f506a4e3634a1',
    messagingSenderId: '1078889685748',
    projectId: 'styliq-64e58',
    storageBucket: 'styliq-64e58.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAKgXwk_HY4GxnPAoSFmtpdMxHWUbPGPo8',
    appId: '1:1078889685748:ios:18b590ff905b5d503634a1',
    messagingSenderId: '1078889685748',
    projectId: 'styliq-64e58',
    storageBucket: 'styliq-64e58.firebasestorage.app',
    iosClientId: '1078889685748-24vdq26snqqhc1kln1j58v0m3f3aqb91.apps.googleusercontent.com',
    iosBundleId: 'com.styliq.app.styliq',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAKgXwk_HY4GxnPAoSFmtpdMxHWUbPGPo8',
    appId: '1:1078889685748:ios:18b590ff905b5d503634a1',
    messagingSenderId: '1078889685748',
    projectId: 'styliq-64e58',
    storageBucket: 'styliq-64e58.firebasestorage.app',
    iosClientId: '1078889685748-24vdq26snqqhc1kln1j58v0m3f3aqb91.apps.googleusercontent.com',
    iosBundleId: 'com.styliq.app.styliq',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyD_HV-xgosc7s5-rAIkShDHuXZcepW0uu8',
    appId: '1:1078889685748:web:1c7a408af0f4c4e63634a1',
    messagingSenderId: '1078889685748',
    projectId: 'styliq-64e58',
    authDomain: 'styliq-64e58.firebaseapp.com',
    storageBucket: 'styliq-64e58.firebasestorage.app',
  );
}
