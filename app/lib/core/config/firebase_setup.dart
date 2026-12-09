import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'firebase_options.dart';

Future<bool> initializeTransitFirebase() async {
  WidgetsFlutterBinding.ensureInitialized();
  final hasExplicitConfig = FirebaseRuntimeOptions.isConfigured;
  if (!hasExplicitConfig && defaultTargetPlatform != TargetPlatform.android) {
    debugPrint('Firebase skipped - running without push notifications');
    return false;
  }

  try {
    if (hasExplicitConfig) {
      await Firebase.initializeApp(
        options: FirebaseRuntimeOptions.currentPlatform,
      );
    } else {
      await Firebase.initializeApp();
    }
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
    return true;
  } on Object catch (error, stackTrace) {
    debugPrint(
      'Firebase initialization failed; continuing without Firebase: '
      '$error\n$stackTrace',
    );
    return false;
  }
}
