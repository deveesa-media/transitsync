import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/providers/settings_provider.dart';
import '../data/real_stations.dart';

const _stationsStorageKey = 'admin.cairo_metro_stations.v1';

final adminStationsProvider =
    AsyncNotifierProvider<AdminStationsNotifier, List<RealMetroStation>>(
      AdminStationsNotifier.new,
    );

class AdminStationsNotifier extends AsyncNotifier<List<RealMetroStation>> {
  SharedPreferences get _preferences => ref.read(sharedPreferencesProvider);

  @override
  Future<List<RealMetroStation>> build() async {
    final preferences = ref.watch(sharedPreferencesProvider);
    final savedStations = preferences.getStringList(_stationsStorageKey);
    if (savedStations == null) {
      return List<RealMetroStation>.unmodifiable(realCairoMetroStations);
    }

    return List<RealMetroStation>.unmodifiable(
      savedStations.map((value) {
        final decoded = jsonDecode(value);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Invalid saved Cairo Metro station');
        }
        return RealMetroStation.fromJson(decoded);
      }),
    );
  }

  Future<void> add({required String name, required String lineId}) async {
    final stationName = _validatedName(name);
    _validateLine(lineId);
    final current = state.requireValue;
    final station = RealMetroStation(
      id: 'admin-${DateTime.now().microsecondsSinceEpoch}',
      name: stationName,
      lineId: lineId,
    );
    await _save([...current, station]);
  }

  Future<void> updateStation(
    String id, {
    required String name,
    required String lineId,
  }) async {
    final stationName = _validatedName(name);
    _validateLine(lineId);
    final current = state.requireValue;
    final index = current.indexWhere((station) => station.id == id);
    if (index < 0) throw StateError('Station not found: $id');

    final updated = [...current];
    updated[index] = updated[index].copyWith(name: stationName, lineId: lineId);
    await _save(updated);
  }

  Future<void> delete(String id) async {
    final current = state.requireValue;
    final updated = current.where((station) => station.id != id).toList();
    if (updated.length == current.length) {
      throw StateError('Station not found: $id');
    }
    await _save(updated);
  }

  String _validatedName(String value) {
    final name = value.trim();
    if (name.isEmpty) throw ArgumentError.value(value, 'name');
    return name;
  }

  void _validateLine(String lineId) {
    if (!realMetroLines.any((line) => line.id == lineId)) {
      throw ArgumentError.value(lineId, 'lineId');
    }
  }

  Future<void> _save(List<RealMetroStation> stations) async {
    final saved = await _preferences.setStringList(
      _stationsStorageKey,
      stations.map((station) => jsonEncode(station.toJson())).toList(),
    );
    if (!saved) throw StateError('Could not save Cairo Metro stations');
    state = AsyncData(List<RealMetroStation>.unmodifiable(stations));
  }
}
