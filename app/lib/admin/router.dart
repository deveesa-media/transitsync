import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'admin_transit_catalog.dart';
import 'auth_provider.dart';
import 'screens/admin_shell.dart';
import 'screens/admin_settings_screen.dart';
import 'screens/add_fare_screen.dart';
import 'screens/add_station_screen.dart';
import 'screens/fares_screen.dart';
import 'screens/login_screen.dart';
import 'screens/lines_screen.dart';
import 'screens/missing_coords_screen.dart';
import 'screens/overview_screen.dart';
import 'screens/prices_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/schedules_screen.dart';
import 'screens/stations_screen.dart';
import 'screens/station_duplicates_screen.dart';
import 'screens/transport_settings_screen.dart';
import 'screens/train_routes_screen.dart';
import 'screens/urban_networks_admin_screen.dart';
import 'screens/users_screen.dart';

Page<void> _page(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);

final adminRouterProvider = Provider<GoRouter>((ref) {
  final signedIn = ref.read(adminAuthProvider);
  final router = GoRouter(
    initialLocation: signedIn ? '/overview' : '/login',
    redirect: (context, state) {
      final signedIn = ref.read(adminAuthProvider);
      final isDemoMode = ref.read(adminDemoModeProvider);
      final atLogin = state.matchedLocation == '/login';
      if (!signedIn && !isDemoMode && !atLogin) return '/login';
      if ((signedIn || isDemoMode) && atLogin) return '/overview';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => NoTransitionPage<void>(
          key: state.pageKey,
          child: const LoginScreen(),
        ),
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
            pageBuilder: (context, state) => _page(
              state,
              StationsScreen(
                initialSearch: state.uri.queryParameters['search'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: '/stations/pending-coordinates',
            redirect: (context, state) => '/missing-coordinates',
          ),
          GoRoute(
            path: '/stations/add',
            pageBuilder: (context, state) => _page(
              state,
              AddStationScreen(
                station: state.extra is AdminTransitStation
                    ? state.extra as AdminTransitStation
                    : null,
              ),
            ),
          ),
          GoRoute(
            path: '/missing-coordinates',
            pageBuilder: (context, state) =>
                _page(state, const MissingCoordsScreen()),
          ),
          GoRoute(
            path: '/bulk-import',
            redirect: (context, state) => '/overview',
          ),
          GoRoute(
            path: '/fares/add',
            pageBuilder: (context, state) =>
                _page(state, const AddFareScreen()),
          ),
          GoRoute(
            path: '/stations/duplicates',
            pageBuilder: (context, state) =>
                _page(state, const StationDuplicatesScreen()),
          ),
          GoRoute(
            path: '/trips',
            pageBuilder: (context, state) =>
                _page(state, const SchedulesScreen()),
          ),
          GoRoute(
            path: '/train-routes',
            pageBuilder: (context, state) =>
                _page(state, const TrainRoutesScreen()),
          ),
          GoRoute(path: '/schedules', redirect: (context, state) => '/trips'),
          GoRoute(
            path: '/users',
            pageBuilder: (context, state) => _page(state, const UsersScreen()),
          ),
          GoRoute(
            path: '/prices',
            pageBuilder: (context, state) => _page(state, const PricesScreen()),
          ),
          GoRoute(
            path: '/fares',
            pageBuilder: (context, state) => _page(state, const FaresScreen()),
          ),
          GoRoute(
            path: '/reports',
            pageBuilder: (context, state) =>
                _page(state, const ReportsScreen()),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) =>
                _page(state, const AdminSettingsScreen()),
          ),
          GoRoute(
            path: '/lines',
            pageBuilder: (context, state) => _page(state, const LinesScreen()),
          ),
          GoRoute(
            path: '/transport-settings',
            pageBuilder: (context, state) =>
                _page(state, const TransportSettingsScreen()),
          ),
          GoRoute(
            path: '/urban-networks',
            pageBuilder: (context, state) =>
                _page(state, const UrbanNetworksAdminScreen()),
          ),
        ],
      ),
    ],
  );
  ref.listen<bool>(adminAuthProvider, (_, _) => router.refresh());
  ref.listen<bool>(adminDemoModeProvider, (_, _) => router.refresh());
  ref.onDispose(router.dispose);
  return router;
});
