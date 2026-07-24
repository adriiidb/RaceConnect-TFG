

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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBsGYFhAStYQYwPnLI5u5LTSmuAPMtLqiE',
    appId: '1:285309551533:android:3fbd8cd4e94ebe225e5724',
    messagingSenderId: '285309551533',
    projectId: 'loginraceconnect',
    storageBucket: 'loginraceconnect.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCSxyqNgVv45jyomadR_3epZTi4o5AulD4',
    appId: '1:285309551533:ios:c57810f30e57ee255e5724',
    messagingSenderId: '285309551533',
    projectId: 'loginraceconnect',
    storageBucket: 'loginraceconnect.firebasestorage.app',
    iosClientId: '285309551533-lviukhgiiabbdmgtnleeuamnkdti7ll4.apps.googleusercontent.com',
    iosBundleId: 'com.example.raceConnect',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAmSCfIj2fHcT35uhJWu5b40a5G8NsCKts',
    appId: '1:285309551533:web:c1f48c3798c814b75e5724',
    messagingSenderId: '285309551533',
    projectId: 'loginraceconnect',
    authDomain: 'loginraceconnect.firebaseapp.com',
    storageBucket: 'loginraceconnect.firebasestorage.app',
    measurementId: 'G-ZVLSJ3V5D6',
  );

}