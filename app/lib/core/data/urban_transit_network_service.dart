import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../services/api_service.dart';
import '../models/transit_data.dart';
import '../models/urban_transit_network.dart';

const urbanTransitNetworksAssetPath = 'assets/data/urban_transit_networks.json';
const urbanStationCoordinateSourceAssetPath = ApiConfig.assetPath;

Future<UrbanTransitNetworkData> loadLocalUrbanTransitNetwork() async {
  final body = await rootBundle.loadString(urbanTransitNetworksAssetPath);
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Urban transit data must be a JSON object.');
  }
  final networkData = decoded['urban_networks'] ?? decoded;
  final mappedNetwork = decoded['transit_network'];
  if (networkData is! Map<String, dynamic> ||
      networkData['schemaVersion'] != 1) {
    throw const FormatException('Unsupported urban transit network data.');
  }
  final lineCoordinates = mappedNetwork is Map<String, dynamic>
      ? _loadLineCoordinates(jsonEncode(mappedNetwork))
      : <String, Map<String, _StationCoordinate>>{};
  final supplementaryStations = _loadSupplementaryStations(
    decoded['other_modes'],
  );
  final finalData = parseFinalTransitDataset(
    await rootBundle.loadString(urbanStationCoordinateSourceAssetPath),
  );
  final stationIndex = <String, List<TransitStation>>{};
  for (final station in transitDatasetFromFinal(finalData).stations) {
    stationIndex
        .putIfAbsent(normalizeNetworkStationName(station.nameAr), () => [])
        .add(station);
  }

  final lines = <NetworkLine>[];
  final metroLines = networkData['metroLines'];
  final otherLines = networkData['otherLines'];
  if (metroLines is! List || otherLines is! List) {
    throw const FormatException('Urban transit data requires line lists.');
  }
  for (final raw in metroLines) {
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('Invalid metro line entry.');
    }
    lines.add(
      _parseLine(
        raw,
        UrbanTransportMode.metro,
        stationIndex,
        lineCoordinates,
        supplementaryStations,
        colorFallback: '#1976D2',
      ),
    );
  }
  for (final raw in otherLines) {
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('Invalid urban transit line entry.');
    }
    final modeValue = raw['mode'];
    if (modeValue is! String) {
      throw const FormatException('Urban transit line is missing its mode.');
    }
    final mode = UrbanTransportMode.parse(modeValue);
    lines.add(
      _parseLine(
        raw,
        mode,
        stationIndex,
        lineCoordinates,
        supplementaryStations,
        colorFallback: _defaultColor(mode),
      ),
    );
  }
  if (lines.map((line) => line.id).toSet().length != lines.length) {
    throw const FormatException('Urban transit line IDs must be unique.');
  }

  final fareBands = <UrbanTransportMode, List<NetworkFareBand>>{};
  for (final mode in UrbanTransportMode.values) {
    final bandsByMode = networkData['fareBands'];
    final rawBands = bandsByMode is Map<String, dynamic>
        ? bandsByMode[mode.json]
        : null;
    if (rawBands == null) {
      fareBands[mode] = const [];
      continue;
    }
    if (rawBands is! List) {
      throw FormatException('Invalid fare bands for ${mode.json}.');
    }
    final bands = rawBands
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw FormatException('Invalid fare band for ${mode.json}.');
          }
          return NetworkFareBand.fromJson(item);
        })
        .toList(growable: false);
    _validateFareBands(bands);
    fareBands[mode] = bands;
  }

  final settings = <UrbanTransportMode, NetworkOperatingSettings>{};
  for (final mode in UrbanTransportMode.values) {
    final line = lines.where((item) => item.mode == mode).firstOrNull;
    settings[mode] = NetworkOperatingSettings(
      firstTrip: line?.firstTrip,
      lastTrip: line?.lastTrip,
      peakFrequency: line?.peakFrequency,
      offPeakFrequency: line?.offPeakFrequency,
    );
  }

  return UrbanTransitNetworkData(
    lines: List.unmodifiable(lines),
    fareBands: Map.unmodifiable(fareBands),
    operatingSettings: Map.unmodifiable(settings),
  );
}

