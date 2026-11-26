import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

@immutable
class CarbonImpactEntry {
  const CarbonImpactEntry({
    required this.tripId,
    required this.netSavingsKgCo2e,
    required this.recordedAt,
  });

  factory CarbonImpactEntry.fromJson(Map<String, dynamic> json) {
    final tripId = json['tripId'];
    final amount = json['netSavingsKgCo2e'];
    final recordedAt = json['recordedAt'];
    if (tripId is! String ||
        tripId.isEmpty ||
        amount is! num ||
        recordedAt is! String) {
      throw const FormatException('Invalid local carbon impact entry');
    }
    final parsedDate = DateTime.tryParse(recordedAt);
    if (parsedDate == null || !amount.toDouble().isFinite) {
      throw const FormatException('Invalid local carbon impact entry');
    }
    return CarbonImpactEntry(
      tripId: tripId,
      netSavingsKgCo2e: amount.toDouble(),
      recordedAt: parsedDate,
    );
  }

  final String tripId;
  final double netSavingsKgCo2e;
  final DateTime recordedAt;

  Map<String, Object> toJson() => {
    'tripId': tripId,
    'netSavingsKgCo2e': netSavingsKgCo2e,
    'recordedAt': recordedAt.toUtc().toIso8601String(),
  };
}

class CarbonImpactService {
  const CarbonImpactService(this._preferences);

  static const storageKey = 'transitsync.carbon_impact.v1';

  final SharedPreferences _preferences;

  List<CarbonImpactEntry> load() {
    final raw = _preferences.getString(storageKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Invalid local carbon impact list');
    }
    return decoded.map((entry) {
      if (entry is! Map) {
        throw const FormatException('Invalid local carbon impact entry');
      }
      return CarbonImpactEntry.fromJson(Map<String, dynamic>.from(entry));
    }).toList();
  }

  Future<bool> recordOnce({
    required String tripId,
    required double netSavingsKgCo2e,
  }) async {
    if (tripId.trim().isEmpty || !netSavingsKgCo2e.isFinite) {
      throw ArgumentError('A trip ID and finite carbon estimate are required');
    }
    final entries = load().toList();
    if (entries.any((entry) => entry.tripId == tripId)) return false;
    entries.add(
      CarbonImpactEntry(
        tripId: tripId,
        netSavingsKgCo2e: netSavingsKgCo2e,
        recordedAt: DateTime.now().toUtc(),
      ),
    );
    final saved = await _preferences.setString(
      storageKey,
      jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    );
    if (!saved) throw StateError('Could not save local carbon impact');
    return true;
  }

  double totalKgCo2e() =>
      load().fold(0, (total, entry) => total + entry.netSavingsKgCo2e);
}
