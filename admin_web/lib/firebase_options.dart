// このファイルはFlutterFire CLIで自動生成されます。
// flutterfire configure を実行して置き換えてください。
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions are not supported for this platform.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDThCJVgbsd-fzhUN5l8F5jshDABSwGUoE',
    appId: '1:419123981423:web:60562b08844b3ab0a3319a',
    messagingSenderId: '419123981423',
    projectId: 'flutter-info-app-4a771',
    authDomain: 'flutter-info-app-4a771.firebaseapp.com',
    storageBucket: 'flutter-info-app-4a771.firebasestorage.app',
    measurementId: 'G-819X81T6HS',
  );

}