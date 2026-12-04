import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:moviezapp/app/mobile.app.dart';
import 'package:moviezapp/app/web.app.dart';
import 'package:moviezapp/firebase_options.dart';
import 'package:moviezapp/utils/notification.service.dart';
//  flutter run -d chrome --web-renderer html --web-hostname localhost --web-port 5000
//  flutter build web --web-renderer html --csp
//  flutter build web --web-renderer html --release

//  https://moviezapp-spverse.web.app/
// flutter build apk --target=lib/app/main.dart --flavor prod --split-per-abi --target-platform android-arm,android-arm64 --obfuscate --split-debug-info=build/debug-info
// flutter build appbundle --target=lib/app/main.dart --flavor prod --target-platform android-arm,android-arm64 --obfuscate --split-debug-info=build/debug-info
/*
https://api.themoviedb.org/3/person/22226/movie_credits?api_key=8d5a3dfeea83619117402fc317d79d25
*/

Future<void> _ensureFirebaseInitialized() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') rethrow;
  }
}

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await _ensureFirebaseInitialized();
  debugPrint("Handling a background message: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _ensureFirebaseInitialized();

  if (kIsWeb) {
    final isMobileWeb = defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    runApp(WebApp(isMobileWeb: isMobileWeb));
    return;
  }

  if (defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS) {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    try {
      await NotificationService.init();
    } catch (e) {
      debugPrint("NotificationService.init failed: $e");
    }
    runApp(const MobileApp());
  }
}
