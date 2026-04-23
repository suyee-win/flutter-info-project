// このファイルはFlutterFire CLIで自動生成されます。
// flutterfire configure を実行して置き換えてください。
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA2R9-C7j-tAeAvF36Nl817eaITyIJ-uqw',
    appId: '1:419123981423:android:5682132213002ec4a3319a',
    messagingSenderId: '419123981423',
    projectId: 'flutter-info-app-4a771',
    storageBucket: 'flutter-info-app-4a771.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDhnnCIpkGBPyK7oc8Ilyo6Jq8U8Vt6z-U',
    appId: '1:419123981423:ios:6fb78a91a50f1004a3319a',
    messagingSenderId: '419123981423',
    projectId: 'flutter-info-app-4a771',
    storageBucket: 'flutter-info-app-4a771.firebasestorage.app',
    iosBundleId: 'syw.info.app',
  );

}