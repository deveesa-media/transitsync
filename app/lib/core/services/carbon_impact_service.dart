import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

@immutable
class CarbonImpactEntry {
  const CarbonImpactEntry({
    required this.tripId,
    required this.distanceKm,
    required this.durationMinutes,
    required this.ticketFareEgp,
    required this.alternativeFareEgp,
    required this.mode,
    required this.co2SavedKg,
    required this.recordedAt,
  });

  factory CarbonImpactEntry.fromJson(Map<String, dynamic> json) {
    final tripId = json['tripId'];
    final distanceKm = json['distanceKm'];
    final durationMinutes = json['durationMinutes'];
    final ticketFareEgp = json['ticketFareEgp'];
    final alternativeFareEgp = json['alternativeFareEgp'];
    final mode = json['mode'];
    final co2SavedKg = json['co2SavedKg'];
    final recordedAt = json['recordedAt'];
    if (tripId is! String ||
        tripId.isEmpty ||
        distanceKm is! num ||
        durationMinutes is! int ||
        ticketFareEgp is! num ||
        alternativeFareEgp is! num ||
        mode is! String ||
        mode.isEmpty ||
        (co2SavedKg != null && co2SavedKg is! num) ||
        recordedAt is! String) {
      throw const FormatException('Invalid completed green impact entry');
    }

    final parsedDate = DateTime.tryParse(recordedAt);
    final parsedDistance = distanceKm.toDouble();
    final parsedTicketFare = ticketFareEgp.toDouble();
    final parsedAlternativeFare = alternativeFareEgp.toDouble();
    final parsedCo2 = (co2SavedKg as num?)?.toDouble();
    if (parsedDate == null ||
        !parsedDistance.isFinite ||
        parsedDistance <= 0 ||
        durationMinutes <= 0 ||
        !parsedTicketFare.isFinite ||
        parsedTicketFare < 0 ||
        !parsedAlternativeFare.isFinite ||
        parsedAlternativeFare < 0 ||
        (parsedCo2 != null && !parsedCo2.isFinite)) {
      throw const FormatException('Invalid completed green impact entry');
    }
    return CarbonImpactEntry(
      tripId: tripId,
      distanceKm: parsedDistance,
      durationMinutes: durationMinutes,
      ticketFareEgp: parsedTicketFare,
      alternativeFareEgp: parsedAlternativeFare,
      mode: mode,
      co2SavedKg: parsedCo2,
      recordedAt: parsedDate,
    );
  }

  final String tripId;
  final double distanceKm;
  final int durationMinutes;
  final double ticketFareEgp;
  final double alternativeFareEgp;
  final String mode;
  final double? co2SavedKg;
  final DateTime recordedAt;

  double get moneySavedEgp => alternativeFareEgp - ticketFareEgp;

  Map<String, Object?> toJson() => {
    'tripId': tripId,
    'distanceKm': distanceKm,
    'durationMinutes': durationMinutes,
    'ticketFareEgp': ticketFareEgp,
    'alternativeFareEgp': alternativeFareEgp,
    'mode': mode,
    'co2SavedKg': co2SavedKg,
    'recordedAt': recordedAt.toUtc().toIso8601String(),
  };
}

@immutable
class GreenImpactSummary {
  const GreenImpactSummary({
    required this.journeyCount,
    required this.moneySavedEgp,
    required this.co2SavedKg,
    required this.distanceKm,
    required this.durationMinutes,
  });

  final int journeyCount;
  final double moneySavedEgp;
  final double? co2SavedKg;
  final double distanceKm;
  final int durationMinutes;

  bool get hasData => journeyCount > 0;
}

class CarbonImpactService {
  const CarbonImpactService(this._preferences);

  static const storageKey = 'transitsync.completed_green_journeys.v1';

  final SharedPreferences _preferences;

  List<CarbonImpactEntry> load() {
    final raw = _preferences.getString(storageKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Invalid completed green impact list');
    }
    return decoded.map((entry) {
      if (entry is! Map) {
        throw const FormatException('Invalid completed green impact entry');
      }
      return CarbonImpactEntry.fromJson(Map<String, dynamic>.from(entry));
    }).toList();
  }

  Future<bool> recordCompletedJourney({
    required String tripId,
    required double distanceKm,
    required int durationMinutes,
    required double ticketFareEgp,
    required double alternativeFareEgp,
    required String mode,
    required double? co2SavedKg,
  }) async {
    if (tripId.trim().isEmpty ||
        !distanceKm.isFinite ||
        distanceKm <= 0 ||
        durationMinutes <= 0 ||
        !ticketFareEgp.isFinite ||
        ticketFareEgp < 0 ||
        !alternativeFareEgp.isFinite ||
        alternativeFareEgp < 0 ||
        mode.trim().isEmpty ||
        (co2SavedKg != null && !co2SavedKg.isFinite)) {
      throw ArgumentError('Completed journey details are invalid');
    }
    final entries = load().toList();
    if (entries.any((entry) => entry.tripId == tripId)) return false;
    entries.add(
      CarbonImpactEntry(
        tripId: tripId,
        distanceKm: distanceKm,
        durationMinutes: durationMinutes,
        ticketFareEgp: ticketFareEgp,
        alternativeFareEgp: alternativeFareEgp,
        mode: mode,
        co2SavedKg: co2SavedKg,
        recordedAt: DateTime.now().toUtc(),
      ),
    );
    final saved = await _preferences.setString(
      storageKey,
      jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    );
    if (!saved) throw StateError('Could not save completed green impact');
    return true;
  }

  GreenImpactSummary summarize() {
    final entries = load();
    return GreenImpactSummary(
      journeyCount: entries.length,
      moneySavedEgp: entries.fold(
        0,
        (total, entry) => total + entry.moneySavedEgp,
      ),
      co2SavedKg: entries.every((entry) => entry.co2SavedKg != null)
          ? entries.fold<double>(0, (total, entry) => total + entry.co2SavedKg!)
          : null,
      distanceKm: entries.fold(0, (total, entry) => total + entry.distanceKm),
      durationMinutes: entries.fold(
        0,
        (total, entry) => total + entry.durationMinutes,
      ),
    );
  }
}
