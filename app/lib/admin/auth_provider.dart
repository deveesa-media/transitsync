import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The temporary credentials are accepted only in debug/test builds.
class AdminAuthNotifier extends Notifier<bool> {
  static const testEmail = 'admin@transitsync.com';
  static const testPassword = '123456';

  @override
  bool build() => false;

  bool signIn(String email, String password) {
    if (!kDebugMode || email.trim() != testEmail || password != testPassword) {
      return false;
    }
    state = true;
    return true;
  }

  void signOut() => state = false;
}

final adminAuthProvider = NotifierProvider<AdminAuthNotifier, bool>(
  AdminAuthNotifier.new,
);
