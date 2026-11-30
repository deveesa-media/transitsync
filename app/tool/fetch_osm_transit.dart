// Pulls REAL public-transport data from OpenStreetMap (Overpass API) for every
// city listed in tool/osm_cities.json and merges it into
// assets/data/transit_data.json, in the contract format.
//
//   dart run tool/fetch_osm_transit.dart --contact you@example.com
//   dart run tool/fetch_osm_transit.dart --only eg-alexandria,eg-tanta --contact you@example.com
//
// Options: --cities <file> (default tool/osm_cities.json), --out <file>,
//          --delay 10 (seconds between cities), --endpoint <overpass url>,
//          --dry-run (prints, writes nothing).
//
// What you get per city: stations (stops that belong to a route) and lines
// (route relations, stops in order), each marked "source": "osm".
// OSM has NO timetables, so no routes are created. That is correct: the app
// shows "no official trips for this line" and still draws the line.
//
// Please be polite to the free Overpass servers: leave the delay, give a
// contact in --contact, and do not run it in a loop.
//
// UNTESTED against the live servers: if a city fails, send me the message.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import 'src/dataset_io.dart';

/// Public Overpass servers, tried in order. Edit if one disappears.
const _endpoints = <String>[
  'https://overpass-api.de/api/interpreter',
  'https://overpass.private.coffee/api/interpreter',
];

Future<void> main(List<String> args) async {
  final o = parseArgs(args);
  final citiesFile = File(o['cities'] ?? 'tool/osm_cities.json');
  if (!citiesFile.existsSync()) {
    stderr.writeln('City list not found: ${citiesFile.path}');
    exit(66);
  }
  final cities = (jsonDecode(citiesFile.readAsStringSync()) as List<dynamic>)
      .cast<Map<String, dynamic>>();
  final only = o['only']?.split(',').map((e) => e.trim()).toSet();
  final todo = cities
      .where((c) => only == null || only.contains(c['id']))
      .toList();
  if (todo.isEmpty) {
    stderr.writeln('No city matches --only.');
    exit(64);
  }
  final contact = o['contact'] ?? '';
  final userAgent = contact.isEmpty
      ? 'TransitSync-hackathon/1.0'
      : 'TransitSync-hackathon/1.0 (contact: $contact)';
  final delay = Duration(seconds: int.tryParse(o['delay'] ?? '') ?? 10);
  final endpoints = o['endpoint'] != null ? [o['endpoint']!] : _endpoints;
  final outPath = o['out'] ?? 'assets/data/transit_data.json';
  final dryRun = o.containsKey('dry-run');

  final data = loadDataset(outPath);
  var failed = 0;

  for (var i = 0; i < todo.length; i++) {
    final city = todo[i];
    final id = city['id'] as String;
    stdout.writeln('[${i + 1}/${todo.length}] $id ...');
    try {
      final answer = await _query(_buildQuery(city), endpoints, userAgent);
      final result = _convert(city, answer, cities);
      stdout.writeln(
        '    ${result.stations.length} stations, ${result.lines.length} lines',
      );
      if (result.lines.isEmpty) {
        stdout.writeln(
          '    nothing mapped as a route here: left out of the file.',
        );
      } else {
        final skipped = mergeSource(
          data,
          sourceInfo: _sourceInfo(city),
          stations: result.stations,
          lines: result.lines,
          routes: const <Json>[],
        );
        if (skipped > 0) {
          stdout.writeln('    skipped $skipped already in the file');
        }
      }
    } catch (error) {
      failed++;
      stderr.writeln('    FAILED: $error');
    }
    if (i < todo.length - 1) await Future<void>.delayed(delay);
  }

  final problems = validateDataset(data);
  printSummary(data, problems);
  if (failed > 0) {
    stdout.writeln('$failed city/cities failed: run them again with --only.');
  }
  if (dryRun) {
    stdout.writeln('Dry run: nothing written.');
    return;
  }
  if (problems.isNotEmpty) {
    stderr.writeln('Not written. Fix the problems above first.');
    exit(1);
  }
  writeDataset(outPath, data);
  stdout.writeln('Written: $outPath');
}

