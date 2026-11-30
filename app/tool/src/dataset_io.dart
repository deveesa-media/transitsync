// Shared helpers for the data tools (no Flutter needed).
// Reads / merges / validates / writes assets/data/transit_data.json.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:app/core/utils/egypt_transit_regions.dart';

typedef Json = Map<String, dynamic>;

final RegExp _arabic = RegExp(r'[\u0621-\u064A]');
final RegExp _arabicStationName = RegExp(
  r'^[\u0621-\u064A\u064B-\u065F\u0670\u0671\u0640\s(),،.\-]+$',
);
final RegExp _stationNameFormatCharacters = RegExp(
  r'[\u200E\u200F\u202A-\u202E\u2066-\u2069]',
);
final RegExp _stationNamePunctuation = RegExp(
  r'[\p{P}\p{Z}\p{M}]',
  unicode: true,
);

bool hasArabic(String text) => _arabic.hasMatch(text);

String _cleanArabicStationName(String value) => value
    .replaceAll(_stationNameFormatCharacters, '')
    .replaceAll('\u06A9', '\u0643')
    .trim();

bool _isArabicStationName(String value) {
  final candidate = _cleanArabicStationName(value);
  return candidate.isNotEmpty &&
      !candidate.runes.any((rune) => rune < 0x20 || rune == 0x7f) &&
      _arabicStationName.hasMatch(candidate);
}

String _normalizedStationName(String value) => _cleanArabicStationName(value)
    .toLowerCase()
    .replaceAll(_stationNamePunctuation, '')
    .replaceAll('\u0640', '')
    .replaceAll(RegExp(r'[أإآ]'), 'ا')
    .replaceAll('ى', 'ي');

String _stationNameKey(Json station) =>
    '${station['country']}|'
    '${_normalizedStationName(station['governorate'] as String? ?? '')}|'
    '${_normalizedStationName(station['name_ar'] as String? ?? '')}';

int _sourceRank(Json station) => switch (station['source']) {
  'official' => 0,
  'open_data' => 1,
  'osm' => 2,
  _ => 3,
};

double _distanceMeters(Json first, Json second) {
  const earthRadiusMeters = 6371000.0;
  final firstLat = (first['lat'] as num).toDouble() * math.pi / 180;
  final secondLat = (second['lat'] as num).toDouble() * math.pi / 180;
  final latitudeDelta = secondLat - firstLat;
  final longitudeDelta =
      ((second['lng'] as num).toDouble() - (first['lng'] as num).toDouble()) *
      math.pi /
      180;
  final haversine =
      math.pow(math.sin(latitudeDelta / 2), 2) +
      math.cos(firstLat) *
          math.cos(secondLat) *
          math.pow(math.sin(longitudeDelta / 2), 2);
  return 2 *
      earthRadiusMeters *
      math.asin(math.sqrt(math.min(1.0, haversine)));
}

bool _isPlaceholderStationName(String value) {
  final candidate = value.trim().toLowerCase();
  const genericArabicNames = {
    'محطة القطار',
    'محطة الحافلات',
    'محطة القطار السريع',
  };
  return candidate.isNotEmpty &&
      (candidate == 'null' ||
          candidate.contains('unnamed') ||
          candidate.contains('?') ||
          candidate.contains('؟') ||
          genericArabicNames.contains(candidate) ||
          RegExp(
            r'^(?:(?:train\s+)?station\s*#?\s*\d+)$',
            caseSensitive: false,
          ).hasMatch(candidate));
}

/// "El-Maadi Station #2" -> "el-maadi-station-2" (only a-z, 0-9, "-").
String slug(String text) {
  final lower = text.toLowerCase();
  final cleaned = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
  final trimmed = cleaned.replaceAll(RegExp(r'^-+|-+$'), '');
  return trimmed.isEmpty ? 'x' : trimmed;
}

/// Reads a CSV file line by line (GTFS style). Handles quotes and BOM.
Stream<Map<String, String>> readCsv(File file) async* {
  final lines = file
      .openRead()
      .transform(utf8.decoder)
      .transform(const LineSplitter());
  List<String>? header;
  await for (final raw in lines) {
    final line = raw.replaceFirst('\uFEFF', '');
    if (line.trim().isEmpty) continue;
    final cells = parseCsvLine(line);
    if (header == null) {
      header = cells.map((c) => c.trim()).toList();
      continue;
    }
    final row = <String, String>{};
    for (var i = 0; i < header.length && i < cells.length; i++) {
      row[header[i]] = cells[i].trim();
    }
    yield row;
  }
}

