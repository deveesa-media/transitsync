import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers/settings_provider.dart';
import '../core/models/trip.dart';
import '../core/models/map_journey.dart';
import '../core/models/local_transit_data.dart' hide SavedPlace;
import '../core/motion/app_page.dart';
import '../core/services/meeting_point_service.dart';
import 'widgets/place_picker_sheet.dart';
import 'screens/home_screen.dart';
import 'screens/green_impact_screen.dart';
import 'screens/my_impact_screen.dart';
import 'screens/fake_call_screen.dart';
import 'screens/feedback_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/map_screen.dart';
import 'screens/meeting_point_screen.dart';
import 'screens/nearby_stations_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/results_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/saved_items_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/trip_detail_screen.dart';
import 'screens/urban_transit_screen.dart';
import 'screens/my_places_screen.dart';
import 'screens/notification_settings_screen.dart';
import 'screens/add_place_screen.dart';
import 'screens/map_picker_screen.dart';
import 'screens/ai_chat_screen.dart';
import 'screens/station_details_screen.dart';
import '../models/saved_place.dart';
import 'widgets/passenger_navigation_shell.dart';

final passengerRouterProvider = Provider<GoRouter>((ref) {
  final routerRefresh = _RouterRefreshListenable();
  ref.listen(settingsProvider, (previous, next) {
    routerRefresh.refresh();
  });
  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: routerRefresh,
    redirect: (context, state) {
      final onboardingDone = ref.read(settingsProvider).onboardingDone;
      final isOnboarding = state.matchedLocation == '/onboarding';
      if (!onboardingDone && !isOnboarding) return '/onboarding';
      if (onboardingDone && isOnboarding) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/home', redirect: (context, state) => '/'),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const OnboardingScreen()),
      ),
      GoRoute(
        path: '/fake-call',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const FakeCallScreen()),
      ),
      GoRoute(
        path: '/my-places',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const MyPlacesScreen()),
      ),
      GoRoute(
        path: '/my-places/add',
        pageBuilder: (context, state) => appPage(
          state: state,
          child: AddPlaceScreen(
            place: state.extra is SavedPlace ? state.extra as SavedPlace : null,
          ),
        ),
      ),
      GoRoute(
        path: '/map-picker',
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return appPage(
            state: state,
            child: MapPickerScreen(
              initialLat: extra?['lat'] as double?,
              initialLng: extra?['lng'] as double?,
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
        path: '/my-impact',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const MyImpactScreen()),
      ),
      GoRoute(
        path: '/ai-chat',
        pageBuilder: (context, state) => aiChatPage(state: state),
      ),
      GoRoute(
        path: '/saved',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const SavedScreen()),
      ),
      GoRoute(
        path: '/favorites',
        pageBuilder: (context, state) =>
            appPage(state: state, child: const FavoritesScreen()),
      ),
      GoRoute(
        path: '/station/:stationId',
        pageBuilder: (context, state) => appPage(
          state: state,
          child: StationDetailsScreen(
            stationId: state.pathParameters['stationId']!,
          ),
        ),
      ),
      StatefulShellRoute(
        builder: (context, state, navigationShell) =>
            PassengerNavigationShell(navigationShell: navigationShell),
        navigatorContainerBuilder: (context, navigationShell, children) =>
            PassengerBranchContainer(
              currentIndex: navigationShell.currentIndex,
              children: children,
            ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                pageBuilder: (context, state) =>
                    appPage(state: state, child: const HomeScreen()),
                routes: [
                  GoRoute(
                    path: 'nearby',
                    pageBuilder: (context, state) => appPage(
                      state: state,
                      child: const NearbyStationsScreen(),
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: '/urban-transit',
                pageBuilder: (context, state) =>
                    appPage(state: state, child: const UrbanTransitScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/map',
                pageBuilder: (context, state) {
                  final extra = state.extra;
                  final meetingPoint = extra is MeetingPointMapData
                      ? extra
                      : null;
                  final journey = extra is MapJourney ? extra : null;
                  return appPage(
                    state: state,
                    child: MapScreen(
                      selectLocation:
                          state.uri.queryParameters['pick'] == 'true',
                      gtfsMetroOnly:
                          state.uri.queryParameters['metroOnly'] == 'true',
                      focusStationId:
                          state.uri.queryParameters['station'] ??
                          meetingPoint?.suggestion.station.id,
                      meetingPoint: meetingPoint,
                      journey: journey,
                    ),
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                pageBuilder: (context, state) {
                  final extra = state.extra;
                  return appPage(
                    state: state,
                    child: SearchScreen(
                      initialFrom: extra is PlaceSelection ? extra : null,
                      initialToStationId: state.uri.queryParameters['to'],
                      initialSavedPlace: extra is SavedPlaceSearchSelection
                          ? extra
                          : null,
                    ),
                  );
                },
                routes: [
                  GoRoute(
                    path: 'results',
                    pageBuilder: (context, state) {
                      final params = state.uri.queryParameters;
                      return appPage(
                        state: state,
                        child: ResultsScreen(
                          query: TripQuery(
                            fromId: params['from'] ?? '',
                            toId: params['to'] ?? '',
                            departMinuteOfDay: int.tryParse(params['at'] ?? ''),
                            regionId: params['region'],
                          ),
                          trainMode: params['mode'] == 'train',
                          safeMode: params['safe'] == 'true',
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'trip/:id',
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
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                pageBuilder: (context, state) =>
                    appPage(state: state, child: const SettingsScreen()),
                routes: [
                  GoRoute(
                    path: 'meeting-point',
                    pageBuilder: (context, state) => appPage(
                      state: state,
                      child: const MeetingPointScreen(),
                    ),
                  ),
                  GoRoute(
                    path: 'feedback',
                    pageBuilder: (context, state) =>
                        appPage(state: state, child: const FeedbackScreen()),
                  ),
                  GoRoute(
                    path: 'notifications',
                    pageBuilder: (context, state) => appPage(
                      state: state,
                      child: const NotificationSettingsScreen(),
                    ),
                  ),
                  GoRoute(
                    path: 'saved',
                    pageBuilder: (context, state) =>
                        appPage(state: state, child: const SavedItemsScreen()),
                  ),
                  GoRoute(
                    path: 'impact',
                    pageBuilder: (context, state) =>
                        appPage(state: state, child: const GreenImpactScreen()),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    routerRefresh.dispose();
  });
  return router;
});

class _RouterRefreshListenable extends ChangeNotifier {
  void refresh() => notifyListeners();
}