Json _sourceInfo(Map<String, dynamic> city) => <String, dynamic>{
  'id': 'osm_${slug(city['id'] as String)}',
  'name': 'OpenStreetMap public transport: ${city['city']}',
  'publisher': 'OpenStreetMap contributors',
  'url': 'https://www.openstreetmap.org/copyright',
  'license': 'ODbL 1.0',
  'type': 'osm',
  'retrieved_at': today(),
  'notes':
      'Pulled from the Overpass API with tool/fetch_osm_transit.dart '
      '(radius ${city['radius_km']} km around ${city['lat']}, ${city['lng']}). '
      'Names and routes are as mapped by volunteers; coverage varies by city. '
      'No timetables. Attribution required: © OpenStreetMap contributors.',
};

String _buildQuery(Map<String, dynamic> city) {
  final lat = (city['lat'] as num).toDouble();
  final lng = (city['lng'] as num).toDouble();
  final radius = (city['radius_km'] as num).toDouble();
  final dLat = radius / 111.0;
  final dLng = radius / (111.0 * math.cos(lat * math.pi / 180));
  final bbox = '${lat - dLat},${lng - dLng},${lat + dLat},${lng + dLng}';
  final types = (city['types'] as List<dynamic>).join('|');
  return '[out:json][timeout:180];\n'
      'rel["type"="route"]["route"~"^($types)\$"]($bbox)->.routes;\n'
      'node(r.routes)->.members;\n'
      '(.routes; .members;);\n'
      'out body;';
}

Future<Json> _query(
  String query,
  List<String> endpoints,
  String userAgent,
) async {
  Object? lastError;
  for (var round = 0; round < 3; round++) {
    for (final endpoint in endpoints) {
      try {
        final response = await http
            .post(
              Uri.parse(endpoint),
              headers: {'User-Agent': userAgent},
              body: {'data': query},
            )
            .timeout(const Duration(seconds: 200));
        if (response.statusCode == 200) {
          return jsonDecode(utf8.decode(response.bodyBytes)) as Json;
        }
        lastError = 'HTTP ${response.statusCode} from $endpoint';
      } catch (error) {
        lastError = '$error ($endpoint)';
      }
    }
    await Future<void>.delayed(Duration(seconds: 20 * (round + 1)));
  }
  throw Exception(lastError ?? 'no answer');
}

class _Converted {
  const _Converted(this.stations, this.lines);

  final List<Json> stations;
  final List<Json> lines;
}

const _stopRoles = {'stop', 'stop_entry_only', 'stop_exit_only'};