NetworkLine _parseLine(
  Map<String, dynamic> json,
  UrbanTransportMode mode,
  Map<String, List<TransitStation>> stationIndex,
  Map<String, Map<String, _StationCoordinate>> lineCoordinates,
  Map<UrbanTransportMode, Map<String, Map<String, dynamic>>>
  supplementaryStations, {
  required String colorFallback,
}) {
  final id = json['id'];
  final name = json['name'];
  final rawStations = json['stations'];
  final rawColor = json['color'];
  final rawStationListStatus = json['stationListStatus'];
  final rawExpectedStationCount = json['expectedStationCount'];
  if (id is! String ||
      !RegExp(r'^[a-z0-9-]{2,80}$').hasMatch(id) ||
      name is! String ||
      name.trim().isEmpty ||
      name.length > 120 ||
      rawStations is! List ||
      rawStations.isEmpty ||
      (rawStationListStatus != null &&
          (rawStationListStatus is! String ||
              rawStationListStatus.trim().isEmpty ||
              rawStationListStatus.length > 300)) ||
      (rawColor != null &&
          (rawColor is! String ||
              !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(rawColor))) ||
      (rawExpectedStationCount != null &&
          (rawExpectedStationCount is! int ||
              rawExpectedStationCount < rawStations.length ||
              rawExpectedStationCount > 250))) {
    throw const FormatException('Invalid urban transit line fields.');
  }

  String? readTime(String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is! String ||
        !RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(value)) {
      throw FormatException('Invalid $key in urban transit line "$id".');
    }
    return value;
  }

  int? readFrequency(String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is! int || value < 1 || value > 180) {
      throw FormatException('Invalid $key in urban transit line "$id".');
    }
    return value;
  }

  final stations = <NetworkStation>[];
  final seenNames = <String, int>{};
  for (final rawName in rawStations) {
    if (rawName is! String || rawName.trim().isEmpty || rawName.length > 120) {
      throw FormatException('Invalid station in urban transit line "$id".');
    }
    final nameKey = normalizeNetworkStationName(rawName);
    final occurrence = seenNames.update(
      nameKey,
      (previousCount) => previousCount + 1,
      ifAbsent: () => 0,
    );
    final coordinateAlias = _stationCoordinateAliases[nameKey];
    final candidates =
        stationIndex[nameKey] ??
        (coordinateAlias == null
            ? const <TransitStation>[]
            : stationIndex[normalizeNetworkStationName(coordinateAlias)] ??
                  const <TransitStation>[]);
    final modeMatches = candidates
        .where((station) => _matchesMode(station, mode))
        .toList(growable: false);
    final matched = modeMatches.length == 1 ? modeMatches.single : null;
    final mappedCoordinate = occurrence == 0
        ? _lineCoordinateFor(lineCoordinates[id], nameKey, coordinateAlias)
        : null;
    final stationsForMode = supplementaryStations[mode];
    final supplementary = occurrence == 0 && stationsForMode != null
        ? stationsForMode[nameKey]
        : null;
    final rawSupplementaryLatitude = supplementary?['lat'];
    final rawSupplementaryLongitude = supplementary?['lng'];
    final supplementaryVerified =
        supplementary?['verified'] == true &&
        rawSupplementaryLatitude is num &&
        rawSupplementaryLongitude is num;
    final supplementaryLatitude = rawSupplementaryLatitude is num
        ? rawSupplementaryLatitude.toDouble()
        : null;
    final supplementaryLongitude = rawSupplementaryLongitude is num
        ? rawSupplementaryLongitude.toDouble()
        : null;
    final supplementaryIsAuthoritative =
        mode != UrbanTransportMode.metro && supplementary != null;
    final latitude = supplementaryIsAuthoritative
        ? supplementaryVerified
              ? supplementaryLatitude
              : null
        : mappedCoordinate?.lat ??
              (supplementaryVerified
                  ? supplementaryLatitude
                  : matched?.hasCoordinates == true
                  ? matched!.lat
                  : null);
    final longitude = supplementaryIsAuthoritative
        ? supplementaryVerified
              ? supplementaryLongitude
              : null
        : mappedCoordinate?.lng ??
              (supplementaryVerified
                  ? supplementaryLongitude
                  : matched?.hasCoordinates == true
                  ? matched!.lng
                  : null);
    final hasOsmCoordinates = supplementaryIsAuthoritative
        ? supplementaryVerified
        : mappedCoordinate != null ||
              supplementaryVerified ||
              matched?.source == DataSource.osm;
    final coordinateSource = hasOsmCoordinates ? 'openstreetmap' : null;
    final supplementaryId = supplementary?['station_id'];
    final supplementarySourceRef = supplementary?['source_ref'];
    stations.add(
      NetworkStation(
        id: occurrence == 0
            ? (supplementaryId is String ? supplementaryId : matched?.id) ??
                  _stableStationId(nameKey)
            : '${_stableStationId(nameKey)}-${occurrence + 1}',
        lineId: id,
        name: rawName.trim(),
        order: stations.length,
        mode: mode,
        lat: latitude,
        lng: longitude,
        lineName: name.trim(),
        lineColor: rawColor as String? ?? colorFallback,
        stationListStatus: null,
        expectedStationCount: rawStations.length,
        coordinateSource: coordinateSource,
        coordinateSourceUrl: coordinateSource == null
            ? null
            : (supplementarySourceRef is String
                  ? supplementarySourceRef
                  : 'https://www.openstreetmap.org/'),
        coordinateSourceRef:
            (supplementarySourceRef is String
                ? supplementarySourceRef
                : null) ??
            (matched?.source == DataSource.osm ? matched?.sourceRef : null),
        isVerified:
            coordinateSource != null && latitude != null && longitude != null,
      ),
    );
  }
  if (stations.length < 2) {
    throw FormatException('Urban transit line "$id" needs two stations.');
  }
  return NetworkLine(
    id: id,
    name: name.trim(),
    color: rawColor as String? ?? colorFallback,
    mode: mode,
    firstTrip: readTime('firstTrip'),
    lastTrip: readTime('lastTrip'),
    peakFrequency: readFrequency('peakFrequency'),
    offPeakFrequency: readFrequency('offPeakFrequency'),
    stationListStatus: rawStationListStatus as String?,
    expectedStationCount: rawExpectedStationCount as int? ?? stations.length,
    stations: List.unmodifiable(stations),
  );
}

