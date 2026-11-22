import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/models/trip.dart';
import 'screens/home_screen.dart';
import 'screens/results_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/trip_detail_screen.dart';

final passengerRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/results',
        builder: (context, state) {
          final params = state.uri.queryParameters;
          return ResultsScreen(
            query: TripQuery(
              fromId: params['from'] ?? '',
              toId: params['to'] ?? '',
              departMinuteOfDay: int.tryParse(params['at'] ?? ''),
            ),
          );
        },
      ),
      GoRoute(
        path: '/trip/:id',
        builder: (context, state) =>
            TripDetailScreen(tripId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
