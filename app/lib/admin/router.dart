import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/motion/app_page.dart';
import 'auth_provider.dart';
import 'screens/admin_shell.dart';
import 'screens/login_screen.dart';
import 'screens/lines_screen.dart';
import 'screens/overview_screen.dart';
import 'screens/stations_screen.dart';

Page<void> _page(GoRouterState state, Widget child) =>
    appPage(state: state, child: child);

final adminRouterProvider = Provider<GoRouter>((ref) {
  final signedIn = ref.read(adminAuthProvider);
  final router = GoRouter(
    initialLocation: signedIn ? '/overview' : '/login',
    redirect: (context, state) {
      final signedIn = ref.read(adminAuthProvider);
      final atLogin = state.matchedLocation == '/login';
      if (!signedIn && !atLogin) return '/login';
      if (signedIn && atLogin) return '/overview';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const LoginScreen()),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AdminShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: '/overview',
            pageBuilder: (context, state) =>
                _page(state, const OverviewScreen()),
          ),
          GoRoute(
            path: '/stations',
            pageBuilder: (context, state) =>
                _page(state, const StationsScreen()),
          ),
          GoRoute(
            path: '/lines',
            pageBuilder: (context, state) => _page(state, const LinesScreen()),
          ),
        ],
      ),
    ],
  );
  ref.listen<bool>(adminAuthProvider, (_, _) => router.refresh());
  ref.onDispose(router.dispose);
  return router;
});
