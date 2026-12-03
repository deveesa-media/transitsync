import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final adminAuthHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final adminFirebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final adminAuthFirestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

class AdminNotAuthorizedException implements Exception {
  const AdminNotAuthorizedException();
}

class AdminAuthNotifier extends Notifier<bool> {
  String? _currentAdmin;

  String? get apiToken => null;

  String get currentAdminLabel =>
      _currentAdmin ??
      ref.read(adminFirebaseAuthProvider).currentUser?.email ??
      'admin';

  @override
  bool build() => false;

  Future<bool> signIn(String email, String password, {String? apiToken}) async {
    state = false;
    _currentAdmin = null;
    final credential = await ref
        .read(adminFirebaseAuthProvider)
        .signInWithEmailAndPassword(email: email.trim(), password: password);
    final user = credential.user;
    final adminDocument = user == null
        ? null
        : await ref
              .read(adminAuthFirestoreProvider)
              .collection('admins')
              .doc(user.uid)
              .get();
    if (user == null ||
        adminDocument == null ||
        adminDocument.data()?['role'] != 'admin') {
      await ref.read(adminFirebaseAuthProvider).signOut();
      throw const AdminNotAuthorizedException();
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
