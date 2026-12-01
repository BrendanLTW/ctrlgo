import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ctrlgo/app/env.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Starts Firebase, or doesn't. Returns whether accounts work in this build.
///
/// With `FIREBASE_EMULATOR_HOST` set (e.g. 10.0.2.2 from the Android
/// emulator), it talks to the local emulators under the offline
/// `demo-ctrlgo` project, which needs no Firebase account.
// shortcut: no real project yet (owner to create; PLAN 3.1 note). Then
// `flutterfire configure` adds firebase_options.dart and this uses it when
// no emulator host is given.
Future<bool> initFirebase() async {
  const host = Env.firebaseEmulatorHost;
  if (host.isEmpty) return false;
  final ios = defaultTargetPlatform == TargetPlatform.iOS;
  await Firebase.initializeApp(
    options: FirebaseOptions(
      // Placeholders: the emulators check nothing but the project id.
      apiKey: 'demo-key',
      appId: ios ? '1:1:ios:1' : '1:1:android:1',
      messagingSenderId: '1',
      projectId: 'demo-ctrlgo',
    ),
  );
  await FirebaseAuth.instance.useAuthEmulator(host, 9099);
  FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
  return true;
}