Map<UrbanTransportMode, Map<String, Map<String, dynamic>>>
_loadSupplementaryStations(Object? rawModes) {
  if (rawModes is! Map<String, dynamic>) return const {};
  final result = <UrbanTransportMode, Map<String, Map<String, dynamic>>>{};
  for (final mode in UrbanTransportMode.values) {
    final modeData = rawModes[mode.json];
    if (modeData is! Map<String, dynamic> || modeData['stations'] is! List) {
      continue;
    }
    final stations = <String, Map<String, dynamic>>{};
    final duplicateNames = <String>{};
    for (final raw in modeData['stations'] as List) {
      if (raw is! Map<String, dynamic> || raw['name_ar'] is! String) continue;
      final name = normalizeNetworkStationName(raw['name_ar'] as String);
      if (name.isEmpty || stations.containsKey(name)) {
        stations.remove(name);
        duplicateNames.add(name);
        continue;
      }
      if (!duplicateNames.contains(name)) stations[name] = raw;
    }
    result[mode] = stations;
  }
  return result;
}

const _stationCoordinateAliases = <String, String>{
  'انور السادات': 'السادات',
  'جمال عبد الناصر': 'ناصر',
  'احمد عرابي': 'عرابي',
  'القوميه العربيه': 'القومية',
  'كوتسيكا': 'كوتسكا',
  'طره الاسمنت': 'طرا الأسمنت',
  'غمره': 'الغمرة',
  'سانت تريزا': 'سانت تيريزا',
  'الجيزه': 'جيزة',
};

bool _matchesMode(TransitStation station, UrbanTransportMode mode) {
  if (station.types.contains(mode.transportType)) return true;
  return mode == UrbanTransportMode.lrt &&
      station.types.contains(TransportType.electricTrain);
}

String _defaultColor(UrbanTransportMode mode) => switch (mode) {
  UrbanTransportMode.metro => '#1976D2',
  UrbanTransportMode.lrt => '#6A1B9A',
  UrbanTransportMode.monorail => '#00897B',
  UrbanTransportMode.brt => '#EF6C00',
};

String _stableStationId(String normalizedName) =>
    'network-${normalizedName.replaceAll(' ', '-')}';

String urbanStationIdForName(String name) =>
    _stableStationId(normalizeNetworkStationName(name));

