import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/backend_trip.dart';
import '../models/local_transit_data.dart';
import '../services/local_transit_services.dart';
import '../services/notification_service.dart';
import 'settings_provider.dart';

final placesServiceProvider = Provider<PlacesService>(
  (ref) => PlacesService(ref.watch(sharedPreferencesProvider)),
);
final savedRoutesServiceProvider = Provider<SavedRoutesService>(
  (ref) => SavedRoutesService(ref.watch(sharedPreferencesProvider)),
);
final favoritesServiceProvider = Provider<FavoritesService>(
  (ref) => FavoritesService(ref.watch(sharedPreferencesProvider)),
);
final recentTripsServiceProvider = Provider<RecentTripsService>(
  (ref) => RecentTripsService(ref.watch(sharedPreferencesProvider)),
);

class PlacesNotifier extends Notifier<List<SavedPlace>> {
  PlacesService get _service => ref.read(placesServiceProvider);

  @override
  List<SavedPlace> build() => _service.load();

  Future<void> upsert(SavedPlace place) async {
    await _service.upsert(place);
    state = _service.load();
  }

  Future<void> remove(String id) async {
    await _service.remove(id);
    state = _service.load();
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    await _service.reorder(oldIndex, newIndex);
    state = _service.load();
  }
}

final placesProvider = NotifierProvider<PlacesNotifier, List<SavedPlace>>(
  PlacesNotifier.new,
);

class SavedRoutesNotifier extends Notifier<List<SavedRoute>> {
  SavedRoutesService get _service => ref.read(savedRoutesServiceProvider);

  @override
  List<SavedRoute> build() => _service.load();

  Future<void> save(SavedRoute route) async {
    await _service.save(route);
    state = _service.load();
  }

  Future<void> remove(String id) async {
    await _service.remove(id);
    state = _service.load();
  }
}

final savedRoutesProvider =
    NotifierProvider<SavedRoutesNotifier, List<SavedRoute>>(
      SavedRoutesNotifier.new,
    );

class FavoritesState {
  const FavoritesState({
    this.stationIds = const {},
    this.lineIds = const {},
    this.trips = const [],
  });

  final Set<String> stationIds;
  final Set<String> lineIds;
  final List<BackendTrip> trips;
}

class FavoritesNotifier extends Notifier<FavoritesState> {
  FavoritesService get _service => ref.read(favoritesServiceProvider);

  @override
  FavoritesState build() => FavoritesState(
    stationIds: _service.loadStations(),
    lineIds: _service.loadLines(),
    trips: _service.loadTrips(),
  );

  Future<void> toggleStation(String id) async {
    state = FavoritesState(
      stationIds: await _service.toggleStation(id),
      lineIds: state.lineIds,
      trips: state.trips,
    );
  }

  Future<void> toggleLine(String id) async {
    state = FavoritesState(
      stationIds: state.stationIds,
      lineIds: await _service.toggleLine(id),
      trips: state.trips,
    );
  }

  Future<void> toggleTrip(BackendTrip trip) async {
    final trips = await _service.toggleTrip(trip);
    state = FavoritesState(
      stationIds: state.stationIds,
      lineIds: state.lineIds,
      trips: trips,
    );
    await NotificationService.syncTripReminders(
      preferences: ref.read(sharedPreferencesProvider),
      trips: trips,
    );
  }
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, FavoritesState>(
  FavoritesNotifier.new,
);

class RecentTripsNotifier extends Notifier<List<RecentTrip>> {
  RecentTripsService get _service => ref.read(recentTripsServiceProvider);

  @override
  List<RecentTrip> build() => _service.load();

  Future<void> add(RecentTrip trip) async {
    await _service.add(trip);
    state = _service.load();
  }

  Future<void> remove(String fromId, String toId) async {
    await _service.remove(fromId, toId);
    state = _service.load();
  }

  Future<void> clear() async {
    await _service.clear();
    state = _service.load();
  }
}

final recentTripsProvider =
    NotifierProvider<RecentTripsNotifier, List<RecentTrip>>(
      RecentTripsNotifier.new,
    );