_Converted _convert(
  Map<String, dynamic> city,
  Json answer,
  List<Map<String, dynamic>> allCities,
) {
  final elements = (answer['elements'] as List<dynamic>).cast<Json>();
  final nodes = <int, Json>{};
  final relations = <Json>[];
  for (final e in elements) {
    if (e['type'] == 'node') nodes[e['id'] as int] = e;
    if (e['type'] == 'relation') relations.add(e);
  }

  final sourceId = 'osm_${slug(city['id'] as String)}';

  // one line per (type, ref, operator): keep the relation with the most stops
  final bestByKey = <String, _Line>{};
  for (final rel in relations) {
    final tags =
        (rel['tags'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    final type = _transportType(tags['route'] as String? ?? '');
    if (type == null) continue;
    final members = (rel['members'] as List<dynamic>).cast<Json>();

    List<int> ordered(Set<String> roles) => [
      for (final m in members)
        if (m['type'] == 'node' &&
            roles.contains(m['role']) &&
            nodes[m['ref'] as int]?['lat'] != null)
          m['ref'] as int,
    ];
    var stopIds = ordered(_stopRoles);
    if (stopIds.length < 2) {
      stopIds = ordered(const {
        'platform',
        'platform_entry_only',
        'platform_exit_only',
      });
    }

    final deduped = <int>[];
    for (final id in stopIds) {
      if (deduped.isEmpty || deduped.last != id) deduped.add(id);
    }
    if (deduped.length < 2) continue;

    final ref = (tags['ref'] as String?) ?? '';
    final operator =
        (tags['operator'] as String?) ?? (tags['network'] as String?) ?? '';
    final key = ref.isEmpty ? 'rel-${rel['id']}' : '$type|$ref|$operator';
    final candidate = _Line(
      rel['id'] as int,
      type,
      ref,
      operator,
      tags,
      deduped,
    );
    final current = bestByKey[key];
    if (current == null || candidate.stops.length > current.stops.length) {
      bestByKey[key] = candidate;
    }
  }

  final stations = <int, Json>{};
  final typesByNode = <int, Set<String>>{};
  final lines = <Json>[];

  for (final line in bestByKey.values) {
    final usable = <int>[];
    for (final nodeId in line.stops) {
      final node = nodes[nodeId]!;
      final tags =
          (node['tags'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
      final names = _names(tags);
      if (names.ar.isEmpty && names.en.isEmpty) continue;
      usable.add(nodeId);
      final home = _nearestCity(
        (node['lat'] as num).toDouble(),
        (node['lon'] as num).toDouble(),
        allCities,
      );
      typesByNode.putIfAbsent(nodeId, () => <String>{}).add(line.type);
      stations.putIfAbsent(nodeId, () {
        return <String, dynamic>{
          'id': 'osm-n$nodeId',
          'name_ar': names.ar,
          'name_en': names.en,
          'city': home['city'],
          'country': home['country'],
          'lat': (node['lat'] as num).toDouble(),
          'lng': (node['lon'] as num).toDouble(),
          'types': <String>[],
          'source': 'osm',
          'source_ref': '$sourceId:n$nodeId',
        };
      });
    }
    if (usable.length < 2) continue;
    final firstNode = nodes[usable.first]!;
    final lineHome = _nearestCity(
      (firstNode['lat'] as num).toDouble(),
      (firstNode['lon'] as num).toDouble(),
      allCities,
    );
    final names = _names(line.tags);
    final fallback = line.ref.isNotEmpty ? line.ref : 'OSM ${line.id}';
    lines.add(<String, dynamic>{
      'id': 'osm-r${line.id}',
      if (line.ref.isNotEmpty) 'code': line.ref,
      'name_ar': names.ar,
      'name_en': names.ar.isEmpty && names.en.isEmpty ? fallback : names.en,
      'transport_type': line.type,
      'company': line.operator,
      'city': lineHome['city'],
      'country': lineHome['country'],
      'station_ids': [for (final n in usable) 'osm-n$n'],
      'source': 'osm',
      'source_ref': '$sourceId:r${line.id}',
    });
  }

  // a station only appears if some kept line uses it
  final used = <int>{
    for (final l in lines)
      for (final id in l['station_ids'] as List<String>)
        int.parse(id.substring(5)),
  };
  final result = <Json>[];
  stations.forEach((nodeId, station) {
    if (!used.contains(nodeId)) return;
    station['types'] = (typesByNode[nodeId] ?? <String>{}).toList()..sort();
    result.add(station);
  });
  return _Converted(result, lines);
}

class _Line {
  const _Line(
    this.id,
    this.type,
    this.ref,
    this.operator,
    this.tags,
    this.stops,
  );

  final int id;
  final String type;
  final String ref;
  final String operator;
  final Map<String, dynamic> tags;
  final List<int> stops;
}

String? _transportType(String route) {
  switch (route) {
    case 'subway':
    case 'light_rail':
      return 'metro';
    case 'tram':
      return 'tram';
    case 'train':
      return 'train';
    case 'bus':
    case 'trolleybus':
      return 'bus';
    case 'minibus':
    case 'share_taxi':
      return 'microbus';
    case 'ferry':
      return 'ferry';
  }
  return null;
}

({String ar, String en}) _names(Map<String, dynamic> tags) {
  final name = (tags['name'] as String?) ?? '';
  final ar = (tags['name:ar'] as String?) ?? (hasArabic(name) ? name : '');
  final en =
      (tags['name:en'] as String?) ??
      (tags['int_name'] as String?) ??
      (name.isNotEmpty && !hasArabic(name) ? name : '');
  return (ar: ar, en: en);
}

/// A route relation is returned whole by Overpass, even the stops that are far
/// outside the search box. So the city of a stop is NOT the city we searched:
/// it is the nearest city of the list in tool/osm_cities.json.
Map<String, dynamic> _nearestCity(
  double lat,
  double lng,
  List<Map<String, dynamic>> cities,
) {
  Map<String, dynamic>? best;
  var bestKm = double.infinity;
  for (final c in cities) {
    final km = _distanceKm(
      lat,
      lng,
      (c['lat'] as num).toDouble(),
      (c['lng'] as num).toDouble(),
    );
    if (km < bestKm) {
      bestKm = km;
      best = c;
    }
  }
  return best!;
}

double _distanceKm(double lat1, double lng1, double lat2, double lng2) {
  double rad(double degrees) => degrees * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * 6371.0 * math.asin(math.sqrt(a));
}
