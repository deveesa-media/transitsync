import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'localized_text.dart';
import '../utils/egypt_transit_regions.dart';

final RegExp _arabicStationNamePattern = RegExp(
  r'^[\u0621-\u064A\u064B-\u065F\u0670\u0671\u0640٠-٩0-9\s(),،.\-]+$',
);
final RegExp _stationNamePunctuation = RegExp(
  r'[\p{P}\p{Z}\p{M}]',
  unicode: true,
);

/// Typed view of the canonical FINAL dataset after conversion for app models.
///
/// JSON keys are written exactly as in the contract (snake_case). Dart names
/// are camelCase. If a required key is missing the parser throws a
/// [FormatException] that says where, so a wrong file fails loudly.

/// Where a fact comes from. Shown to the user as a badge.
enum DataSource {
  official('official'),
  googleMaps('google_maps'),
  openData('open_data'),
  osm('osm'),
  unknown('unknown');

  const DataSource(this.json);

  final String json;

  static DataSource parse(String value, String where) {
    for (final source in values) {
      if (source.json == value) return source;
    }
    throw FormatException('$where: unknown source "$value"');
  }
}

enum TransportType {
  metro('metro'),
  train('train'),
  monorail('monorail'),
  electricTrain('electric_train'),
  lrt('lrt'),
  brt('brt'),
  cta('cta'),
  tram('tram'),
  bus('bus'),
  ferry('ferry');

  const TransportType(this.json);

  final String json;

  static TransportType parse(String value, String where) {
    if (value.trim().toLowerCase() == 'bus') return TransportType.metro;
    for (final type in values) {
      if (type.json == value) return type;
    }
    throw FormatException('$where: unknown transport type "$value"');
  }
}

T _required<T>(Map<String, dynamic> json, String key, String where) {
  final value = json[key];
  if (value is! T) {
    throw FormatException('$where: "$key" is missing or not a ${T.toString()}');
  }
  return value;
}

Map<String, dynamic> _object(Object? value, String where) {
  if (value is Map<String, dynamic>) return value;
  throw FormatException('$where: expected an object');
}

List<dynamic> _array(Object? value, String where) {
  if (value is List<dynamic>) return value;
  throw FormatException('$where: expected an array');
}

void _checkKeys(
  Map<String, dynamic> json,
  String where, {
  required Set<String> required,
  Set<String> optional = const {},
}) {
  final missing = required.difference(json.keys.toSet());
  final unexpected = json.keys.toSet().difference(required.union(optional));
  if (missing.isNotEmpty || unexpected.isNotEmpty) {
    throw FormatException(
      '$where: missing fields ${missing.toList()} or unexpected fields ${unexpected.toList()}',
    );
  }
}

String _string(Object? value, String where) {
  if (value is String) return value;
  throw FormatException('$where: expected a string');
}

String? _optionalString(Map<String, dynamic> json, String key) {
  if (!json.containsKey(key)) return null;
  return _string(json[key], key);
}

String? _optionalNullableString(Map<String, dynamic> json, String key) {
  if (!json.containsKey(key) || json[key] == null) return null;
  return _string(json[key], key);
}

double? _optionalCoordinate(
  Map<String, dynamic> json,
  String key,
  String where,
) {
  if (!json.containsKey(key) || json[key] == null) return null;
  final value = json[key];
  if (value is! num) {
    throw FormatException('$where: "$key" must be a number when present');
  }
  return value.toDouble();
}

double? _firestoreCoordinate(
  Map<String, dynamic> json,
  String key,
  String alternateKey,
) {
  final value = json[key] ?? json[alternateKey];
  if (value == null) return null;
  if (value is num && value.isFinite) return value.toDouble();
  return null;
}

List<String> _firestoreStringList(Object? value) {
  if (value == null) return const [];
  if (value is! List) return const [];
  return value
      .whereType<String>()
      .where((item) => item.trim().isNotEmpty)
      .toList(growable: false);
}