List<String> parseCsvLine(String line) {
  final cells = <String>[];
  final buffer = StringBuffer();
  var inQuotes = false;
  for (var i = 0; i < line.length; i++) {
    final char = line[i];
    if (inQuotes) {
      if (char == '"') {
        if (i + 1 < line.length && line[i + 1] == '"') {
          buffer.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        buffer.write(char);
      }
    } else if (char == '"') {
      inQuotes = true;
    } else if (char == ',') {
      cells.add(buffer.toString());
      buffer.clear();
    } else {
      buffer.write(char);
    }
  }
  cells.add(buffer.toString());
  return cells;
}

Json emptyDataset() => <String, dynamic>{
  'meta': <String, dynamic>{
    'schema_version': '1.1.1',
    'dataset_id': 'transitsync-transit-data',
    'generated_at': '',
    'generator': '',
    'sources': <dynamic>[],
    'counts': <String, dynamic>{'stations': 0, 'lines': 0, 'routes': 0},
  },
  'stations': <dynamic>[],
  'lines': <dynamic>[],
  'routes': <dynamic>[],
};

Json loadDataset(String path) {
  final file = File(path);
  if (!file.existsSync()) return emptyDataset();
  return jsonDecode(file.readAsStringSync()) as Json;
}

void writeDataset(String path, Json data) {
  final file = File(path)..createSync(recursive: true);
  file.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(data)}\n',
  );
}

bool _fromSource(Json item, String sourceId) {
  final ref = item['source_ref'];
  return ref is String && (ref == sourceId || ref.startsWith('$sourceId:'));
}

