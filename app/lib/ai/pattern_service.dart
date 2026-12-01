import 'package:shared_preferences/shared_preferences.dart';

import 'calendar.dart';
import 'pattern.dart';

class PatternService {
  const PatternService(this._preferences);

  final SharedPreferences _preferences;

  bool get optIn => _preferences.getBool(PatternCore.optInKey) ?? false;

  Future<void> setOptIn(bool enabled) =>
      _preferences.setBool(PatternCore.optInKey, enabled);

  List<PatternEntry> load({required DateTime now}) => PatternCore.expire(
    PatternCore.parseJson(_preferences.getString(PatternCore.storageKey)),
    now,
  );

  Future<void> record({
    required String fromStationId,
    required String toStationId,
    required HourSlot slot,
    required DateTime now,
  }) async {
    if (!optIn) return;
    final entries = PatternCore.record(
      entries: load(now: now),
      fromStationId: fromStationId,
      toStationId: toStationId,
      slot: slot,
      now: now,
    );
    await _preferences.setString(
      PatternCore.storageKey,
      PatternCore.exportJson(entries),
    );
  }

  bool isFrequent({
    required String fromStationId,
    required String toStationId,
    required HourSlot slot,
    required DateTime now,
  }) =>
      optIn &&
      PatternCore.isFrequent(
        load(now: now),
        fromStationId: fromStationId,
        toStationId: toStationId,
        slot: slot,
        now: now,
      );

  Future<void> clearAll() async {
    await _preferences.remove(PatternCore.storageKey);
  }

  String exportJson({required DateTime now}) =>
      PatternCore.exportJson(load(now: now));
}
