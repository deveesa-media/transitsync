import 'package:cloud_firestore/cloud_firestore.dart';

const _egyptTransitSeedChunkSize = 300;
const _egyptTransitModes = {'train', 'metro', 'monorail', 'lrt', 'brt'};
const estimatedScheduleTemplates = <String, String>{
  'train': 'قطار كل ساعة تقريباً (تقديري، غير حي)',
  'metro': 'كل 4 دقائق تقريباً من 05:00 إلى 01:00 (تقديري، غير حي)',
};

class EgyptTransitSeed {
  const EgyptTransitSeed({
    required this.governorates,
    required this.stations,
    required this.routes,
    required this.trips,
  });

  factory EgyptTransitSeed.fromJson(Map<String, dynamic> json) {
    final governorates = _records(json['governorates'], 'governorates');
    final stations = _records(json['stations'], 'stations');
    final trips = _records(json['trips'], 'trips');
    final routesValue = json['routes'];
    if (routesValue is! Map<String, dynamic>) {
      throw const FormatException('routes must be an object grouped by mode.');
    }

    final routes = <String, List<Map<String, dynamic>>>{};
    for (final mode in _egyptTransitModes) {
      routes[mode] = _records(routesValue[mode], 'routes.$mode');
    }
    if (routesValue.keys.toSet().difference(_egyptTransitModes).isNotEmpty) {
      throw const FormatException('routes contains an unsupported mode.');
    }
    if (governorates.length != 27) {
      throw FormatException(
        'Expected 27 governorates; found ${governorates.length}.',
      );
    }

    _requireUniqueIds(governorates, 'governorates');
    _requireUniqueIds(stations, 'stations');
    _requireUniqueIds(trips, 'trips');
    for (final entry in routes.entries) {
      _requireUniqueIds(entry.value, 'routes.${entry.key}');
    }

    final governorateIds = governorates
        .map((governorate) => governorate['id'])
        .toSet();
    for (final station in stations) {
      final stationId = _requiredString(station, 'id', 'station');
      _validateStation(station, stationId, governorateIds);
    }
    for (final entry in routes.entries) {
      for (final route in entry.value) {
        _validateRoute(route, entry.key);
      }
    }

    final meta = json['meta'];
    if (meta is! Map<String, dynamic> ||
        meta['counts'] is! Map<String, dynamic> ||
        meta['sources'] is! List) {
      throw const FormatException('meta counts and sources are required.');
    }
    final hasOsmAttribution = (meta['sources'] as List).any(
      (source) =>
          source is Map<String, dynamic> &&
          source['id'] == 'osm' &&
          source['url'] == 'https://www.openstreetmap.org/copyright' &&
          source['license'] is String &&
          (source['license'] as String).contains('ODbL'),
    );
    if (!hasOsmAttribution ||
        meta['attribution'] is! String ||
        !(meta['attribution'] as String).contains(
          'OpenStreetMap contributors',
        )) {
      throw const FormatException('OSM attribution metadata is missing.');
    }
    final scheduleTemplates = meta['estimated_schedule_templates'];
    if (scheduleTemplates is! Map<String, dynamic> ||
        scheduleTemplates.length != estimatedScheduleTemplates.length ||
        estimatedScheduleTemplates.entries.any(
          (entry) => scheduleTemplates[entry.key] != entry.value,
        )) {
      throw const FormatException(
        'Estimated schedule templates are missing or inconsistent.',
      );
    }
    final counts = meta['counts'] as Map<String, dynamic>;
    if (counts['governorates'] != governorates.length ||
        counts['stations'] != stations.length ||
        counts['routes'] !=
            routes.values.fold<int>(
              0,
              (total, records) => total + records.length,
            ) ||
        counts['trips'] != trips.length) {
      throw const FormatException('meta.counts does not match the seed data.');
    }

    return EgyptTransitSeed(
      governorates: governorates,
      stations: stations,
      routes: routes,
      trips: trips,
    );
  }

  final List<Map<String, dynamic>> governorates;
  final List<Map<String, dynamic>> stations;
  final Map<String, List<Map<String, dynamic>>> routes;
  final List<Map<String, dynamic>> trips;

  List<Map<String, dynamic>> get stationsNeedingReview => stations
      .where(
        (station) =>
            station['needs_review'] == true ||
            !hasValidTransitCoordinates(station),
      )
      .toList(growable: false);

