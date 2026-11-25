// Shared helpers for the data tools (no Flutter needed).
// Reads / merges / validates / writes assets/data/transit_data.json.
import 'dart:convert';
import 'dart:io';

typedef Json = Map<String, dynamic>;

final RegExp _arabic = RegExp(r'[\u0600-\u06FF]');

bool hasArabic(String text) => _arabic.hasMatch(text);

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
        'schema_version': '1.0.0',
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
  file.writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(data)}\n');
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

  final newStations = add(keptStations, stations);
  final newLines = add(keptLines, lines);
  final newRoutes = add(keptRoutes, routes);

  // A line or route may only point to stations that exist.
  final stationIds = newStations.map((s) => s['id'] as String).toSet();
  newLines.removeWhere(
    (l) => (l['station_ids'] as List<dynamic>).any((id) => !stationIds.contains(id)),
  );
  final lineIds = newLines.map((l) => l['id'] as String).toSet();
  newRoutes.removeWhere(
    (r) =>
        !stationIds.contains(r['from_station_id']) ||
        !stationIds.contains(r['to_station_id']) ||
        (r['line_id'] != null && !lineIds.contains(r['line_id'])),
  );

  int byId(Json a, Json b) => (a['id'] as String).compareTo(b['id'] as String);
  newStations.sort(byId);
  newLines.sort(byId);
  newRoutes.sort(byId);

  final sources = (meta['sources'] as List<dynamic>)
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
  for (final s in stations) {
    final ar = (s['name_ar'] as String?) ?? '';
    final en = (s['name_en'] as String?) ?? '';
    if (ar.isEmpty && en.isEmpty) problems.add('station without a name: ${s['id']}');
    final lat = (s['lat'] as num).toDouble();
    final lng = (s['lng'] as num).toDouble();
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      problems.add('bad coordinates: ${s['id']}');
    }
  }
  for (final l in lines) {
    final ids = (l['station_ids'] as List<dynamic>).cast<String>();
    if (ids.length < 2) problems.add('line with fewer than 2 stations: ${l['id']}');
    for (final id in ids) {
      if (!stationIds.contains(id)) problems.add('${l['id']} points to missing station $id');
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
