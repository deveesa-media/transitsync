import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'firebase_options.dart';

Future<bool> initializeTransitFirebase() async {
  WidgetsFlutterBinding.ensureInitialized();
  final hasExplicitConfig = FirebaseRuntimeOptions.isConfigured;
  if (!hasExplicitConfig &&
      !kIsWeb &&
      defaultTargetPlatform != TargetPlatform.android) {
    return false;
  }

  try {
    if (hasExplicitConfig) {
      await Firebase.initializeApp(
        options: FirebaseRuntimeOptions.currentPlatform,
      );
    } else if (kIsWeb) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.web);
    } else {
      await Firebase.initializeApp();
    }
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
    return true;
  } on Object catch (_) {
    return false;
  }
}