String? _firestoreString(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

int _firestoreOrder(Object? value) {
  if (value is int && value >= 0) return value;
  if (value is num && value.isFinite && value >= 0) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

String _firestoreDate(Object? value) {
  if (value is String) return value;
  if (value is DateTime) return value.toIso8601String();
  return '';
}

bool? _optionalBool(Map<String, dynamic> json, String key, String where) {
  if (!json.containsKey(key)) return null;
  final value = json[key];
  if (value is! bool) {
    throw FormatException('$where: "$key" must be a boolean when present');
  }
  return value;
}

@immutable
class DatasetSourceInfo {
  const DatasetSourceInfo({
    required this.id,
    required this.name,
    required this.publisher,
    required this.url,
    required this.license,
    required this.type,
    required this.retrievedAt,
    this.notes,
  });

  factory DatasetSourceInfo.fromJson(Map<String, dynamic> json) {
    const where = 'meta.sources[]';
    _checkKeys(
      json,
      where,
      required: const {
        'id',
        'name',
        'publisher',
        'url',
        'license',
        'type',
        'retrieved_at',
      },
      optional: const {'notes'},
    );
    return DatasetSourceInfo(
      id: _required<String>(json, 'id', where),
      name: _required<String>(json, 'name', where),
      publisher: _required<String>(json, 'publisher', where),
      url: _required<String>(json, 'url', where),
      license: _required<String>(json, 'license', where),
      type: DataSource.parse(_required<String>(json, 'type', where), where),
      retrievedAt: _required<String>(json, 'retrieved_at', where),
      notes: _optionalString(json, 'notes'),
    );
  }

  final String id;
  final String name;
  final String publisher;
  final String url;
  final String license;
  final DataSource type;
  final String retrievedAt;
  final String? notes;
}

@immutable
class TransitMeta {
  const TransitMeta({
    required this.schemaVersion,
    required this.datasetId,
    required this.generatedAt,
    required this.sources,
    required this.stationCount,
    required this.lineCount,
    required this.routeCount,
    this.enrPricingNote,
  });

  factory TransitMeta.fromJson(Map<String, dynamic> json) {
    const where = 'meta';
    _checkKeys(
      json,
      where,
      required: const {
        'schema_version',
        'dataset_id',
        'generated_at',
        'sources',
        'counts',
      },
      optional: const {
        'generator',
        'enr_pricing_note',
        'manual_train_trips',
        'manual_train_trip_source',
        'route_only_journey_routes',
        'route_only_source_counts',
        'route_only_source_note',
      },
    );
    final counts = _object(
      _required<Object>(json, 'counts', where),
      'meta.counts',
    );
    _checkKeys(
      counts,
      'meta.counts',
      required: const {'stations', 'lines', 'routes'},
    );
    return TransitMeta(
      schemaVersion: _required<String>(json, 'schema_version', where),
      datasetId: _required<String>(json, 'dataset_id', where),
      generatedAt: _required<String>(json, 'generated_at', where),
      sources: _array(_required<Object>(json, 'sources', where), 'meta.sources')
          .map((e) => DatasetSourceInfo.fromJson(_object(e, 'meta.sources[]')))
          .toList(),
      stationCount: _required<int>(counts, 'stations', 'meta.counts'),
      lineCount: _required<int>(counts, 'lines', 'meta.counts'),
      routeCount: _required<int>(counts, 'routes', 'meta.counts'),
      enrPricingNote: _optionalString(json, 'enr_pricing_note'),
    );
  }

  final String schemaVersion;
  final String datasetId;
  final String generatedAt;
  final List<DatasetSourceInfo> sources;
  final int stationCount;
  final int lineCount;
  final int routeCount;
  final String? enrPricingNote;
}

@immutable
class TransitStation {
  const TransitStation({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.city,
    this.governorate = '',
    this.region,
    this.lastUpdated = '',
    required this.country,
    required double? lat,
    required double? lng,
    required this.types,
    required this.source,
    this.metroLines = const [],
    this.sourceRef,
    this.addressAr,
    this.landmark,
    this.area,
    this.lit,
    this.verificationStatus,
    this.approx,
    this.isDemo = false,
    this.order = 0,
    this.lineId = 'unknown',
    this.lineIds = const [],
    this.isActive = true,
  }) : lat = lat ?? 0,
       lng = lng ?? 0,
       hasCoordinates = lat != null && lng != null && (lat != 0 || lng != 0);

  factory TransitStation.fromJson(Map<String, dynamic> json) {
    final id = _required<String>(json, 'id', 'station');
    final where = 'station "$id"';
    _checkKeys(
      json,
      where,
      required: const {
        'id',
        'name_ar',
        'name_en',
        'city',
        'governorate',
        'last_updated',
        'country',
        'types',
        'source',
      },
      optional: const {
        'lat',
        'lng',
        'source_ref',
        'lit',
        'is_demo',
        'region',
        'address_ar',
        'landmark',
        'area',
        'verification_status',
        'approx',
        'order',
        'StationOrder',
        'lineId',
        'lineIds',
        'isActive',
      },
    );
    final nameAr = _required<String>(json, 'name_ar', where);
    if (!_isUsableArabicStationName(nameAr)) {
      throw FormatException(
        '$where: a real Arabic-only station name is required',
      );
    }

    final lat = _optionalCoordinate(json, 'lat', where);
    final lng = _optionalCoordinate(json, 'lng', where);
    if ((lat == null) != (lng == null)) {
      throw FormatException('$where: latitude and longitude must be paired');
    }
    return TransitStation(
      id: id,
      nameAr: nameAr,
      nameEn: _required<String>(json, 'name_en', where),
      city: _required<String>(json, 'city', where),
      governorate: _required<String>(json, 'governorate', where),
      region: _optionalString(json, 'region'),
      lastUpdated: _required<String>(json, 'last_updated', where),
      country: _required<String>(json, 'country', where),
      lat: lat,
      lng: lng,
      types: _array(_required<Object>(json, 'types', where), '$where.types')
          .map((e) => TransportType.parse(_string(e, '$where.types[]'), where))
          .toSet()
          .toList(),
      source: DataSource.parse(_required<String>(json, 'source', where), where),
      sourceRef: _optionalNullableString(json, 'source_ref'),
      addressAr: _optionalNullableString(json, 'address_ar'),
      landmark: _optionalNullableString(json, 'landmark'),
      area: _optionalNullableString(json, 'area'),
      lit: _optionalBool(json, 'lit', where),
      verificationStatus: _optionalString(json, 'verification_status'),
      approx: _optionalBool(json, 'approx', where),
      isDemo: _optionalBool(json, 'is_demo', where) ?? false,
      order: _firestoreOrder(json['order'] ?? json['StationOrder']),
      lineIds: _firestoreStringList(json['lineIds']),
      lineId:
          _firestoreString(json['lineId']) ??
          _firestoreStringList(json['lineIds']).firstOrNull ??
          'unknown',
      isActive: json['isActive'] is bool ? json['isActive'] as bool : true,
    );
  }

  factory TransitStation.fromFirestore(
    String documentId,
    Map<String, dynamic> json,
  ) {
    final rawName = json['name'];
    final nameMap = rawName is Map ? rawName : const <Object?, Object?>{};
    final sharedName =
        _firestoreString(rawName) ??
        _firestoreString(nameMap['ar']) ??
        _firestoreString(nameMap['en']);
    final nameAr =
        _firestoreString(json['name_ar']) ??
        sharedName ??
        _firestoreString(json['name_en']) ??
        'Unknown';
    final nameEn =
        _firestoreString(json['name_en']) ??
        _firestoreString(nameMap['en']) ??
        sharedName ??
        _firestoreString(json['name_ar']) ??
        'Unknown';
    final governorate =
        _firestoreString(json['governorate']) ??
        _firestoreString(json['governorate_name']) ??
        _firestoreString(json['region']) ??
        '';
    final city = _firestoreString(json['city']) ?? governorate;
    final region = _firestoreString(json['region']);
    final country = _firestoreString(json['country']) ?? 'EG';
    final rawTypes = json['types'] ?? json['modes'];
    final rawTransportType = json['transportType'] ?? json['transport_type'];
    final typeValues = rawTypes is String
        ? <Object?>[rawTypes]
        : rawTypes is List
        ? rawTypes
        : const <Object?>[];
    final parsedTypes = <TransportType>[];
    for (final value in typeValues) {
      final typeName = _firestoreString(value);
      if (typeName == null) continue;
      final normalized = switch (typeName) {
        'electricTrain' => 'electric_train',
        'bus' => 'metro',
        _ => typeName.toLowerCase(),
      };
      final type = TransportType.values
          .where((candidate) => candidate.json == normalized)
          .firstOrNull;
      if (type != null && !parsedTypes.contains(type)) parsedTypes.add(type);
    }
    if (parsedTypes.isEmpty) {
      final typeName = _firestoreString(rawTransportType);
      if (typeName != null) {
        final normalized = typeName == 'electricTrain'
            ? 'electric_train'
            : typeName.toLowerCase() == 'bus'
            ? 'metro'
            : typeName.toLowerCase();
        final type = TransportType.values
            .where((candidate) => candidate.json == normalized)
            .firstOrNull;
        if (type != null) parsedTypes.add(type);
      }
    }
    final source = _firestoreString(json['source']);
    final addressAr = json['address_ar'] ?? json['addressAr'];
    final landmark = json['landmark'];
    final area = json['area'];
    var lat = _firestoreCoordinate(json, 'lat', 'latitude');
    var lng = _firestoreCoordinate(json, 'lng', 'longitude');
    if (lat == null || lng == null) {
      lat = null;
      lng = null;
    }
    final sourceType = DataSource.values
        .where((item) => item.json == source)
        .firstOrNull;
    final lineIds = _firestoreStringList(json['lineIds']);
    final lineId =
        _firestoreString(json['lineId']) ?? lineIds.firstOrNull ?? 'unknown';
    return TransitStation(
      id: documentId,
      nameAr: nameAr,
      nameEn: nameEn,
      city: city,
      governorate: governorate,
      region: region,
      lastUpdated: _firestoreDate(json['last_updated'] ?? json['updatedAt']),
      country: country,
      lat: lat,
      lng: lng,
      types: parsedTypes,
      source: sourceType ?? DataSource.unknown,
      metroLines: _firestoreStringList(
        json['metro_lines'] ?? json['metroLines'],
      ),
      sourceRef: _firestoreString(json['source_ref'] ?? json['sourceRef']),
      addressAr: _firestoreString(addressAr),
      landmark: _firestoreString(landmark),
      area: _firestoreString(area),
      lit: (json['lit'] is bool) ? json['lit'] as bool : null,
      verificationStatus: _firestoreString(
        json['verification_status'] ?? json['verificationStatus'],
      ),
      approx: json['approx'] is bool ? json['approx'] as bool : null,
      isDemo: json['is_demo'] == true || json['isDemo'] == true,
      order: _firestoreOrder(json['order'] ?? json['StationOrder']),
      lineId: lineId,
      lineIds: lineIds.isEmpty && lineId != 'unknown' ? [lineId] : lineIds,
      isActive: json['isActive'] is bool ? json['isActive'] as bool : true,
    );
  }

  final String id;
  final String nameAr;
  final String nameEn;
  final String city;
  final String governorate;
  final String? region;
  final String lastUpdated;
  final String country;
  final double lat;
  final double lng;
  final bool hasCoordinates;
  final List<TransportType> types;
  final DataSource source;
  final List<String> metroLines;
  final String? sourceRef;
  final String? addressAr;
  final String? landmark;
  final String? area;
  final bool? lit;
  final String? verificationStatus;
  final bool? approx;
  final bool isDemo;
  final int order;
  final String lineId;
  final List<String> lineIds;
  final bool isActive;

  List<TransportType> get transportTypes => types;

  /// Name in the app language, with transliteration if a translation is absent.
  String name(String languageCode) =>
      LocalizedText({'ar': nameAr, 'en': nameEn}).of(languageCode);
}

@immutable
class TransitLine {
  const TransitLine({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.transportType,
    required this.company,
    required this.city,
    required this.country,
    required this.stationIds,
    required this.source,
    this.code,
    this.shape,
    this.sourceRef,
    this.notes,
  });

  factory TransitLine.fromJson(Map<String, dynamic> json) {
    final id = _required<String>(json, 'id', 'line');
    final where = 'line "$id"';
    _checkKeys(
      json,
      where,
      required: const {
        'id',
        'name_ar',
        'name_en',
        'transport_type',
        'company',
        'city',
        'country',
        'station_ids',
        'source',
      },
      optional: const {'code', 'shape', 'source_ref', 'notes'},
    );
    List<List<double>>? shape;
    if (json.containsKey('shape')) {
      final points = _array(json['shape'], '$where.shape');
      if (points.length < 2) {
        throw FormatException('$where.shape: expected at least two points');
      }
      shape = points.map((point) {
        final coordinates = _array(point, '$where.shape[]');
        if (coordinates.length != 2 ||
            coordinates.any((coordinate) => coordinate is! num)) {
          throw FormatException('$where.shape[]: expected [lat, lng]');
        }
        final lat = (coordinates[0] as num).toDouble();
        final lng = (coordinates[1] as num).toDouble();
        if (!lat.isFinite ||
            !lng.isFinite ||
            lat < -90 ||
            lat > 90 ||
            lng < -180 ||
            lng > 180) {
          throw FormatException('$where.shape[]: invalid coordinates');
        }
        return <double>[lat, lng];
      }).toList();
    }
    return TransitLine(
      id: id,
      code: _optionalString(json, 'code'),
      nameAr: _required<String>(json, 'name_ar', where),
      nameEn: _required<String>(json, 'name_en', where),
      transportType: TransportType.parse(
        _required<String>(json, 'transport_type', where),
        where,
      ),
      company: _required<String>(json, 'company', where),
      city: _required<String>(json, 'city', where),
      country: _required<String>(json, 'country', where),
      stationIds: _array(
        _required<Object>(json, 'station_ids', where),
        '$where.station_ids',
      ).map((e) => _string(e, '$where.station_ids[]')).toList(),
      shape: shape,
      source: DataSource.parse(_required<String>(json, 'source', where), where),
      sourceRef: _optionalString(json, 'source_ref'),
      notes: _optionalString(json, 'notes'),
    );
  }

  final String id;
  final String? code;
  final String nameAr;
  final String nameEn;
  final TransportType transportType;
  final String company;
  final String city;
  final String country;
  final List<String> stationIds;

  /// Optional real geometry, a list of `[lat, lng]`.
  final List<List<double>>? shape;
  final DataSource source;
  final String? sourceRef;
  final String? notes;

  String name(String languageCode) {
    return LocalizedText({'ar': nameAr, 'en': nameEn}).of(languageCode);
  }
}

/// One official service between two stations, with real times.
@immutable
class TransitRoute {
  const TransitRoute({
    required this.id,
    required this.fromStationId,
    required this.toStationId,
    required this.transportType,
    required this.company,
    required this.departure,
    required this.arrival,
    required this.source,
    this.lineId,
    this.headwayMin,
    this.serviceDays,
    this.sourceRef,
  });

  factory TransitRoute.fromJson(Map<String, dynamic> json) {
    final id = _required<String>(json, 'id', 'route');
    final where = 'route "$id"';
    _checkKeys(
      json,
      where,
      required: const {
        'id',
        'from_station_id',
        'to_station_id',
        'transport_type',
        'company',
        'departure',
        'arrival',
        'source',
      },
      optional: const {'line_id', 'headway_min', 'service_days', 'source_ref'},
    );
    final days = json['service_days'];
    final headway = json['headway_min'];
    if (json.containsKey('headway_min') && headway is! num) {
      throw FormatException('$where: "headway_min" must be a number');
    }

    if (headway is num && headway <= 0) {
      throw FormatException('$where: "headway_min" must be positive');
    }
    List<String>? serviceDays;
    if (json.containsKey('service_days')) {
      serviceDays = _array(
        days,
        '$where.service_days',
      ).map((e) => _string(e, '$where.service_days[]')).toList();
      const validDays = {'mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'};
      if (serviceDays.isEmpty ||
          serviceDays.toSet().length != serviceDays.length ||
          serviceDays.any((day) => !validDays.contains(day))) {
        throw FormatException('$where: invalid "service_days"');
      }
    }
    return TransitRoute(
      id: id,
      lineId: _optionalString(json, 'line_id'),
      fromStationId: _required<String>(json, 'from_station_id', where),
      toStationId: _required<String>(json, 'to_station_id', where),
      transportType: TransportType.parse(
        _required<String>(json, 'transport_type', where),
        where,
      ),
      company: _required<String>(json, 'company', where),
      departure: _required<String>(json, 'departure', where),
      arrival: _required<String>(json, 'arrival', where),
      headwayMin: headway is num ? headway.toDouble() : null,
      serviceDays: serviceDays,
      source: DataSource.parse(_required<String>(json, 'source', where), where),
      sourceRef: _optionalString(json, 'source_ref'),
    );
  }

  factory TransitRoute.fromFirestore(
    String documentId,
    Map<String, dynamic> json,
  ) {
    final normalized = <String, dynamic>{
      'id': documentId,
      'from_station_id': json['from_station_id'] ?? json['fromStationId'],
      'to_station_id': json['to_station_id'] ?? json['toStationId'],
      'transport_type': json['transport_type'] ?? json['transportType'],
      'company': json['company'],
      'departure': json['departure'],
      'arrival': json['arrival'],
      'source': json['source'] ?? 'unknown',
      if (json.containsKey('line_id') || json.containsKey('lineId'))
        'line_id': json['line_id'] ?? json['lineId'],
      if (json.containsKey('headway_min') || json.containsKey('headwayMin'))
        'headway_min': json['headway_min'] ?? json['headwayMin'],
      if (json.containsKey('service_days') || json.containsKey('serviceDays'))
        'service_days': json['service_days'] ?? json['serviceDays'],
      if (json.containsKey('source_ref') || json.containsKey('sourceRef'))
        'source_ref': json['source_ref'] ?? json['sourceRef'],
    };
    return TransitRoute.fromJson(normalized);
  }

  final String id;
  final String? lineId;
  final String fromStationId;
  final String toStationId;
  final TransportType transportType;
  final String company;

  /// "HH:mm", local time. Hours 24 to 47 mean after midnight.
  final String departure;
  final String arrival;
  final double? headwayMin;
  final List<String>? serviceDays;
  final DataSource source;
  final String? sourceRef;
}

/// The whole file, with quick lookups.
class TransitDataset {
  TransitDataset({
    this.meta,
    required this.stations,
    required this.lines,
    required this.routes,
  }) : _stationsById = {for (final s in stations) s.id: s},
       _linesById = {for (final l in lines) l.id: l};

  factory TransitDataset.fromJson(Map<String, dynamic> json) {
    _checkKeys(
      json,
      'root',
      required: const {'meta', 'stations', 'lines', 'routes'},
      optional: const {
        'governorates',
        'train_routes',
        'urban_networks',
        'transit_network',
        'metro_gtfs_stations',
        'schedules',
        'station_review_records',
        'journey_routes',
        'journey_transfers',
        'unverified_route_records',
        'station_id_aliases',
        'station_source_aliases',
        'enr_fare_matrix',
        'admin_dashboard_metrics',
        'other_modes',
        'submission_metadata',
        'train',
        'metro',
      },
    );
    final dataset = TransitDataset(
      meta: TransitMeta.fromJson(
        _required<Map<String, dynamic>>(json, 'meta', 'root'),
      ),
      stations: _array(
        _required<Object>(json, 'stations', 'root'),
        'stations',
      ).map((e) => TransitStation.fromJson(_object(e, 'stations[]'))).toList(),
      lines: _array(
        _required<Object>(json, 'lines', 'root'),
        'lines',
      ).map((e) => TransitLine.fromJson(_object(e, 'lines[]'))).toList(),
      routes: _array(
        _required<Object>(json, 'routes', 'root'),
        'routes',
      ).map((e) => TransitRoute.fromJson(_object(e, 'routes[]'))).toList(),
    );
    _validateDataset(dataset);
    return dataset;
  }

  factory TransitDataset.fromFirestore({
    required Iterable<TransitStation> stations,
    required Iterable<TransitRoute> routes,
  }) => TransitDataset(
    stations: stations.toList(growable: false),
    lines: const [],
    routes: routes.toList(growable: false),
  );

  final TransitMeta? meta;
  final List<TransitStation> stations;
  final List<TransitLine> lines;
  final List<TransitRoute> routes;

  final Map<String, TransitStation> _stationsById;
  final Map<String, TransitLine> _linesById;

  TransitStation? station(String id) => _stationsById[id];

  TransitLine? line(String id) => _linesById[id];

  List<TransitLine> linesAt(String stationId) =>
      lines.where((l) => l.stationIds.contains(stationId)).toList();

  List<TransitRoute> routesOfLine(String lineId) =>
      routes.where((r) => r.lineId == lineId).toList();

  /// Cities that have at least one station, sorted.
  List<String> get cities =>
      (stations
          .map(
            (station) => egyptTransitCityGroup(station.country, station.city),
          )
          .toSet()
          .toList()
        ..sort());

  /// Share of stations per source, 0..1. Used by the transparency screen.
  Map<DataSource, double> get stationShareBySource {
    if (stations.isEmpty) return const {};
    final counts = <DataSource, int>{};
    for (final station in stations) {
      counts.update(station.source, (v) => v + 1, ifAbsent: () => 1);
    }
    return counts.map((k, v) => MapEntry(k, v / stations.length));
  }
}

void _validateDataset(TransitDataset dataset) {
  final meta = dataset.meta;
  if (meta == null) return;
  if (meta.sources.isEmpty) {
    throw const FormatException('meta.sources: must not be empty');
  }
  if (!RegExp(r'^1\.[0-9]+\.[0-9]+$').hasMatch(meta.schemaVersion) ||
      meta.datasetId.trim().isEmpty ||
      DateTime.tryParse(meta.generatedAt) == null) {
    throw const FormatException(
      'meta: invalid version, dataset id, or generated_at',
    );
  }
  if (meta.stationCount != dataset.stations.length ||
      meta.lineCount != dataset.lines.length ||
      meta.routeCount != dataset.routes.length) {
    throw const FormatException('meta.counts do not match the data arrays');
  }

  final sources = <String, DataSource>{};
  for (final source in meta.sources) {
    if (source.id.length > 120 ||
        !RegExp(r'^[a-z0-9][a-z0-9_.-]*$').hasMatch(source.id) ||
        source.name.trim().isEmpty ||
        source.publisher.trim().isEmpty ||
        source.url.trim().isEmpty ||
        source.license.trim().isEmpty ||
        DateTime.tryParse(source.retrievedAt) == null) {
      throw FormatException('meta.sources: invalid source "${source.id}"');
    }
    if (sources.containsKey(source.id)) {
      throw FormatException('meta.sources: duplicate source id "${source.id}"');
    }
    sources[source.id] = source.type;
  }

  void checkId(String id, String where) {
    if (id.length > 120 || !RegExp(r'^[a-z0-9][a-z0-9_.-]*$').hasMatch(id)) {
      throw FormatException('$where: invalid id "$id"');
    }
  }

  void checkSource(DataSource source, String? sourceRef, String where) {
    if (sourceRef == null) {
      if (sources.values.contains(source)) return;
      throw FormatException('$where: source is not declared in meta.sources');
    }
    final sourceId = sourceRef.split(':').first;
    final expectedType = sources[sourceId];
    if (expectedType == null) {
      throw FormatException(
        '$where: source_ref is not declared in meta.sources',
      );
    }
    if (expectedType != source) {
      throw FormatException('$where: source type does not match meta.sources');
    }
  }

  void checkUniqueIds<T>(
    Iterable<T> records,
    String Function(T) idOf,
    String where,
  ) {
    final seen = <String>{};
    for (final record in records) {
      final id = idOf(record);
      checkId(id, where);
      if (!seen.add(id)) throw FormatException('$where: duplicate id "$id"');
    }
  }

  checkUniqueIds(dataset.stations, (station) => station.id, 'stations');
  checkUniqueIds(dataset.lines, (line) => line.id, 'lines');
  checkUniqueIds(dataset.routes, (route) => route.id, 'routes');

  final stationIds = dataset.stations.map((station) => station.id).toSet();
  final stationNames = <String, List<TransitStation>>{};
  for (final station in dataset.stations) {
    if (!_isUsableArabicStationName(station.nameAr) ||
        _isPlaceholderStationName(station.nameEn)) {
      throw FormatException(
        'station "${station.id}": a real Arabic name is required',
      );
    }
    final nameKey = _stationNameKey(station);
    final duplicate = stationNames
        .putIfAbsent(nameKey, () => [])
        .where((existing) => _isDuplicateStation(existing, station))
        .firstOrNull;
    if (duplicate != null) {
      throw FormatException(
        'station "${station.id}": duplicate name in the same governorate as "${duplicate.id}"',
      );
    }
    stationNames[nameKey]!.add(station);
    if (station.city.trim().isEmpty ||
        !RegExp(r'^[A-Z]{2}$').hasMatch(station.country)) {
      throw FormatException('station "${station.id}": invalid city or country');
    }
    final expectedGovernorate = egyptGovernorateName(
      station.country,
      station.city,
      nameAr: station.nameAr,
      nameEn: station.nameEn,
    );
    if (expectedGovernorate == null ||
        station.governorate != expectedGovernorate) {
      throw FormatException(
        'station "${station.id}": invalid governorate for its city',
      );
    }
    if (DateTime.tryParse(station.lastUpdated) == null) {
      throw FormatException('station "${station.id}": invalid last_updated');
    }
    if (station.hasCoordinates &&
        (!station.lat.isFinite ||
            !station.lng.isFinite ||
            station.lat < -90 ||
            station.lat > 90 ||
            station.lng < -180 ||
            station.lng > 180)) {
      throw FormatException('station "${station.id}": invalid coordinates');
    }
    if (station.types.isEmpty ||
        station.types.toSet().length != station.types.length) {
      throw FormatException('station "${station.id}": invalid transport types');
    }
    checkSource(station.source, station.sourceRef, 'station "${station.id}"');
  }

  final lineIds = dataset.lines.map((line) => line.id).toSet();
  for (final line in dataset.lines) {
    if (line.nameAr.trim().isEmpty && line.nameEn.trim().isEmpty) {
      throw FormatException('line "${line.id}": at least one name is required');
    }
    if (line.city.trim().isEmpty ||
        !RegExp(r'^[A-Z]{2}$').hasMatch(line.country) ||
        line.stationIds.length < 2) {
      throw FormatException(
        'line "${line.id}": invalid city, country, or stations',
      );
    }
    for (final stationId in line.stationIds) {
      if (!stationIds.contains(stationId)) {
        throw FormatException(
          'line "${line.id}": unknown station "$stationId"',
        );
      }
    }
    checkSource(line.source, line.sourceRef, 'line "${line.id}"');
  }

  final clock = RegExp(r'^(?:[0-3][0-9]|4[0-7]):[0-5][0-9]$');
  for (final route in dataset.routes) {
    if (!stationIds.contains(route.fromStationId) ||
        !stationIds.contains(route.toStationId)) {
      throw FormatException('route "${route.id}": unknown station reference');
    }
    if (route.lineId != null && !lineIds.contains(route.lineId)) {
      throw FormatException('route "${route.id}": unknown line reference');
    }
    if (!clock.hasMatch(route.departure) || !clock.hasMatch(route.arrival)) {
      throw FormatException('route "${route.id}": invalid time');
    }
    final departure = _minutesAfterMidnight(route.departure);
    final arrival = _minutesAfterMidnight(route.arrival);
    if (arrival < departure) {
      throw FormatException('route "${route.id}": arrival precedes departure');
    }
    checkSource(route.source, route.sourceRef, 'route "${route.id}"');
  }
}

bool _isUsableArabicStationName(String value) =>
    _arabicStationNamePattern.hasMatch(value) &&
    !_isPlaceholderStationName(value);

String _normalizedStationName(String value) => value
    .toLowerCase()
    .replaceAll(_stationNamePunctuation, '')
    .replaceAll('\u0640', '')
    .replaceAll(RegExp(r'[أإآ]'), 'ا')
    .replaceAll('ى', 'ي');

String _stationNameKey(TransitStation station) =>
    '${station.country}|'
    '${_normalizedStationName(station.governorate)}|'
    '${_normalizedStationName(station.nameAr)}';

bool _isDuplicateStation(TransitStation first, TransitStation second) {
  if (!first.hasCoordinates ||
      !second.hasCoordinates ||
      !first.types.any(second.types.contains)) {
    return false;
  }

  const earthRadiusMeters = 6371000.0;
  double radians(double degrees) => degrees * math.pi / 180;
  final latitude1 = radians(first.lat);
  final latitude2 = radians(second.lat);
  final deltaLatitude = latitude2 - latitude1;
  final deltaLongitude = radians(second.lng - first.lng);
  final haversine =
      math.pow(math.sin(deltaLatitude / 2), 2) +
      math.cos(latitude1) *
          math.cos(latitude2) *
          math.pow(math.sin(deltaLongitude / 2), 2);
  final distanceMeters =
      2 * earthRadiusMeters * math.asin(math.sqrt(haversine));
  return distanceMeters < 50;
}

bool _isPlaceholderStationName(String value) {
  final candidate = value.trim().toLowerCase();
  if (candidate.isEmpty) return false;
  const genericArabicNames = {
    'محطة القطار',
    'محطة الحافلات',
    'محطة القطار السريع',
  };
  return candidate == 'null' ||
      candidate.contains('unnamed') ||
      candidate.contains('?') ||
      candidate.contains('؟') ||
      genericArabicNames.contains(candidate) ||
      RegExp(r'^باب\s*\d+$').hasMatch(candidate) ||
      RegExp(
        r'^(?:(?:train\s+)?station\s*#?\s*\d+)$',
        caseSensitive: false,
      ).hasMatch(candidate);
}

int _minutesAfterMidnight(String time) {
  final parts = time.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}