/// Replaces everything this source wrote before, then adds the new items.
/// Items whose id already belongs to ANOTHER source are skipped (first wins).
/// Returns how many items were skipped for that reason.
int mergeSource(
  Json data, {
  required Json sourceInfo,
  required List<Json> stations,
  required List<Json> lines,
  required List<Json> routes,
}) {
  final sourceId = sourceInfo['id'] as String;
  final meta = data['meta'] as Json;
  final retrievedAt = sourceInfo['retrieved_at'] as String;

  List<Json> kept(String key) => (data[key] as List<dynamic>)
      .cast<Json>()
      .where((item) => !_fromSource(item, sourceId))
      .toList();

  final keptStations = kept('stations');
  final keptLines = kept('lines');
  final keptRoutes = kept('routes');

  var skipped = 0;
  List<Json> add(List<Json> existing, List<Json> incoming) {
    final ids = existing.map((e) => e['id'] as String).toSet();
    final result = [...existing];
    for (final item in incoming) {
      if (ids.add(item['id'] as String)) {
        result.add(item);
      } else {
        skipped++;
      }
    }
    return result;
  }

  final normalizedStations = <Json>[];
  for (final station in stations) {
    final nameAr = _cleanArabicStationName(
      station['name_ar'] as String? ?? '',
    );
    final nameEn = station['name_en'] as String? ?? '';
    final city = station['city'] as String? ?? '';
    final country = station['country'] as String? ?? '';
    final governorate = egyptGovernorateName(
      country,
      city,
      nameAr: nameAr,
      nameEn: nameEn,
    );
    if (!_isArabicStationName(nameAr) ||
        _isPlaceholderStationName(nameAr) ||
        _isPlaceholderStationName(nameEn) ||
        governorate == null) {
      continue;
    }
    normalizedStations.add({
      ...station,
      'name_ar': nameAr,
      'governorate': governorate,
      'last_updated': retrievedAt,
    });
  }
  final candidates = add(keptStations, normalizedStations);
  final newLines = add(keptLines, lines);
  final newRoutes = add(keptRoutes, routes);
  final endpointAnchors = <String, List<Json>>{};
  void addEndpointAnchor(String stationId, dynamic point) {
    if (point is! List || point.length != 2 || point.any((value) => value is! num)) {
      return;
    }
    endpointAnchors
        .putIfAbsent(stationId, () => [])
        .add({'lat': point[0], 'lng': point[1]});
  }

  for (final line in newLines) {
    final stationIds = (line['station_ids'] as List<dynamic>)
        .whereType<String>()
        .toList();
    final shape = line['shape'];
    if (stationIds.isEmpty || shape is! List || shape.isEmpty) continue;
    addEndpointAnchor(stationIds.first, shape.first);
    addEndpointAnchor(stationIds.last, shape.last);
  }

  final stationGroups = <String, List<Json>>{};
  for (final station in candidates) {
    final nameAr = _cleanArabicStationName(
      station['name_ar'] as String? ?? '',
    );
    if (!_isArabicStationName(nameAr) ||
        _isPlaceholderStationName(nameAr) ||
        _isPlaceholderStationName(station['name_en'] as String? ?? '')) {
      continue;
    }
    final normalizedStation = <String, dynamic>{
      ...station,
      'name_ar': nameAr,
    };
    stationGroups
        .putIfAbsent(_stationNameKey(normalizedStation), () => [])
        .add(normalizedStation);
  }

  final newStations = <Json>[];
  final stationAliases = <String, String>{};
  for (final group in stationGroups.values) {
    final anchors = [
      for (final station in group)
        ...?endpointAnchors[station['id'] as String],
    ];
    double geometryDistance(Json station) => anchors.fold(
      0,
      (total, anchor) => total + _distanceMeters(station, anchor),
    );
    group.sort((first, second) {
      if (anchors.isNotEmpty) {
        final geometryOrder = geometryDistance(first).compareTo(
          geometryDistance(second),
        );
        if (geometryOrder != 0) return geometryOrder;
      }
      final sourceOrder = _sourceRank(first).compareTo(_sourceRank(second));
      return sourceOrder != 0
          ? sourceOrder
          : (first['id'] as String).compareTo(second['id'] as String);
    });
    final canonical = Map<String, dynamic>.from(group.first);
    final canonicalId = canonical['id'] as String;
    final types = <String>{
      ...((canonical['types'] as List<dynamic>?) ?? const []).cast<String>(),
    };
    for (final station in group) {
      final stationId = station['id'] as String;
      stationAliases[stationId] = canonicalId;
      if (_distanceMeters(canonical, station) < 100) {
        types.addAll(
          ((station['types'] as List<dynamic>?) ?? const []).cast<String>(),
        );
      }
      if ((canonical['name_en'] as String? ?? '').trim().isEmpty &&
          (station['name_en'] as String? ?? '').trim().isNotEmpty) {
        canonical['name_en'] = station['name_en'];
      }
    }
    canonical['types'] = types.toList();
    newStations.add(canonical);
  }

  int byId(Json a, Json b) => (a['id'] as String).compareTo(b['id'] as String);
  newStations.sort(byId);

  for (final line in newLines) {
    final stationIds = <String>{};
    line['station_ids'] = (line['station_ids'] as List<dynamic>)
        .whereType<String>()
        .map((id) => stationAliases[id])
        .whereType<String>()
        .where(stationIds.add)
        .toList();
  }
  newLines.removeWhere(
    (line) => (line['station_ids'] as List<dynamic>).length < 2,
  );
  final lineIds = newLines.map((l) => l['id'] as String).toSet();
  for (final route in newRoutes) {
    route['from_station_id'] =
        stationAliases[route['from_station_id'] as String?];
    route['to_station_id'] =
        stationAliases[route['to_station_id'] as String?];
  }
  newRoutes.removeWhere(
    (r) =>
        r['from_station_id'] is! String ||
        r['to_station_id'] is! String ||
        (r['line_id'] != null && !lineIds.contains(r['line_id'])),
  );

  newLines.sort(byId);
  newRoutes.sort(byId);

  final sources =
      (meta['sources'] as List<dynamic>)
          .cast<Json>()
          .where((s) => s['id'] != sourceId)
          .toList()
        ..add(sourceInfo)
        ..sort(byId);

  data['stations'] = newStations;
  data['lines'] = newLines;
  data['routes'] = newRoutes;
  meta['sources'] = sources;
  meta['generated_at'] = DateTime.now().toUtc().toIso8601String();
  meta['counts'] = <String, dynamic>{
    'stations': newStations.length,
    'lines': newLines.length,
    'routes': newRoutes.length,
  };
  return skipped;
}

