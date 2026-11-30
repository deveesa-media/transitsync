import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/backend_trip.dart';
import '../models/local_transit_data.dart';

abstract class _JsonListService {
  const _JsonListService(this._preferences);

  final SharedPreferences _preferences;

  List<Map<String, Object?>> readJson(String key) {
    final raw = _preferences.getString(key);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw FormatException('Expected a list in local storage: $key');
    }
    return decoded.map((item) {
      if (item is! Map) {
        throw FormatException('Expected an object in local storage: $key');
      }
      return Map<String, Object?>.from(item);
    }).toList();
  }

  Future<void> writeJson(
    String key,
    Iterable<Map<String, Object>> values,
  ) async {
    final saved = await _preferences.setString(
      key,
      jsonEncode(values.toList()),
    );
    if (!saved) throw StateError('Could not save local data: $key');
  }
}

class PlacesService extends _JsonListService {
  const PlacesService(super.preferences);

  static const storageKey = 'transitsync.saved_places.v1';

  List<SavedPlace> load() =>
      readJson(storageKey).map(SavedPlace.fromJson).toList()
        ..sort((a, b) => a.position.compareTo(b.position));

  Future<void> upsert(SavedPlace place) async {
    final places = load();
    final index = places.indexWhere((item) => item.id == place.id);
    if (index == -1) {
      places.add(place);
    } else {
      places[index] = place;
    }
    await writeJson(storageKey, places.map((item) => item.toJson()));
  }

  Future<void> remove(String id) async {
    final places = load()..removeWhere((item) => item.id == id);
    await writeJson(storageKey, places.map((item) => item.toJson()));
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    final places = load();
    if (oldIndex < 0 ||
        oldIndex >= places.length ||
        newIndex < 0 ||
        newIndex >= places.length) {
      throw RangeError('Saved place position is out of range');
    }
    final place = places.removeAt(oldIndex);
    places.insert(newIndex, place);
    await writeJson(
      storageKey,
      places.indexed.map((entry) {
        final item = entry.$2;
        return SavedPlace(
          id: item.id,
          name: item.name,
          place: item.place,
          position: entry.$1,
        ).toJson();
      }),
    );
  }
}

class SavedRoutesService extends _JsonListService {
  const SavedRoutesService(super.preferences);

  static const storageKey = 'transitsync.saved_routes.v1';

  List<SavedRoute> load() =>
      readJson(storageKey).map(SavedRoute.fromJson).toList()
        ..sort((a, b) => b.savedAt.compareTo(a.savedAt));

  Future<void> save(SavedRoute route) async {
    final routes = load()..removeWhere((item) => item.id == route.id);
    routes.insert(0, route);
    await writeJson(storageKey, routes.map((item) => item.toJson()));
  }

  Future<void> remove(String id) async {
    final routes = load()..removeWhere((item) => item.id == id);
    await writeJson(storageKey, routes.map((item) => item.toJson()));
  }
}

class FavoritesService extends _JsonListService {
  const FavoritesService(super.preferences);

  static const storageKey = 'transitsync.favorites.v1';
  static const tripsStorageKey = '$storageKey.trips';

  Set<String> loadStations() => _loadSet('stations');
  Set<String> loadLines() => _loadSet('lines');
  List<BackendTrip> loadTrips() =>
      readJson(tripsStorageKey).map(BackendTrip.fromJson).toList();

  Future<Set<String>> toggleStation(String id) => _toggle('stations', id);

  Future<Set<String>> toggleLine(String id) => _toggle('lines', id);

  Future<List<BackendTrip>> toggleTrip(BackendTrip trip) async {
    final trips = loadTrips();
    final index = trips.indexWhere(
      (saved) => saved.favoriteId == trip.favoriteId,
    );
    if (index == -1) {
      trips.insert(0, trip);
    } else {
      trips.removeAt(index);
    }
    await writeJson(tripsStorageKey, trips.map((saved) => saved.toJson()));
    return loadTrips();
  }

  Set<String> _loadSet(String type) {
    final raw = _preferences.getString('$storageKey.$type');
    if (raw == null) return <String>{};
    final decoded = jsonDecode(raw);
    if (decoded is! List || decoded.any((item) => item is! String)) {
      throw FormatException('Invalid local favorites: $type');
    }
    return decoded.cast<String>().toSet();
  }

  Future<Set<String>> _toggle(String type, String id) async {
    final values = _loadSet(type);
    if (!values.add(id)) values.remove(id);
    final saved = await _preferences.setString(
      '$storageKey.$type',
      jsonEncode(values.toList()..sort()),
    );
    if (!saved) throw StateError('Could not save local favorites: $type');
    return values;
  }
}

class RecentTripsService extends _JsonListService {
  const RecentTripsService(super.preferences);

  static const storageKey = 'transitsync.recent_trips.v1';
  static const maxTrips = 20;

  List<RecentTrip> load() =>
      readJson(storageKey).map(RecentTrip.fromJson).toList()
        ..sort((a, b) => b.usedAt.compareTo(a.usedAt));

  Future<void> add(RecentTrip trip) async {
    final trips = load()
      ..removeWhere(
        (item) => item.fromId == trip.fromId && item.toId == trip.toId,
      );
    trips.insert(0, trip);
    await writeJson(
      storageKey,
      trips.take(maxTrips).map((item) => item.toJson()),
    );
  }

  Future<void> remove(String fromId, String toId) async {
    final trips = load()
      ..removeWhere((item) => item.fromId == fromId && item.toId == toId);
    await writeJson(storageKey, trips.map((item) => item.toJson()));
  }

  Future<void> clear() async => writeJson(storageKey, const []);
}
