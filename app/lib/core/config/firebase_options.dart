import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';

abstract final class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform =>
      kIsWeb ? web : FirebaseRuntimeOptions.currentPlatform;

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAlbkN0iAXYVKruY9MEvrEhKKseqvYFygU',
    appId: '1:764114882833:web:d5f5a56bee89d10e207cb0',
    messagingSenderId: '764114882833',
    projectId: 'transitsync-bd4f3',
    authDomain: 'transitsync-bd4f3.firebaseapp.com',
    storageBucket: 'transitsync-bd4f3.firebasestorage.app',
    measurementId: 'G-36GM99LG89',
  );
}

abstract final class FirebaseRuntimeOptions {
  static const _expectedProjectId = 'transitsync-bd4f3';
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  static const _storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );

  static List<String> get _missingFields => [
    if (_apiKey.isEmpty) 'FIREBASE_API_KEY',
    if (_appId.isEmpty) 'FIREBASE_APP_ID',
    if (_messagingSenderId.isEmpty) 'FIREBASE_MESSAGING_SENDER_ID',
    if (_projectId.isEmpty) 'FIREBASE_PROJECT_ID',
  ];

  static bool get isConfigured => _missingFields.isEmpty;

  static FirebaseOptions get currentPlatform {
    final missing = _missingFields;
    if (missing.isNotEmpty) {
      throw StateError(
        'Missing Firebase configuration: ${missing.join(', ')}. '
        'Pass the project values with --dart-define.',
      );
    }
    if (_projectId != _expectedProjectId) {
      throw StateError(
        'Firebase project mismatch. Expected $_expectedProjectId, '
        'received $_projectId.',
      );
    }

    return FirebaseOptions(
      apiKey: _apiKey,
      appId: _appId,
      messagingSenderId: _messagingSenderId,
      projectId: _projectId,
      authDomain: _authDomain.isEmpty ? null : _authDomain,
      storageBucket: _storageBucket.isEmpty ? null : _storageBucket,
    );
  }
}