String normalizeNetworkStationName(String value) {
  final normalized = value
      .replaceAll(RegExp(r'[\u200E\u200F\u202A-\u202E]'), '')
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي');
  return normalized
      .replaceAll(RegExp(r'^\s*(?:محطه\s+)?(?:مترو\s+)?'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

typedef _StationCoordinate = ({double lat, double lng});

Map<String, Map<String, _StationCoordinate>> _loadLineCoordinates(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic> ||
      decoded['stations'] is! List ||
      decoded['routes'] is! List) {
    throw const FormatException('Invalid mapped urban station coordinates.');
  }
  final stationsById = <String, Map<String, dynamic>>{};
  for (final raw in decoded['stations'] as List) {
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('Invalid mapped urban station.');
    }
    final id = raw['id'];
    if (id is String) stationsById[id] = raw;
  }

  final coordinates = <String, Map<String, _StationCoordinate>>{};
  for (final raw in decoded['routes'] as List) {
    if (raw is! Map<String, dynamic>) continue;
    final lineId = switch (raw['ref']) {
      '1' => 'm1',
      '2' => 'm2',
      '3' => 'm3',
      'LRT' => 'lrt-capital',
      _ => null,
    };
    final directions = raw['directions'];
    if (lineId == null || directions is! List) continue;

    final lineIndex = coordinates.putIfAbsent(
      lineId,
      () => <String, _StationCoordinate>{},
    );
    for (final direction in directions) {
      if (direction is! List) continue;
      for (final stationId in direction) {
        if (stationId is! String) continue;
        final station = stationsById[stationId];
        if (station == null) continue;
        final name = station['name_ar'];
        final lat = station['lat'];
        final lng = station['lng'];
        if (name is! String || lat is! num || lng is! num) continue;
        lineIndex.putIfAbsent(
          normalizeNetworkStationName(name),
          () => (lat: lat.toDouble(), lng: lng.toDouble()),
        );
      }
    }
  }
  return coordinates;
}

_StationCoordinate? _lineCoordinateFor(
  Map<String, _StationCoordinate>? coordinates,
  String stationName,
  String? alias,
) {
  if (coordinates == null) return null;
  final exactKeys = <String>{
    stationName,
    if (alias != null) normalizeNetworkStationName(alias),
  };
  for (final key in exactKeys) {
    final coordinate = coordinates[key];
    if (coordinate != null) return coordinate;
  }

  final partialMatches = coordinates.entries
      .where(
        (entry) =>
            entry.key.length >= 5 &&
            (entry.key.contains(stationName) ||
                stationName.contains(entry.key)),
      )
      .map((entry) => entry.value)
      .toSet();
  return partialMatches.length == 1 ? partialMatches.single : null;
}

void _validateFareBands(List<NetworkFareBand> bands) {
  if (bands.isEmpty || bands.length > 8) {
    throw const FormatException('Too many urban transit fare bands.');
  }
  for (var index = 0; index < bands.length; index++) {
    final band = bands[index];
    if (index > 0) {
      final previous = bands[index - 1];
      if (previous.maxStations == null ||
          band.minStations != previous.maxStations! + 1) {
        throw const FormatException(
          'Urban transit fare bands must be ordered.',
        );
      }
    } else if (band.minStations != 1) {
      throw const FormatException(
        'Urban transit fare bands must start at one station.',
      );
    }
  }
  if (bands.last.maxStations != null) {
    throw const FormatException(
      'The last urban transit fare band must be open.',
    );
  }
}

abstract interface class UrbanTransitNetworkSource {
  Future<UrbanTransitNetworkData> load(UrbanTransitNetworkData local);

  Future<bool> seedMissingData(UrbanTransitNetworkData local);

  Future<void> saveLine(NetworkLine line);

  Future<void> saveLineStations(
    UrbanTransportMode mode,
    String lineId,
    List<NetworkStation> stations,
  );

  Future<void> saveOperatingSettings(
    UrbanTransportMode mode,
    NetworkOperatingSettings settings,
    List<NetworkFareBand> fareBands, {
    required String changedBy,
  });
}

class FirestoreUrbanTransitNetworkService implements UrbanTransitNetworkSource {
  FirestoreUrbanTransitNetworkService(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<UrbanTransitNetworkData> load(UrbanTransitNetworkData local) async {
    final metroLinesFuture = _firestore.collection('metro_lines').get();
    final metroStationsFuture = _firestore.collection('metro_stations').get();
    final lrtStationsFuture = _firestore.collection('lrt_stations').get();
    final monorailStationsFuture = _firestore
        .collection('monorail_stations')
        .get();
    final brtStationsFuture = _firestore.collection('brt_stations').get();
    final markerFuture = _firestore
        .collection('network_metadata')
        .doc('seed')
        .get();
    final settingsFuture = Future.wait(
      UrbanTransportMode.values.map(
        (mode) =>
            _firestore.collection('transport_settings').doc(mode.json).get(),
      ),
    );
    final results = await Future.wait([
      metroLinesFuture,
      metroStationsFuture,
      lrtStationsFuture,
      monorailStationsFuture,
      brtStationsFuture,
      markerFuture,
      settingsFuture,
    ]);

    final metroLinesSnapshot =
        results[0] as QuerySnapshot<Map<String, dynamic>>;
    final stationSnapshots =
        <UrbanTransportMode, QuerySnapshot<Map<String, dynamic>>>{
          UrbanTransportMode.metro:
              results[1] as QuerySnapshot<Map<String, dynamic>>,
          UrbanTransportMode.lrt:
              results[2] as QuerySnapshot<Map<String, dynamic>>,
          UrbanTransportMode.monorail:
              results[3] as QuerySnapshot<Map<String, dynamic>>,
          UrbanTransportMode.brt:
              results[4] as QuerySnapshot<Map<String, dynamic>>,
        };
    final marker = results[5] as DocumentSnapshot<Map<String, dynamic>>;
    final settingsSnapshots =
        results[6] as List<DocumentSnapshot<Map<String, dynamic>>>;
    final isSeeded = marker.data()?['status'] == 'complete';
    final remoteLines = metroLinesSnapshot.docs
        .map((document) => _lineFromFirestore(document.id, document.data()))
        .toList(growable: false);
    final remoteStations = <UrbanTransportMode, List<NetworkStation>>{};
    for (final mode in UrbanTransportMode.values) {
      final snapshot = stationSnapshots[mode]!;
      if (snapshot.docs.isNotEmpty || isSeeded) {
        remoteStations[mode] = snapshot.docs
            .map(
              (document) => NetworkStation.fromFirestore(mode, document.data()),
            )
            .toList(growable: false);
      }
    }
    final fareBands = <UrbanTransportMode, List<NetworkFareBand>>{};
    final operatingSettings = <UrbanTransportMode, NetworkOperatingSettings>{};
    for (var index = 0; index < UrbanTransportMode.values.length; index++) {
      final mode = UrbanTransportMode.values[index];
      final document = settingsSnapshots[index];
      if (!document.exists) continue;
      final data = document.data()!;
      if (data['isVerified'] != true) continue;
      final rawBands = data['fareBands'];
      if (rawBands is List) {
        final bands = rawBands
            .map((item) {
              if (item is! Map<String, dynamic>) {
                throw FormatException(
                  'Invalid fare band in transport_settings/${mode.json}.',
                );
              }
              return NetworkFareBand.fromJson(item);
            })
            .toList(growable: false);
        _validateFareBands(bands);
        fareBands[mode] = bands;
      }
      operatingSettings[mode] = NetworkOperatingSettings(
        firstTrip: _optionalString(data['firstTrip']),
        lastTrip: _optionalString(data['lastTrip']),
        peakFrequency: _optionalInt(data['frequencyPeakMin']),
        offPeakFrequency: _optionalInt(data['frequencyOffpeakMin']),
      );
    }
    return local.withFirestoreData(
      metroLines: metroLinesSnapshot.docs.isEmpty && !isSeeded
          ? const []
          : remoteLines,
      stations: remoteStations,
      fares: fareBands,
      settings: operatingSettings,
    );
  }

  @override
  Future<bool> seedMissingData(UrbanTransitNetworkData local) async {
    final markerRef = _firestore.collection('network_metadata').doc('seed');
    final marker = await markerRef.get();
    if (marker.data()?['status'] == 'complete') return false;

    final stationCatalog = await _firestore.collection('stations').get();
    final resolved = _resolveCatalogStations(
      local,
      stationCatalog.docs
          .where((document) => !_isHiddenCatalogStation(document.data()))
          .toList(growable: false),
    );
    final canonicalStations = <String, _CanonicalStation>{};
    final membershipLines = <String, Set<String>>{};
    final modeByCanonical = <String, Set<String>>{};
    for (final line in resolved.lines) {
      for (final station in line.stations) {
        membershipLines.putIfAbsent(station.id, () => <String>{}).add(line.id);
        modeByCanonical
            .putIfAbsent(station.id, () => <String>{})
            .add(line.mode.json);
        canonicalStations.putIfAbsent(
          station.id,
          () => _CanonicalStation(
            id: station.id,
            name: station.name,
            lat: station.lat,
            lng: station.lng,
            existing: resolved.existingById[station.id],
          ),
        );
      }
    }

    for (final line in resolved.lines.where(
      (item) => item.mode == UrbanTransportMode.metro,
    )) {
      final data = line.toFirestore();
      final reference = _firestore.collection('metro_lines').doc(line.id);
      final existing = await reference.get();
      if (existing.exists) continue;
      await reference.set(data);
    }

    for (final mode in UrbanTransportMode.values) {
      final collection = _firestore.collection(mode.stationsCollection);
      final existing = await collection.get();
      final byLineAndName =
          <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
      final byDocumentId =
          <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
      for (final document in existing.docs) {
        byDocumentId[document.id] = document;
        final data = document.data();
        final lineId = data['lineId'];
        final name = data['name'];
        if (lineId is String && name is String) {
          byLineAndName['$lineId|${normalizeNetworkStationName(name)}'] =
              document;
        }
      }
      final batch = _firestore.batch();
      var writeCount = 0;
      for (final line in resolved.lines.where((item) => item.mode == mode)) {
        for (final station in line.stations) {
          final existingDocument =
              byLineAndName['${line.id}|${normalizeNetworkStationName(station.name)}'];
          if (existingDocument != null) continue;
          final conflictingDocument = byDocumentId[station.documentId];
          if (conflictingDocument != null) {
            final conflictingData = conflictingDocument.data();
            final conflictingName = conflictingData['name'];
            if (conflictingData['lineId'] != line.id ||
                conflictingName is! String ||
                normalizeNetworkStationName(conflictingName) !=
                    normalizeNetworkStationName(station.name)) {
              throw StateError(
                'Cannot seed ${station.documentId}: an existing station '
                'document has different route data.',
              );
            }
            continue;
          }
          batch.set(collection.doc(station.documentId), station.toFirestore());
          writeCount++;
          if (writeCount == 400) {
            await batch.commit();
            writeCount = 0;
          }
        }
      }
      if (writeCount > 0) await batch.commit();
    }

    await _upsertCanonicalStations(
      canonicalStations.values.toList(growable: false),
      membershipLines,
      modeByCanonical,
      resolved.ambiguousIds,
    );

    for (final mode in UrbanTransportMode.values) {
      final reference = _firestore
          .collection('transport_settings')
          .doc(mode.json);
      final existing = await reference.get();
      if (existing.exists) continue;
      final bands = local.faresFor(mode);
      final defaultPrice = bands.isEmpty ? 0.0 : bands.first.priceEgp;
      await reference.set({
        'transportType': mode.json,
        'priceEgp': defaultPrice,
        'firstTrip': null,
        'lastTrip': null,
        'frequencyPeakMin': null,
        'frequencyOffpeakMin': null,
        'fareBands': bands.map((band) => band.toJson()).toList(),
        'lastUpdated': FieldValue.serverTimestamp(),
        'updatedBy': 'seed',
      });
    }

    await markerRef.set({
      'status': 'complete',
      'datasetVersion': 1,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    debugPrint(
      'Urban transit seed completed: ${resolved.lines.length} lines, '
      '${canonicalStations.length} canonical stations.',
    );
    return true;
  }

  _ResolvedNetwork _resolveCatalogStations(
    UrbanTransitNetworkData local,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> catalog,
  ) {
    final byName =
        <String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>{};
    for (final document in catalog) {
      final data = document.data();
      final name = data['name_ar'] ?? data['nameAr'] ?? data['name'];
      if (name is String && name.trim().isNotEmpty) {
        byName
            .putIfAbsent(normalizeNetworkStationName(name), () => [])
            .add(document);
      }
    }
    final existingById =
        <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
    final ambiguousIds = <String>{};
    final lines = local.lines
        .map((line) {
          final nameCounts = <String, int>{};
          for (final station in line.stations) {
            final key = normalizeNetworkStationName(station.name);
            nameCounts.update(
              key,
              (previousCount) => previousCount + 1,
              ifAbsent: () => 1,
            );
          }
          final stations = line.stations
              .map((station) {
                final nameKey = normalizeNetworkStationName(station.name);
                final matches = nameCounts[nameKey] == 1
                    ? byName[nameKey] ??
                          const <QueryDocumentSnapshot<Map<String, dynamic>>>[]
                    : const <QueryDocumentSnapshot<Map<String, dynamic>>>[];
                final modeMatches = matches
                    .where(
                      (document) => _catalogHasMode(document.data(), line.mode),
                    )
                    .toList(growable: false);
                final selected = modeMatches.length == 1
                    ? modeMatches.single
                    : null;
                if (selected == null) {
                  if (matches.length > 1) ambiguousIds.add(station.id);
                  return station;
                }
                final id = selected.id;
                existingById[id] = selected;
                final data = selected.data();
                final lat = data['lat'] ?? data['latitude'];
                final lng = data['lng'] ?? data['longitude'];
                return NetworkStation(
                  id: id,
                  lineId: station.lineId,
                  name: station.name,
                  order: station.order,
                  mode: station.mode,
                  lat: station.lat ?? (lat is num ? lat.toDouble() : null),
                  lng: station.lng ?? (lng is num ? lng.toDouble() : null),
                );
              })
              .toList(growable: false);
          return NetworkLine(
            id: line.id,
            name: line.name,
            color: line.color,
            mode: line.mode,
            firstTrip: line.firstTrip,
            lastTrip: line.lastTrip,
            peakFrequency: line.peakFrequency,
            offPeakFrequency: line.offPeakFrequency,
            stationListStatus: line.stationListStatus,
            stations: List.unmodifiable(stations),
          );
        })
        .toList(growable: false);
    return _ResolvedNetwork(
      UrbanTransitNetworkData(
        lines: List.unmodifiable(lines),
        fareBands: local.fareBands,
        operatingSettings: local.operatingSettings,
      ),
      existingById,
      ambiguousIds,
    );
  }

  Future<void> _upsertCanonicalStations(
    List<_CanonicalStation> stations,
    Map<String, Set<String>> lineIds,
    Map<String, Set<String>> modes,
    Set<String> ambiguousIds,
  ) async {
    for (var start = 0; start < stations.length; start += 400) {
      final batch = _firestore.batch();
      for (final station in stations.skip(start).take(400)) {
        final reference = _firestore.collection('stations').doc(station.id);
        final existing = station.existing;
        if (existing != null) {
          batch.update(reference, {
            'types': FieldValue.arrayUnion(modes[station.id]!.toList()),
            'transportTypes': FieldValue.arrayUnion(
              modes[station.id]!.toList(),
            ),
            'lineIds': FieldValue.arrayUnion(lineIds[station.id]!.toList()),
            'updatedAt': FieldValue.serverTimestamp(),
          });
          continue;
        }
        if (ambiguousIds.contains(station.id)) continue;
        final stationModes = modes[station.id]!.toList(growable: false);
        final stationLines = lineIds[station.id]!.toList(growable: false);
        batch.set(reference, {
          'name': station.name,
          'name_ar': station.name,
          'lineId': stationLines.first,
          'lineIds': stationLines,
          'order': 0,
          'lat': station.lat,
          'lng': station.lng,
          'types': stationModes,
          'transportType': stationModes.first,
          'transportTypes': stationModes,
          'isActive': true,
          'coord_pending': station.lat == null || station.lng == null,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }
  }

  @override
  Future<void> saveLine(NetworkLine line) async {
    if (line.mode != UrbanTransportMode.metro) {
      throw ArgumentError.value(
        line.mode,
        'line.mode',
        'Only metro lines persist here.',
      );
    }
    await _firestore
        .collection('metro_lines')
        .doc(line.id)
        .set(line.toFirestore());
  }

  @override
  Future<void> saveLineStations(
    UrbanTransportMode mode,
    String lineId,
    List<NetworkStation> stations,
  ) async {
    if (stations.map((station) => station.id).toSet().length !=
        stations.length) {
      throw ArgumentError('A line cannot contain duplicate station IDs.');
    }
    final collection = _firestore.collection(mode.stationsCollection);
    final existing = await collection.get();
    final current = existing.docs
        .where((document) => document.data()['lineId'] == lineId)
        .toList(growable: false);
    final catalog = await _firestore.collection('stations').get();
    final resolved = _resolveEditableStations(
      mode,
      lineId,
      stations,
      catalog.docs
          .where((document) => !_isHiddenCatalogStation(document.data()))
          .toList(growable: false),
    );
    final wantedDocIds = resolved.stations
        .map((station) => station.documentId)
        .toSet();
    final batch = _firestore.batch();
    for (final document in current) {
      if (!wantedDocIds.contains(document.id)) batch.delete(document.reference);
    }
    for (var index = 0; index < resolved.stations.length; index++) {
      final station = resolved.stations[index];
      final ordered = NetworkStation(
        id: station.id,
        lineId: lineId,
        name: station.name.trim(),
        order: index,
        mode: mode,
        lat: station.lat,
        lng: station.lng,
      );
      batch.set(collection.doc(ordered.documentId), ordered.toFirestore());
    }
    await batch.commit();

    final membershipLines = <String, Set<String>>{};
    final modes = <String, Set<String>>{};
    final canonical = <String, _CanonicalStation>{};
    for (final station in resolved.stations) {
      membershipLines.putIfAbsent(station.id, () => <String>{}).add(lineId);
      modes.putIfAbsent(station.id, () => <String>{}).add(mode.json);
      canonical.putIfAbsent(
        station.id,
        () => _CanonicalStation(
          id: station.id,
          name: station.name,
          lat: station.lat,
          lng: station.lng,
          existing: resolved.existingById[station.id],
        ),
      );
    }
    await _upsertCanonicalStations(
      canonical.values.toList(growable: false),
      membershipLines,
      modes,
      resolved.ambiguousIds,
    );

    final stillPresentInMode = resolved.stations
        .map((station) => station.id)
        .toSet();
    final rowsInOtherLines = existing.docs.where(
      (document) => document.data()['lineId'] != lineId,
    );
    final usedByOtherLine = rowsInOtherLines
        .map((document) => document.data()['id'])
        .whereType<String>()
        .toSet();
    for (final document in current) {
      final oldId = document.data()['id'];
      if (oldId is! String ||
          stillPresentInMode.contains(oldId) ||
          usedByOtherLine.contains(oldId) ||
          resolved.ambiguousIds.contains(oldId)) {
        continue;
      }
      final oldStation = catalog.docs
          .where((item) => item.id == oldId)
          .firstOrNull;
      if (oldStation == null) continue;
      await oldStation.reference.update({
        'lineIds': FieldValue.arrayRemove([lineId]),
        'types': FieldValue.arrayRemove([mode.json]),
        'transportTypes': FieldValue.arrayRemove([mode.json]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  _EditableStations _resolveEditableStations(
    UrbanTransportMode mode,
    String lineId,
    List<NetworkStation> stations,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> catalog,
  ) {
    final byName =
        <String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>{};
    for (final document in catalog) {
      final data = document.data();
      final name = data['name_ar'] ?? data['nameAr'] ?? data['name'];
      if (name is String && name.trim().isNotEmpty) {
        byName
            .putIfAbsent(normalizeNetworkStationName(name), () => [])
            .add(document);
      }
    }
    final existingById =
        <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
    final ambiguousIds = <String>{};
    final resolved = <NetworkStation>[];
    final nameCounts = <String, int>{};
    for (final station in stations) {
      final key = normalizeNetworkStationName(station.name);
      nameCounts.update(
        key,
        (previousCount) => previousCount + 1,
        ifAbsent: () => 1,
      );
    }
    for (var index = 0; index < stations.length; index++) {
      final station = stations[index];
      final nameKey = normalizeNetworkStationName(station.name);
      final matches = nameCounts[nameKey] == 1
          ? byName[nameKey] ??
                const <QueryDocumentSnapshot<Map<String, dynamic>>>[]
          : const <QueryDocumentSnapshot<Map<String, dynamic>>>[];
      final modeMatches = matches
          .where((document) => _catalogHasMode(document.data(), mode))
          .toList(growable: false);
      final selected = modeMatches.length == 1 ? modeMatches.single : null;
      if (selected == null && matches.length > 1) {
        ambiguousIds.add(station.id);
      }
      final data = selected?.data();
      final canonicalId = selected?.id ?? station.id;
      if (selected != null) existingById[canonicalId] = selected;
      final lat = data?['lat'] ?? data?['latitude'];
      final lng = data?['lng'] ?? data?['longitude'];
      resolved.add(
        NetworkStation(
          id: canonicalId,
          lineId: lineId,
          name: station.name.trim(),
          order: index,
          mode: mode,
          lat: station.lat ?? (lat is num ? lat.toDouble() : null),
          lng: station.lng ?? (lng is num ? lng.toDouble() : null),
        ),
      );
    }
    return _EditableStations(resolved, existingById, ambiguousIds);
  }

  @override
  Future<void> saveOperatingSettings(
    UrbanTransportMode mode,
    NetworkOperatingSettings settings,
    List<NetworkFareBand> fareBands, {
    required String changedBy,
  }) async {
    _validateFareBands(fareBands);
    final reference = _firestore
        .collection('transport_settings')
        .doc(mode.json);
    final existing = await reference.get();
    final current = existing.data() ?? const <String, dynamic>{};
    final payload = <String, Object?>{
      'transportType': mode.json,
      'priceEgp': fareBands.first.priceEgp,
      'firstTrip': settings.firstTrip,
      'lastTrip': settings.lastTrip,
      'frequencyPeakMin': settings.peakFrequency,
      'frequencyOffpeakMin': settings.offPeakFrequency,
      'fareBands': fareBands.map((band) => band.toJson()).toList(),
      'lastUpdated': FieldValue.serverTimestamp(),
      'updatedBy': changedBy,
    };
    if (current['priceEgp'] is num && fareBands.isEmpty) {
      payload['priceEgp'] = current['priceEgp'];
    }
    await reference.set(payload);
  }
}

class _ResolvedNetwork {
  const _ResolvedNetwork(this.data, this.existingById, this.ambiguousIds);

  final UrbanTransitNetworkData data;
  final Map<String, QueryDocumentSnapshot<Map<String, dynamic>>> existingById;
  final Set<String> ambiguousIds;

  List<NetworkLine> get lines => data.lines;
}

bool _isHiddenCatalogStation(Map<String, dynamic> data) =>
    data['is_hidden'] == true || data['isHidden'] == true;

class _EditableStations {
  const _EditableStations(this.stations, this.existingById, this.ambiguousIds);

  final List<NetworkStation> stations;
  final Map<String, QueryDocumentSnapshot<Map<String, dynamic>>> existingById;
  final Set<String> ambiguousIds;
}

class _CanonicalStation {
  const _CanonicalStation({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.existing,
  });

  final String id;
  final String name;
  final double? lat;
  final double? lng;
  final QueryDocumentSnapshot<Map<String, dynamic>>? existing;
}

NetworkLine _lineFromFirestore(String documentId, Map<String, dynamic> data) {
  final id = data['id'] ?? documentId;
  final name = data['name'];
  final color = data['color'];
  final isVerified = data['isVerified'] == true;
  final firstTrip = isVerified ? _optionalString(data['firstTrip']) : null;
  final lastTrip = isVerified ? _optionalString(data['lastTrip']) : null;
  final peak = isVerified ? _optionalInt(data['peakFrequency']) : null;
  final offPeak = isVerified ? _optionalInt(data['offPeakFrequency']) : null;
  if (id is! String ||
      id != documentId ||
      name is! String ||
      name.trim().isEmpty ||
      name.length > 120 ||
      color is! String ||
      !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(color) ||
      (firstTrip != null &&
          !RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(firstTrip)) ||
      (lastTrip != null &&
          !RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(lastTrip)) ||
      (peak != null && (peak < 1 || peak > 180)) ||
      (offPeak != null && (offPeak < 1 || offPeak > 180))) {
    throw FormatException('Invalid metro_lines/$documentId document.');
  }
  return NetworkLine(
    id: id,
    name: name,
    color: color,
    mode: UrbanTransportMode.metro,
    stations: const [],
    firstTrip: firstTrip,
    lastTrip: lastTrip,
    peakFrequency: peak,
    offPeakFrequency: offPeak,
  );
}

String? _optionalString(Object? value) {
  if (value == null) return null;
  if (value is String) return value;
  throw const FormatException('Expected an optional string value.');
}

int? _optionalInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  throw const FormatException('Expected an optional integer value.');
}

bool _catalogHasMode(Map<String, dynamic> data, UrbanTransportMode mode) {
  final values = <Object?>[
    data['transportType'],
    if (data['types'] is List) ...(data['types'] as List),
    if (data['transportTypes'] is List) ...(data['transportTypes'] as List),
  ];
  return values.any((value) {
    if (value is! String) return false;
    final normalized = value.trim().toLowerCase();
    return normalized == mode.json ||
        (mode == UrbanTransportMode.lrt &&
            (normalized == 'electric_train' || normalized == 'electrictrain'));
  });
}
