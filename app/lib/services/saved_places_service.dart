import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/saved_place.dart';

enum SavedPlaceError {
  maximumReached,
  notFound,
  nameRequired,
  nameLength,
  selectOnMap,
  outsideEgypt,
}

class SavedPlaceException implements Exception {
  const SavedPlaceException(this.code);

  final SavedPlaceError code;

  @override
  String toString() => code.name;
}

class SavedPlacesService {
  SavedPlacesService({this._preferences});

  static const key = 'saved_places_v1';
  static const maxCustomPlaces = 10;

  final SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs =>
      _preferences == null
          ? SharedPreferences.getInstance()
          : Future.value(_preferences);

  Future<List<SavedPlace>> getAll() async {
    final prefs = await _prefs;
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      final seeded = [
        SavedPlace(
          id: 'home',
          name: 'Home',
          address: '',
          lat: 0,
          lng: 0,
          type: PlaceType.home,
          createdAt: DateTime.now(),
        ),
        SavedPlace(
          id: 'work',
          name: 'Work',
          address: '',
          lat: 0,
          lng: 0,
          type: PlaceType.work,
          createdAt: DateTime.now(),
        ),
      ];
      await _save(seeded);
      return seeded;
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => SavedPlace.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<SavedPlace>> getCustom() async =>
      (await getAll()).where((place) => place.type == PlaceType.custom).toList();

  Future<SavedPlace?> getById(String id) async {
    for (final place in await getAll()) {
      if (place.id == id) return place;
    }
    return null;
  }

  Future<SavedPlace> add(SavedPlace place) async {
    final places = await getAll();
    if (place.type == PlaceType.custom) {
      if (places.where((item) => item.type == PlaceType.custom).length >=
          maxCustomPlaces) {
        throw const SavedPlaceException(SavedPlaceError.maximumReached);
      }
    }
    _validate(place);
    places.add(place);
    await _save(places);
    return place;
  }

  Future<SavedPlace> update(SavedPlace place) async {
    _validate(place);
    final places = await getAll();
    final index = places.indexWhere((item) => item.id == place.id);
    if (index == -1) {
      throw const SavedPlaceException(SavedPlaceError.notFound);
    }
    places[index] = place;
    await _save(places);
    return place;
  }

  Future<void> delete(String id) async {
    final places = await getAll();
    final place = places.where((item) => item.id == id).firstOrNull;
    if (place == null || place.type != PlaceType.custom) return;
    places.removeWhere((item) => item.id == id);
    await _save(places);
  }

  void _validate(SavedPlace place) {
    final name = place.name.trim();
    if (name.isEmpty) {
      throw const SavedPlaceException(SavedPlaceError.nameRequired);
    }
    if (name.length < 2 || name.length > 20) {
      throw const SavedPlaceException(SavedPlaceError.nameLength);
    }
    if (place.type == PlaceType.custom && !place.hasLocation) {
      throw const SavedPlaceException(SavedPlaceError.selectOnMap);
    }
    if (place.hasLocation &&
        (place.lat < 22.0 ||
            place.lat > 31.7 ||
            place.lng < 24.5 ||
            place.lng > 36.9)) {
      throw const SavedPlaceException(SavedPlaceError.outsideEgypt);
    }
  }

  Future<void> _save(List<SavedPlace> places) async {
    final prefs = await _prefs;
    await prefs.setString(
      key,
      jsonEncode(places.map((place) => place.toJson()).toList()),
    );
  }
}
