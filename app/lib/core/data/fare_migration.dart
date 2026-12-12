import 'egypt_governorates.dart';
import '../models/governorate.dart';
import '../services/api_service.dart';

class FareMigrationPlan {
  const FareMigrationPlan({
    required this.documents,
    required this.skippedTrips,
  });

  final Map<String, Map<String, Object?>> documents;
  final List<String> skippedTrips;
}

class MigrationData {
  const MigrationData({
    required this.stations,
    required this.prices,
    required this.skippedTrips,
  });

  final Map<String, Map<String, Object?>> stations;
  final Map<String, Map<String, Object?>> prices;
  final List<String> skippedTrips;
}

double _safePrice(double price, String mode) {
  if (price <= 1000) return price;
  final scaled = price / 100;
  if (scaled > 0 && scaled <= 1000) return scaled;
  return switch (mode) {
    'metro' => 20,
    'monorail' => 30,
    'brt' => 25,
    'light_rail' => 35,
    _ => 100,
  };
}

String? _stringValue(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

MigrationData buildMigrationData(
  FinalTransitDataset source, {
  DateTime? timestamp,
}) {
  final now = (timestamp ?? DateTime.now()).toUtc();
  final dataset = transitDatasetFromFinal(source);
  final stations = <String, Map<String, Object?>>{};
  final stationPairs = <String>{};

  for (var index = 0; index < dataset.stations.length; index++) {
    final station = dataset.stations[index];
    final governorate = _governorateFor(station.governorate);
    if (governorate == null) {
      throw FormatException('Station "${station.nameAr}" has no governorate.');
    }
    final uniqueKey =
        '${station.nameAr.trim().toLowerCase()}|${governorate.id}';
    if (!stationPairs.add(uniqueKey)) {
      throw FormatException('Duplicate source station pair "$uniqueKey".');
    }
    final order = station.order > 0 ? station.order : index + 1;
    final types = station.types
        .map((type) => type.json)
        .toList(growable: false);
    stations[station.id] = {
      'id': station.id,
      'name': station.nameAr,
      'name_ar': station.nameAr,
      'name_en': station.nameEn,
      'city': station.city.isEmpty ? governorate.name.of('en') : station.city,
      'governorate': governorate.name.of('en'),
      'governorate_id': governorate.id,
      'region': station.region ?? governorate.name.of('en'),
      'country': station.country,
      'lat': station.hasCoordinates ? station.lat : null,
      'lng': station.hasCoordinates ? station.lng : null,
      'types': types,
      'transportType': types.firstOrNull ?? 'train',
      'source': station.source.json,
      'source_ref': station.sourceRef,
      'metro_lines': station.metroLines,
      'lineId': station.lineId,
      'lineIds': station.lineIds,
      'order': order,
      'StationOrder': order,
      'isActive': station.isActive,
      'updatedAt': now,
      'last_updated': now.toIso8601String(),
    };
  }

  final fares = buildFareMigrationPlan(source, timestamp: now);
  return MigrationData(
    stations: Map.unmodifiable(stations),
    prices: fares.documents,
    skippedTrips: fares.skippedTrips,
  );
}

FareMigrationPlan buildFareMigrationPlan(
  FinalTransitDataset source, {
  DateTime? timestamp,
}) {
  final now = (timestamp ?? DateTime.now()).toUtc();
  final dataset = transitDatasetFromFinal(source);
  final documents = <String, Map<String, Object?>>{};
  final skippedTrips = <String>[];

  for (var index = 0; index < source.trips.length; index++) {
    final trip = source.trips[index];
    final route = index < dataset.routes.length ? dataset.routes[index] : null;
    final from = route == null ? null : dataset.station(route.fromStationId);
    final to = route == null ? null : dataset.station(route.toStationId);
    final mode = _migrationMode(trip);
    final fareOptions = trip['fares'];
    final positiveFares = fareOptions is List
        ? fareOptions
              .whereType<Map<String, dynamic>>()
              .where((fare) {
                final price = fare['price'];
                return price is num && price.isFinite && price > 0;
              })
              .toList(growable: false)
        : const <Map<String, dynamic>>[];

    if (route == null ||
        from == null ||
        to == null ||
        mode == null ||
        positiveFares.isEmpty) {
      skippedTrips.add(
        'Trip ${index + 1} (${trip['from']} -> ${trip['to']}): '
        '${_skipReason(route, from, to, mode, positiveFares)}',
      );
      continue;
    }

    final fromGovernorate = _governorateFor(from.governorate);
    final toGovernorate = _governorateFor(to.governorate);
    if (fromGovernorate == null || toGovernorate == null) {
      skippedTrips.add(
        'Trip ${index + 1} (${trip['from']} -> ${trip['to']}): '
        'missing governorate mapping',
      );
      continue;
    }

    final validFares = positiveFares
        .map((fare) {
          final normalized = Map<String, dynamic>.from(fare);
          normalized['price'] = _safePrice(
            (fare['price'] as num).toDouble(),
            mode,
          );
          return normalized;
        })
        .toList(growable: false);
    validFares.sort(
      (first, second) =>
          (first['price'] as num).compareTo(second['price'] as num),
    );
    final selectedFare = validFares.first;
    final price = (selectedFare['price'] as num).toDouble();
    documents[route.id] = {
      'from_station': from.nameAr,
      'to_station': to.nameAr,
      'from_governorate': fromGovernorate.name.of('en'),
      'to_governorate': toGovernorate.name.of('en'),
      'from_governorate_id': fromGovernorate.id,
      'to_governorate_id': toGovernorate.id,
      'from_name_ar': from.nameAr,
      'to_name_ar': to.nameAr,
      'mode': mode,
      'grade': _stringValue(selectedFare['class']) ?? 'Standard',
      'price': price,
      'previous_price': null,
      'fare_date': now,
      'source_url': 'https://enr.gov.eg',
      'updated_at': now,
      'lastUpdated': now,
      'is_deleted': false,
      'source_fares': validFares,
      'source': 'egypt_transit_FINAL.json',
      'source_ref': trip['source_ref'],
      'departure': trip['departure'],
      'arrival': trip['arrival'],
      'updated_by': 'source-data-migration',
    };
  }

  return FareMigrationPlan(
    documents: Map.unmodifiable(documents),
    skippedTrips: List.unmodifiable(skippedTrips),
  );
}

String? _migrationMode(Map<String, dynamic> trip) {
  final raw = trip['mode'] ?? trip['transportType'] ?? trip['transport_type'];
  final mode = raw is String ? raw.trim().toLowerCase() : '';
  if (mode.isEmpty &&
      trip['source'] == 'manual_enr' &&
      trip['trainNumber'] != null) {
    return 'train';
  }
  return switch (mode) {
    'train' => 'train',
    'metro' => 'metro',
    'monorail' => 'monorail',
    'brt' || 'bus_brt' => 'brt',
    'light_rail' || 'lrt' || 'monorail_lrt' => 'light_rail',
    'bus' => 'metro',
    _ => null,
  };
}

String _skipReason(
  Object? route,
  Object? from,
  Object? to,
  String? mode,
  List<Map<String, dynamic>> fares,
) {
  if (route == null || from == null || to == null) {
    return 'station or route not resolved';
  }
  if (mode == null) return 'unsupported or missing transport mode';
  if (fares.isEmpty) return 'no positive source fare';
  return 'invalid trip data';
}

Governorate? _governorateFor(String name) {
  final normalized = name.trim().toLowerCase();
  for (final governorate in egyptGovernorates) {
    if (governorate.id == normalized ||
        governorate.name.of('en').toLowerCase() == normalized ||
        governorate.name.of('ar').toLowerCase() == normalized) {
      return governorate;
    }
  }
  return null;
}
