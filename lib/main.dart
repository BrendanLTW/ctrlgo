import 'package:ctrlgo/app/app.dart';
import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/app/firebase_init.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final firebase = await initFirebase();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseReadyProvider.overrideWithValue(firebase),
      ],
      child: const CtrlGoApp(),
    ),
  );
}