/// Same rules as DATA_CONTRACT.md section 8. Returns the problems found.
List<String> validateDataset(Json data) {
  final problems = <String>[];
  final stations = (data['stations'] as List<dynamic>).cast<Json>();
  final lines = (data['lines'] as List<dynamic>).cast<Json>();
  final routes = (data['routes'] as List<dynamic>).cast<Json>();
  final sources = ((data['meta'] as Json)['sources'] as List<dynamic>)
      .cast<Json>()
      .map((s) => s['id'] as String)
      .toSet();

  void unique(String name, List<Json> items) {
    final seen = <String>{};
    for (final item in items) {
      if (!seen.add(item['id'] as String)) {
        problems.add('duplicate $name id: ${item['id']}');
      }
    }
  }

  unique('station', stations);
  unique('line', lines);
  unique('route', routes);

  final stationIds = stations.map((s) => s['id'] as String).toSet();
  final stationNames = <String, String>{};
  for (final s in stations) {
    final ar = _cleanArabicStationName((s['name_ar'] as String?) ?? '');
    final en = (s['name_en'] as String?) ?? '';
    final city = (s['city'] as String?) ?? '';
    final country = (s['country'] as String?) ?? '';
    final governorate = (s['governorate'] as String?) ?? '';
    final lastUpdated = (s['last_updated'] as String?) ?? '';
    if (!_isArabicStationName(ar) ||
        _isPlaceholderStationName(ar) ||
        _isPlaceholderStationName(en)) {
      problems.add('station without a real Arabic name: ${s['id']}');
    }
    final stationNameKey = _stationNameKey(s);
    final previousStationId = stationNames[stationNameKey];
    if (previousStationId != null) {
      problems.add(
        'duplicate station name in governorate: $previousStationId and ${s['id']}',
      );
    } else {
      stationNames[stationNameKey] = s['id'] as String;
    }
    if (egyptGovernorateName(country, city, nameAr: ar, nameEn: en) !=
        governorate) {
      problems.add('station without a valid governorate: ${s['id']}');
    }
    if (DateTime.tryParse(lastUpdated) == null) {
      problems.add('station without a valid last_updated: ${s['id']}');
    }
    if ((s['types'] as List<dynamic>?)?.isEmpty ?? true) {
      problems.add('station without a transport type: ${s['id']}');
    }
    final lat = (s['lat'] as num).toDouble();
    final lng = (s['lng'] as num).toDouble();
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      problems.add('bad coordinates: ${s['id']}');
    }
  }
  for (final l in lines) {
    final ids = (l['station_ids'] as List<dynamic>).cast<String>();
    if (ids.length < 2) {
      problems.add('line with fewer than 2 stations: ${l['id']}');
    }
    for (final id in ids) {
      if (!stationIds.contains(id)) {
        problems.add('${l['id']} points to missing station $id');
      }
    }
  }
  for (final item in [...stations, ...lines, ...routes]) {
    final ref = item['source_ref'];
    if (ref is String && !sources.contains(ref.split(':').first)) {
      problems.add('${item['id']}: source_ref "$ref" is not in meta.sources');
    }
  }
  final forbidden = RegExp('demo|mock|fake|dummy|sample', caseSensitive: false);
  if (forbidden.hasMatch(jsonEncode(data))) {
    problems.add('the file contains demo / mock / fake / dummy / sample text');
  }
  return problems;
}

String today() => DateTime.now().toUtc().toIso8601String().substring(0, 10);

/// Tiny `--key value` / `--flag` parser.
Map<String, String> parseArgs(List<String> args) {
  final result = <String, String>{};
  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (!arg.startsWith('--')) continue;
    final key = arg.substring(2);
    final hasValue = i + 1 < args.length && !args[i + 1].startsWith('--');
    result[key] = hasValue ? args[++i] : 'true';
  }
  return result;
}

void printSummary(Json data, List<String> problems) {
  final counts = (data['meta'] as Json)['counts'];
  stdout.writeln('File now has: $counts');
  if (problems.isEmpty) {
    stdout.writeln('Contract check: OK');
  } else {
    stdout.writeln('Contract check: ${problems.length} problem(s)');
    for (final p in problems.take(20)) {
      stdout.writeln('  - $p');
    }
  }
}
