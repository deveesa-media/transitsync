import 'package:flutter_riverpod/flutter_riverpod.dart';

/// DEMO ONLY. This flag lives in the browser, so it protects nothing.
/// Real protection (login, roles, tokens, who may read which data) must be
/// enforced by the backend on every API call.
class AdminAuthNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void signIn() => state = true;

  void signOut() => state = false;
}

final adminAuthProvider =
    NotifierProvider<AdminAuthNotifier, bool>(AdminAuthNotifier.new);