  List<Map<String, dynamic>> get stationsWithCoordinates =>
      stations.where(hasValidTransitCoordinates).toList(growable: false);
}

bool hasValidTransitCoordinates(Map<String, dynamic> station) {
  final latitude = station['lat'];
  final longitude = station['lng'];
  return latitude is num &&
      longitude is num &&
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;
}

class EgyptTransitSeedSyncResult {
  const EgyptTransitSeedSyncResult({
    required this.added,
    required this.skipped,
  });

  final Map<String, int> added;
  final Map<String, int> skipped;

  int get totalAdded =>
      added.values.fold<int>(0, (total, value) => total + value);
  int get totalSkipped =>
      skipped.values.fold<int>(0, (total, value) => total + value);
}

Future<EgyptTransitSeedSyncResult> seedEgyptTransitData(
  FirebaseFirestore firestore,
  EgyptTransitSeed seed,
) async {
  final governorateById = {
    for (final governorate in seed.governorates)
      governorate['id'] as String: governorate,
  };
  final added = <String, int>{};
  final skipped = <String, int>{};

  final governorateDocuments = seed.governorates
      .map(
        (record) => _SeedDocument(record['id'] as String, _copyRecord(record)),
      )
      .toList(growable: false);
  final governorateResult = await _addMissing(
    firestore,
    'governorates',
    governorateDocuments,
  );
  added['governorates'] = governorateResult.$1;
  skipped['governorates'] = governorateResult.$2;

  final stationDocuments = <_SeedDocument>[];
  for (var index = 0; index < seed.stations.length; index++) {
    final station = seed.stations[index];
    final id = station['id'] as String;
    final governorateId = station['governorate_id'];
    final governorate = governorateId is String
        ? governorateById[governorateId]
        : null;
    final modes = (station['transport_types'] as List<dynamic>)
        .cast<String>()
        .toList(growable: false);
    final nameAr = station['name_ar'] as String?;
    final nameEn = station['name_en'] as String?;
    final record = _copyRecord(station)
      ..addAll({
        'name': nameAr ?? nameEn ?? '',
        'lineId': 'osm-unassigned',
        'lineIds': const <String>[],
        'order': index + 1,
        'order_scope': 'catalogue',
        'isActive': true,
        'is_hidden': nameAr == null && nameEn == null,
        'governorate': governorate?['name_ar'] ?? governorate?['name_en'] ?? '',
        'country': 'EG',
        'types': modes,
        'transportType': modes.first,
        'transportTypes': modes,
        'coord_pending': station['lat'] == null || station['lng'] == null,
        'source': 'osm',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    stationDocuments.add(_SeedDocument(id, record));
  }
  final stationResult = await _addMissing(
    firestore,
    'stations',
    stationDocuments,
  );
  added['stations'] = stationResult.$1;
  skipped['stations'] = stationResult.$2;

  final routeDocuments = <_SeedDocument>[];
  for (final entry in seed.routes.entries) {
    for (final route in entry.value) {
      final id = route['id'] as String;
      final record = _copyRecord(route)
        ..remove('stop_names')
        ..addAll({
          'from_station_id': null,
          'to_station_id': null,
          'company': '',
          'source': 'osm',
          'needs_review': true,
        });
      routeDocuments.add(_SeedDocument(id, record));
    }
  }
  final routeResult = await _addMissing(firestore, 'routes', routeDocuments);
  added['routes'] = routeResult.$1;
  skipped['routes'] = routeResult.$2;

  final tripDocuments = seed.trips
      .map(
        (record) => _SeedDocument(record['id'] as String, _copyRecord(record)),
      )
      .toList(growable: false);
  final tripResult = await _addMissing(firestore, 'trips', tripDocuments);
  added['trips'] = tripResult.$1;
  skipped['trips'] = tripResult.$2;

  return EgyptTransitSeedSyncResult(added: added, skipped: skipped);
}

Future<(int, int)> _addMissing(
  FirebaseFirestore firestore,
  String collectionName,
  List<_SeedDocument> documents,
) async {
  final collection = firestore.collection(collectionName);
  var added = 0;
  var skipped = 0;
  for (
    var start = 0;
    start < documents.length;
    start += _egyptTransitSeedChunkSize
  ) {
    final chunk = documents
        .skip(start)
        .take(_egyptTransitSeedChunkSize)
        .toList(growable: false);
    final result = await firestore.runTransaction<(int, int)>((
      transaction,
    ) async {
      final references = chunk
          .map((document) => collection.doc(document.id))
          .toList(growable: false);
      final snapshots = await Future.wait(
        references.map((reference) => transaction.get(reference)),
      );
      var chunkAdded = 0;
      var chunkSkipped = 0;
      for (var index = 0; index < chunk.length; index++) {
        if (snapshots[index].exists) {
          chunkSkipped++;
          continue;
        }
        transaction.set(references[index], chunk[index].data);
        chunkAdded++;
      }
      return (chunkAdded, chunkSkipped);
    });
    added += result.$1;
    skipped += result.$2;
  }
  return (added, skipped);
}

List<Map<String, dynamic>> _records(Object? value, String field) {
  if (value is! List) throw FormatException('$field must be an array.');
  return value
      .map((record) {
        if (record is! Map<String, dynamic>) {
          throw FormatException('$field must contain JSON objects.');
        }
        return record;
      })
      .toList(growable: false);
}

void _requireUniqueIds(List<Map<String, dynamic>> records, String field) {
  final ids = <String>{};
  for (final record in records) {
    final id = _requiredString(record, 'id', field);
    if (!ids.add(id)) throw FormatException('$field contains duplicate "$id".');
  }
}

String _requiredString(
  Map<String, dynamic> record,
  String field,
  String where,
) {
  final value = record[field];
  if (value is! String || value.isEmpty) {
    throw FormatException('$where.$field must be a non-empty string.');
  }
  return value;
}

void _validateStation(
  Map<String, dynamic> station,
  String id,
  Set<Object?> governorateIds,
) {
  for (final field in ['name_ar', 'name_en']) {
    final value = station[field];
    if (value != null && value is! String) {
      throw FormatException('Station "$id" has invalid $field.');
    }
  }
  final lat = station['lat'];
  final lng = station['lng'];
  if ((lat == null) != (lng == null) ||
      (lat != null && (lat is! num || lng is! num))) {
    throw FormatException('Station "$id" has an incomplete coordinate pair.');
  }
  if (lat is num &&
      lng is num &&
      (!lat.isFinite ||
          !lng.isFinite ||
          lat < 22 ||
          lat > 32.5 ||
          lng < 24 ||
          lng > 37.5)) {
    throw FormatException('Station "$id" has coordinates outside Egypt.');
  }
  final hasCoordinates = lat != null;
  if (station['coordinate_status'] !=
          (hasCoordinates ? 'verified_osm' : 'needs_review') ||
      station['needs_review'] is! bool) {
    throw FormatException(
      'Station "$id" has invalid coordinate review status.',
    );
  }
  final governorateId = station['governorate_id'];
  final possibleGovernorates = station['possible_governorates'];
  if (governorateId is String) {
    if (!governorateIds.contains(governorateId) ||
        possibleGovernorates != null) {
      throw FormatException('Station "$id" has an invalid governorate.');
    }
  } else if (governorateId != null ||
      station['needs_review'] != true ||
      possibleGovernorates is! List ||
      possibleGovernorates.length != 2 ||
      possibleGovernorates.any(
        (candidate) =>
            candidate is! String || !governorateIds.contains(candidate),
      ) ||
      possibleGovernorates.toSet().length != 2) {
    throw FormatException('Station "$id" has unresolved governorate data.');
  }
  if (lat == null && station['needs_review'] != true) {
    throw FormatException('Station "$id" without coordinates needs review.');
  }
  final modes = station['transport_types'];
  if (modes is! List ||
      modes.isEmpty ||
      modes.any(
        (mode) => mode is! String || !_egyptTransitModes.contains(mode),
      )) {
    throw FormatException('Station "$id" has invalid transport_types.');
  }
  if (station['source_ref'] is! String ||
      !(station['source_ref'] as String).startsWith('osm:')) {
    throw FormatException('Station "$id" is missing its OSM source reference.');
  }
  if (station['source_url'] is! String ||
      !(station['source_url'] as String).startsWith(
        'https://www.openstreetmap.org/',
      )) {
    throw FormatException('Station "$id" is missing its OSM source URL.');
  }
}

void _validateRoute(Map<String, dynamic> route, String mode) {
  final id = _requiredString(route, 'id', 'route');
  if (route['transport_type'] != mode ||
      route['needs_review'] is! bool ||
      route['is_estimated'] != true ||
      route['is_live'] != false ||
      route['source_ref'] is! String ||
      route['source_url'] is! String ||
      !(route['source_url'] as String).startsWith(
        'https://www.openstreetmap.org/',
      )) {
    throw FormatException('Route "$id" has invalid source or mode metadata.');
  }
  for (final field in [
    'name_ar',
    'name_en',
    'from_station',
    'to_station',
    'duration',
    'schedule_template',
  ]) {
    final value = route[field];
    if (value != null && value is! String) {
      throw FormatException('Route "$id" has invalid $field.');
    }
  }
  for (final field in ['duration', 'schedule_template']) {
    final value = route[field];
    if (value is String && num.tryParse(value) != null) {
      throw FormatException('Route "$id" has ambiguous $field units.');
    }
  }
  final nameEn = (route['name_en'] as String?)?.toLowerCase() ?? '';
  final isLightRail = nameEn.contains('light rail transit');
  final isAlexandriaMetro = nameEn == 'alexandria metro';
  final expectedTemplate = switch (mode) {
    'train' when !isLightRail => estimatedScheduleTemplates['train'],
    'metro' when !isAlexandriaMetro => estimatedScheduleTemplates['metro'],
    _ => null,
  };
  if (expectedTemplate != null &&
      route['schedule_template'] != expectedTemplate) {
    throw FormatException('Route "$id" is missing its estimated schedule.');
  }
  for (final field in ['price_first', 'price_second']) {
    final value = route[field];
    if (value != null && (value is! num || value < 0)) {
      throw FormatException('Route "$id" has invalid $field.');
    }
  }
  final priceSourceRef = route['price_source_ref'];
  if (priceSourceRef != null &&
      (priceSourceRef is! String ||
          priceSourceRef.isEmpty ||
          priceSourceRef.length > 200)) {
    throw FormatException('Route "$id" has invalid price_source_ref.');
  }
  final fareBands = route['fare_bands'];
  final hasFare =
      route['price_first'] != null ||
      route['price_second'] != null ||
      fareBands != null;
  if (hasFare && priceSourceRef == null) {
    throw FormatException('Route "$id" fare data needs a price source.');
  }
  if (fareBands != null) {
    if (fareBands is! List || fareBands.isEmpty || fareBands.length > 4) {
      throw FormatException('Route "$id" has invalid fare_bands.');
    }
    var previousMaxStations = 0;
    for (var index = 0; index < fareBands.length; index++) {
      final band = fareBands[index];
      if (band is! Map<String, dynamic> ||
          band.keys.toSet().difference({
            'min_stations',
            'max_stations',
            'price_egp',
          }).isNotEmpty ||
          !band.keys.toSet().containsAll({
            'min_stations',
            'max_stations',
            'price_egp',
          })) {
        throw FormatException('Route "$id" has an invalid fare band.');
      }
      final minStations = band['min_stations'];
      final maxStations = band['max_stations'];
      final priceEgp = band['price_egp'];
      if (minStations is! int ||
          minStations <= previousMaxStations ||
          (maxStations != null &&
              (maxStations is! int || maxStations < minStations)) ||
          priceEgp is! num ||
          priceEgp < 0 ||
          priceEgp > 10000 ||
          (maxStations == null && index != fareBands.length - 1)) {
        throw FormatException('Route "$id" has an invalid fare band.');
      }
      if (maxStations is int) previousMaxStations = maxStations;
    }
  }
  final stopNames = route['stop_names'];
  if (stopNames is! List ||
      stopNames.length > 500 ||
      stopNames.any((name) => name is! String || name.length > 200)) {
    throw FormatException('Route "$id" has invalid stop_names.');
  }
}

Map<String, Object?> _copyRecord(Map<String, dynamic> record) => {
  for (final entry in record.entries) entry.key: entry.value,
};

class _SeedDocument {
  const _SeedDocument(this.id, this.data);

  final String id;
  final Map<String, Object?> data;
}
