import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final adminFirebaseInitializationProvider = Provider<AsyncValue<void>>(
  (ref) => const AsyncLoading<void>(),
);

final adminAuthHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final adminFirebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  if (Firebase.apps.isEmpty) {
    throw const AdminFirebaseNotInitializedException();
  }
  return FirebaseAuth.instance;
});

final adminAuthFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  if (Firebase.apps.isEmpty) {
    throw const AdminFirebaseNotInitializedException();
  }
  return FirebaseFirestore.instance;
});

class AdminNotAuthorizedException implements Exception {
  const AdminNotAuthorizedException({
    required this.uid,
    required this.role,
    required this.docExists,
  });

  final String? uid;
  final Object? role;
  final bool docExists;

  String get diagnostic =>
      'UID: ${uid ?? 'null'} / role: ${role ?? 'null'} / doc exists: $docExists';
}

class AdminAuthorizationLookupException implements Exception {
  const AdminAuthorizationLookupException({
    required this.uid,
    required this.code,
  });

  final String? uid;
  final String code;

  String get diagnostic =>
      'UID: ${uid ?? 'null'} / role: unavailable / '
      'doc exists: unknown / Firestore error: $code';
}

class AdminFirebaseNotInitializedException implements Exception {
  const AdminFirebaseNotInitializedException();
}

class AdminAuthNotifier extends Notifier<bool> {
  String? _currentAdmin;

  String? get apiToken => null;

  String get currentAdminLabel =>
      _currentAdmin ??
      ref.read(adminFirebaseAuthProvider).currentUser?.email ??
      'admin';

  @override
  bool build() {
    final initialization = ref.watch(adminFirebaseInitializationProvider);
    final user = initialization.hasValue && Firebase.apps.isNotEmpty
        ? ref.read(adminFirebaseAuthProvider).currentUser
        : null;
    if (user != null && _restoreAttemptedFor != user.uid) {
      _restoreAttemptedFor = user.uid;
      unawaited(_restoreSession(user));
    }
    return false;
  }

  String? _restoreAttemptedFor;

  Future<void> _restoreSession(User user) async {
    try {
      final document = await ref
          .read(adminAuthFirestoreProvider)
          .collection('admins')
          .doc(user.uid)
          .get();
      if (!ref.mounted) return;
      if (document.data()?['role'] == 'admin') {
        _currentAdmin = user.email;
        state = true;
      }
    } on Object catch (error, stackTrace) {
      debugPrint(
        'Restoring admin session failed for UID ${user.uid}: '
        '$error\n$stackTrace',
      );
    }
  }

  Future<bool> signIn(String email, String password, {String? apiToken}) async {
    state = false;
    _currentAdmin = null;
    final credential = await ref
        .read(adminFirebaseAuthProvider)
        .signInWithEmailAndPassword(email: email.trim(), password: password);
    final user = credential.user;
    DocumentSnapshot<Map<String, dynamic>>? adminDocument;
    if (user != null) {
      try {
        adminDocument = await ref
            .read(adminAuthFirestoreProvider)
            .collection('admins')
            .doc(user.uid)
            .get();
      } on FirebaseException catch (error) {
        debugPrint(
          'Admin document lookup failed: UID=${user.uid}, '
          'path=admins/${user.uid}, code=${error.code}, '
          'message=${error.message}',
        );
        throw AdminAuthorizationLookupException(
          uid: user.uid,
          code: error.code,
        );
      }
    }
    final documentData = adminDocument?.data();
    final role = documentData?['role'];
    final docExists = adminDocument?.exists ?? false;
    debugPrint(
      'Admin auth check: UID: ${user?.uid ?? 'null'} / '
      'document: admins/${user?.uid ?? 'null'} / '
      'doc exists: $docExists / '
      'fields: ${documentData?.keys.toList() ?? const <String>[]} / '
      'role: ${role ?? 'null'}',
    );
    if (user == null || role != 'admin') {
      if (user != null) {
        await ref.read(adminFirebaseAuthProvider).signOut();
      }
      throw AdminNotAuthorizedException(
        uid: user?.uid,
        role: role,
        docExists: docExists,
      );
    }

    _currentAdmin = user.email ?? email.trim();
    state = true;
    return true;
  }

  Future<void> signOut() async {
    await ref.read(adminFirebaseAuthProvider).signOut();
    _currentAdmin = null;
    state = false;
  }
}

final adminAuthProvider = NotifierProvider<AdminAuthNotifier, bool>(
  AdminAuthNotifier.new,
);
