import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/motion/app_page.dart';
import '../passenger/screens/map_screen.dart';
import '../passenger/screens/nearby_stations_screen.dart';
import 'auth_provider.dart';
import 'screens/ai_dashboard_screen.dart';
import 'screens/admin_shell.dart';
import 'screens/comparison_screen.dart';
import 'screens/demand_screen.dart';
import 'screens/fleet_screen.dart';
import 'screens/lines_screen.dart';
import 'screens/login_screen.dart';
import 'screens/overview_screen.dart';
import 'screens/performance_screen.dart';
import 'screens/pitch_screen.dart';
import 'screens/transparency_screen.dart';

Page<void> _page(GoRouterState state, Widget child) =>
    appPage(state: state, child: child);

final adminRouterProvider = Provider<GoRouter>((ref) {
  final signedIn = ref.watch(adminAuthProvider);
  final router = GoRouter(
    initialLocation: signedIn ? '/overview' : '/login',
    redirect: (context, state) {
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
            path: '/demand',
            pageBuilder: (context, state) => _page(state, const DemandScreen()),
          ),
          GoRoute(
            path: '/lines',
            pageBuilder: (context, state) => _page(state, const LinesScreen()),
          ),
          GoRoute(
            path: '/fleet',
            pageBuilder: (context, state) => _page(state, const FleetScreen()),
          ),
          GoRoute(
            path: '/performance',
            pageBuilder: (context, state) =>
                _page(state, const PerformanceScreen()),
          ),
          GoRoute(
            path: '/pitch',
            pageBuilder: (context, state) => _page(state, const PitchScreen()),
          ),
          GoRoute(
            path: '/ai',
            pageBuilder: (context, state) =>
                _page(state, const AiDashboardScreen()),
          ),
          GoRoute(
            path: '/transparency',
            pageBuilder: (context, state) =>
                _page(state, const TransparencyScreen()),
          ),
          GoRoute(
            path: '/comparison',
            pageBuilder: (context, state) =>
                _page(state, const ComparisonScreen()),
          ),
          GoRoute(
            path: '/nearby',
            pageBuilder: (context, state) => _page(
              state,
              const NearbyStationsScreen(allowTripSearch: false),
            ),
          ),
          GoRoute(
            path: '/map',
            pageBuilder: (context, state) => _page(
              state,
              MapScreen(
                selectLocation: state.uri.queryParameters['pick'] == 'true',
                focusStationId: state.uri.queryParameters['station'],
              ),
            ),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
