import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/models/trip.dart';
import '../core/models/local_transit_data.dart';
import '../core/motion/app_page.dart';
import '../core/providers/settings_provider.dart';
import '../core/services/meeting_point_service.dart';
import 'widgets/place_picker_sheet.dart';
import 'screens/home_screen.dart';
import 'screens/green_impact_screen.dart';
import 'screens/fake_call_screen.dart';
import 'screens/feedback_screen.dart';
import 'screens/map_screen.dart';
import 'screens/meeting_point_screen.dart';
import 'screens/nearby_stations_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/results_screen.dart';
import 'screens/saved_items_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/trip_detail_screen.dart';

final passengerRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: ref.read(settingsProvider).onboardingDone
        ? '/'
        : '/onboarding',
    redirect: (context, state) {
      final onboardingDone = ref.read(settingsProvider).onboardingDone;
      final onOnboarding = state.matchedLocation == '/onboarding';
      if (!onboardingDone && !onOnboarding) return '/onboarding';
      if (onboardingDone && onOnboarding) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const OnboardingScreen()),
      ),
      GoRoute(
        path: '/',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const HomeScreen()),
      ),
      GoRoute(
        path: '/search',
        pageBuilder: (context, state) {
          final extra = state.extra;
          return appPage(
            state: state,
            child: SearchScreen(
              initialFrom: extra is PlaceSelection ? extra : null,
              initialToStationId: state.uri.queryParameters['to'],
            ),
          );
        },
      ),
      GoRoute(
        path: '/map',
        pageBuilder: (context, state) {
          final extra = state.extra;
          final meetingPoint = extra is MeetingPointMapData ? extra : null;
          return appPage(
            state: state,
            child: MapScreen(
              selectLocation: state.uri.queryParameters['pick'] == 'true',
              focusStationId:
                  state.uri.queryParameters['station'] ??
                  meetingPoint?.suggestion.station.id,
              meetingPoint: meetingPoint,
            ),
          );
        },
      ),
      GoRoute(
        path: '/meeting-point',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const MeetingPointScreen()),
      ),
      GoRoute(
        path: '/feedback',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const FeedbackScreen()),
      ),
      GoRoute(
        path: '/nearby',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const NearbyStationsScreen()),
      ),
      GoRoute(
        path: '/saved',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const SavedItemsScreen()),
      ),
      GoRoute(
        path: '/results',
        pageBuilder: (context, state) {
          final params = state.uri.queryParameters;
          return appPage(
            state: state,
            child: ResultsScreen(
              query: TripQuery(
                fromId: params['from'] ?? '',
                toId: params['to'] ?? '',
                departMinuteOfDay: int.tryParse(params['at'] ?? ''),
              ),
              safeMode: params['safe'] == 'true',
            ),
          );
        },
      ),
      GoRoute(
        path: '/trip/:id',
        pageBuilder: (context, state) {
          final params = state.uri.queryParameters;
          final extra = state.extra;
          return appPage(
            state: state,
            child: TripDetailScreen(
              tripId: state.pathParameters['id']!,
              fromId: params['from'],
              toId: params['to'],
              fromName: params['fromName'],
              toName: params['toName'],
              savedRoute: extra is SavedRoute ? extra : null,
            ),
          );
        },
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const SettingsScreen()),
      ),
      GoRoute(
        path: '/impact',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const GreenImpactScreen()),
      ),
      GoRoute(
        path: '/fake-call',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const FakeCallScreen()),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
