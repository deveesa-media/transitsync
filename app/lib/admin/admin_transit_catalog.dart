import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _finalTransitAsset = 'assets/data/egypt_transit_FINAL.json';
const adminTransportModes = [
  'train',
  'metro',
  'monorail',
  'lrt',
  'brt',
  'tram',
];
const adminCities = [
  'Minya',
  'Cairo',
  'Giza',
  'Alexandria',
  'Assiut',
  'Sohag',
  'Qena',
  'Luxor',
  'Aswan',
  'Beni Suef',
  'Faiyum',
];
const adminSources = [
  'OpenStreetMap',
  'enr.gov.eg',
  'Wikipedia',
  'Station Window',
];

class AdminTransitStation {
  const AdminTransitStation({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.mode,
    required this.city,
    this.lat,
    this.lng,
    this.source,
    this.sourceRef,
    this.verified = false,
    this.lastUpdated,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String mode;
  final String city;
  final double? lat;
  final double? lng;
  final String? source;
  final String? sourceRef;
  final bool verified;
  final String? lastUpdated;
}

class AdminTransitMetrics {
  const AdminTransitMetrics({
    required this.stationCount,
    required this.trainPairCount,
    required this.verifiedFareCount,
    required this.verifiedCoordinateCount,
    required this.coordinateTarget,
    required this.todoManualCount,
  });

  final int stationCount;
  final int trainPairCount;
  final int verifiedFareCount;
  final int verifiedCoordinateCount;
  final int coordinateTarget;
  final int todoManualCount;
}

class AdminTransitCatalog {
  const AdminTransitCatalog({
    required this.metrics,
    required this.stations,
    required this.missingCoordinates,
  });

  final AdminTransitMetrics metrics;
  final List<AdminTransitStation> stations;
  final List<AdminTransitStation> missingCoordinates;

  factory AdminTransitCatalog.fromJson(Map<String, dynamic> json) {
    final metadata = json['metadata'];
    final stationRecords = json['stations'];
    final trips = json['trips'];
    if (metadata is! Map<String, dynamic> ||
        stationRecords is! List ||
        trips is! List) {
      throw const FormatException('FINAL is missing station or trip data.');
    }
    final stations = stationRecords
        .whereType<Map<String, dynamic>>()
        .map(_stationFromFinalJson)
        .toList(growable: false);
    final missing = stations.where((station) => station.lat == null).toList();
    final verifiedFareCount = trips.where((trip) {
      if (trip is! Map<String, dynamic> || trip['fares'] is! List) return false;
      return (trip['fares'] as List).any(
        (fare) =>
            fare is Map<String, dynamic> &&
            fare['price'] is num &&
            (fare['price'] as num) > 0,
      );
    }).length;
    final verifiedCoordinateCount = stations
        .where((station) => station.lat != null && station.lng != null)
        .length;
    return AdminTransitCatalog(
      metrics: AdminTransitMetrics(
        stationCount: stationRecords.length,
        trainPairCount: trips.length,
        verifiedFareCount: verifiedFareCount,
        verifiedCoordinateCount: verifiedCoordinateCount,
        coordinateTarget: stationRecords.length,
        todoManualCount: missing.length,
      ),
      stations: stations,
      missingCoordinates: missing,
    );
  }

  static Future<AdminTransitCatalog> load() async {
    final source = await rootBundle.loadString(_finalTransitAsset);
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('FINAL must be a JSON object.');
    }
    return AdminTransitCatalog.fromJson(decoded);
  }
}

AdminTransitStation _stationFromFinalJson(Map<String, dynamic> record) {
  final id = record['id'];
  final name = record['name'];
  final lat = record['lat'];
  final lng = record['lng'];
  if (id is! String ||
      name is! String ||
      name.trim().isEmpty ||
      (lat != null && lat is! num) ||
      (lng != null && lng is! num)) {
    throw const FormatException('FINAL contains an invalid station.');
  }
  return AdminTransitStation(
    id: id,
    nameAr: name,
    nameEn: record['name_en'] as String? ?? '',
    mode: 'train',
    city: record['city'] as String? ?? '',
    lat: (lat as num?)?.toDouble(),
    lng: (lng as num?)?.toDouble(),
    source: record['source'] as String? ?? 'stations.json',
    sourceRef: record['source_ref'] as String?,
    verified: record['verified'] == true || (lat != null && lng != null),
    lastUpdated: (record['lastUpdated'] ?? record['last_updated']) as String?,
  );
}

final adminTransitCatalogProvider = FutureProvider<AdminTransitCatalog>(
  (ref) => AdminTransitCatalog.load(),
);
