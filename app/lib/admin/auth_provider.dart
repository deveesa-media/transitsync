import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Admin access stays disabled until a server-backed authentication flow exists.
class AdminAuthNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void signOut() => state = false;
}

final adminAuthProvider =
    NotifierProvider<AdminAuthNotifier, bool>(AdminAuthNotifier.new);
