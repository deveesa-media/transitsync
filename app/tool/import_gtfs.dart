// Turns ANY GTFS folder (an agency's feed, Alexandria, Giza, Cairo buses...)
// into the TransitSync contract and merges it into assets/data/transit_data.json.
//
// Example (from the app/ folder):
//   dart run tool/import_gtfs.dart \
//     --input C:\data\alexandria_gtfs \
//     --city Alexandria --country EG \
//     --source-id dt4a_alexandria_gtfs \
//     --source-name "Alexandria GTFS" \
//     --publisher "DigitalTransport4Africa" \
//     --source-url "https://hub.tumidata.org/dataset/gtfs-alexandria" \
//     --license "check the dataset page" \
//     --source-type open_data
//
// Optional: --company "Operator name" (default: agency.txt), --out <file>,
//           --notes "text", --dry-run (prints, writes nothing).
//
// UNTESTED against real feeds: run with --dry-run first and send me the output
// if anything looks wrong.
import 'dart:io';

import 'src/dataset_io.dart';

class _StopTime {
  const _StopTime(this.seq, this.stopId, this.arrival, this.departure);

  final int seq;
  final String stopId;
  final String arrival;
  final String departure;
}

const _usage = '''
Usage: dart run tool/import_gtfs.dart --input <gtfs folder> --city <name> --country <XX>
         --source-id <id> --source-name <text> --publisher <text> --source-url <url>
         --license <text> --source-type <official|open_data> [--company <text>]
         [--notes <text>] [--out assets/data/transit_data.json] [--dry-run]''';

Future<void> main(List<String> args) async {
  final o = parseArgs(args);
  const needed = [
    'input',
    'city',
    'country',
    'source-id',
    'source-name',
    'publisher',
    'source-url',
    'license',
    'source-type',
  ];
  final missing = needed.where((k) => !o.containsKey(k)).toList();
  if (missing.isNotEmpty) {
    stderr.writeln(
      'Missing: ${missing.map((m) => '--$m').join(', ')}\n$_usage',
    );
    exit(64);
  }
  final sourceType = o['source-type']!;
  if (sourceType != 'official' && sourceType != 'open_data') {
    stderr.writeln('--source-type must be official or open_data');
    exit(64);
  }
  final dir = Directory(o['input']!);
  if (!dir.existsSync()) {
    stderr.writeln('Folder not found: ${dir.path}');
    exit(66);
  }
  File gtfs(String name) => File('${dir.path}${Platform.pathSeparator}$name');
  for (final name in [
    'stops.txt',
    'routes.txt',
    'trips.txt',
    'stop_times.txt',
  ]) {
    if (!gtfs(name).existsSync()) {
      stderr.writeln('This is not a GTFS folder: $name is missing.');
      exit(66);
    }
  }

  final city = o['city']!;
  final country = o['country']!.toUpperCase();
  final sourceId = o['source-id']!;
  final prefix = slug(sourceId);

  // agency -> default company
  var company = o['company'] ?? '';
  if (company.isEmpty && gtfs('agency.txt').existsSync()) {
    await for (final row in readCsv(gtfs('agency.txt'))) {
      company = row['agency_name'] ?? '';
      break;
    }
  }

  // stops
  final stops = <String, Map<String, String>>{};
  await for (final row in readCsv(gtfs('stops.txt'))) {
    stops[row['stop_id'] ?? ''] = row;
  }
  String stationKey(String stopId) {
    final parent = stops[stopId]?['parent_station'] ?? '';
    return parent.isNotEmpty && stops.containsKey(parent) ? parent : stopId;
  }

  // routes
  final routes = <String, Map<String, String>>{};
  await for (final row in readCsv(gtfs('routes.txt'))) {
    routes[row['route_id'] ?? ''] = row;
  }

  // trips
  final tripRoute = <String, String>{};
  final tripDirection = <String, String>{};
  final tripService = <String, String>{};
  await for (final row in readCsv(gtfs('trips.txt'))) {
    final id = row['trip_id'] ?? '';
    tripRoute[id] = row['route_id'] ?? '';
    tripDirection[id] = row['direction_id'] ?? '0';
    tripService[id] = row['service_id'] ?? '';
  }

  // pass 1: how many stops has each trip? (to pick the fullest one)
  final counts = <String, int>{};
  await for (final row in readCsv(gtfs('stop_times.txt'))) {
    final trip = row['trip_id'] ?? '';
    counts[trip] = (counts[trip] ?? 0) + 1;
  }
  final chosen = <String, String>{}; // "route|direction" -> trip_id
  final best = <String, int>{};
  tripRoute.forEach((trip, route) {
    final count = counts[trip];
    if (count == null) return;
    final key = '$route|${tripDirection[trip]}';
    if (count > (best[key] ?? 0)) {
      best[key] = count;
      chosen[key] = trip;
    }
  });

  // pass 2: the stop times of the chosen trips only
  final wanted = chosen.values.toSet();
  final times = <String, List<_StopTime>>{};
  await for (final row in readCsv(gtfs('stop_times.txt'))) {
    final trip = row['trip_id'] ?? '';
    if (!wanted.contains(trip)) continue;
    times
        .putIfAbsent(trip, () => <_StopTime>[])
        .add(
          _StopTime(
            int.tryParse(row['stop_sequence'] ?? '') ?? 0,
            row['stop_id'] ?? '',
            row['arrival_time'] ?? '',
            row['departure_time'] ?? '',
          ),
        );
  }
  for (final list in times.values) {
    list.sort((a, b) => a.seq.compareTo(b.seq));
  }

  // optional: frequencies and calendar
  final windows = <String, List<Map<String, String>>>{};
  if (gtfs('frequencies.txt').existsSync()) {
    await for (final row in readCsv(gtfs('frequencies.txt'))) {
      windows.putIfAbsent(row['trip_id'] ?? '', () => []).add(row);
    }
  }
  final days = <String, List<String>>{};
  if (gtfs('calendar.txt').existsSync()) {
    const names = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];
    const short = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
    await for (final row in readCsv(gtfs('calendar.txt'))) {
      days[row['service_id'] ?? ''] = [
        for (var i = 0; i < 7; i++)
          if (row[names[i]] == '1') short[i],
      ];
    }
  }

  // build the contract items
  final usedStations =
      <String, Set<String>>{}; // station key -> transport types
  final lines = <Json>[];
  final outRoutes = <Json>[];
  final seenLines = <String>{};

  for (final routeId in routes.keys) {
    final route = routes[routeId]!;
    final type = _transportType(
      int.tryParse(route['route_type'] ?? '') ?? 3,
      '${route['route_long_name'] ?? ''} ${route['route_short_name'] ?? ''}',
    );
    final tripsOfRoute = <String>[];
    for (final direction in ['0', '1']) {
      final trip = chosen['$routeId|$direction'];
      if (trip == null || !times.containsKey(trip)) continue;
      final hasUntranslatedStop = times[trip]!.any((stopTime) {
        final key = stationKey(stopTime.stopId);
        return !hasArabic(stops[key]?['stop_name'] ?? '');
      });
      if (!hasUntranslatedStop) tripsOfRoute.add(trip);
    }
    if (tripsOfRoute.isEmpty) continue;

    List<String> keysOf(String trip) {
      final result = <String>[];
      for (final t in times[trip]!) {
        final key = stationKey(t.stopId);
        if (result.isEmpty || result.last != key) result.add(key);
      }
      return result;
    }

    final pattern = keysOf(tripsOfRoute.first);
    if (pattern.length < 2) continue;
    for (final trip in tripsOfRoute) {
      for (final key in keysOf(trip)) {
        usedStations.putIfAbsent(key, () => <String>{}).add(type);
      }
    }

    final lineId = '$prefix-r-${slug(routeId)}';
    if (!seenLines.add(lineId)) continue;
    final longName = route['route_long_name'] ?? '';
    final shortName = route['route_short_name'] ?? '';
    final label = longName.isNotEmpty
        ? longName
        : (shortName.isNotEmpty ? shortName : routeId);
    lines.add(<String, dynamic>{
      'id': lineId,
      if (shortName.isNotEmpty) 'code': shortName,
      'name_ar': hasArabic(label) ? label : '',
      'name_en': hasArabic(label) ? '' : label,
      'transport_type': type,
      'company': company,
      'city': city,
      'country': country,
      'station_ids': [for (final k in pattern) '$prefix-s-${slug(k)}'],
      'source': sourceType,
      'source_ref': '$sourceId:$routeId',
    });

    for (final dir in ['0', '1']) {
      final trip = chosen['$routeId|$dir'];
      if (trip == null || !times.containsKey(trip)) continue;
      final list = times[trip]!;
      final fromKey = stationKey(list.first.stopId);
      final toKey = stationKey(list.last.stopId);
      if (fromKey == toKey) continue;
      final startText = list.first.departure.isNotEmpty
          ? list.first.departure
          : list.first.arrival;
      final endText = list.last.arrival.isNotEmpty
          ? list.last.arrival
          : list.last.departure;
      var start = _minutes(startText);
      var end = _minutes(endText);
      if (start == null || end == null) continue;
      final duration = end - start;

      double? headway;
      final w = windows[trip];
      if (w != null && w.isNotEmpty) {
        final first = w.first;
        final windowStart = _minutes(first['start_time'] ?? '');
        final secs = double.tryParse(first['headway_secs'] ?? '');
        if (windowStart != null && secs != null && secs > 0) {
          start = windowStart;
          end = windowStart + duration;
          headway = secs / 60;
        }
      }
      final service = days[tripService[trip]];
      outRoutes.add(<String, dynamic>{
        'id': '$prefix-t-${slug(routeId)}-d$dir',
        'line_id': lineId,
        'from_station_id': '$prefix-s-${slug(fromKey)}',
        'to_station_id': '$prefix-s-${slug(toKey)}',
        'transport_type': type,
        'company': company,
        'departure': _clock(start),
        'arrival': _clock(end),
        if (headway != null)
          'headway_min': double.parse(headway.toStringAsFixed(1)),
        if (service != null && service.isNotEmpty) 'service_days': service,
        'source': sourceType,
        'source_ref': '$sourceId:$routeId',
      });
    }
  }

  final stationItems = <Json>[];
  usedStations.forEach((key, types) {
    final stop = stops[key];
    if (stop == null) return;
    final lat = double.tryParse(stop['stop_lat'] ?? '');
    final lng = double.tryParse(stop['stop_lon'] ?? '');
    if (lat == null || lng == null) return;
    final name = stop['stop_name'] ?? '';
    if (name.isEmpty) return;
    stationItems.add(<String, dynamic>{
      'id': '$prefix-s-${slug(key)}',
      'name_ar': hasArabic(name) ? name : '',
      'name_en': hasArabic(name) ? '' : name,
      'city': city,
      'country': country,
      'lat': lat,
      'lng': lng,
      'types': types.toList()..sort(),
      'source': sourceType,
      'source_ref': '$sourceId:$key',
    });
  });

  final sourceInfo = <String, dynamic>{
    'id': sourceId,
    'name': o['source-name'],
    'publisher': o['publisher'],
    'url': o['source-url'],
    'license': o['license'],
    'type': sourceType,
    'retrieved_at': today(),
    'notes': o['notes'] ?? 'Imported with tool/import_gtfs.dart: one representative trip per line and direction.',
  };

  stdout.writeln(
    'GTFS "${dir.path}": ${stationItems.length} stations, '
    '${lines.length} lines, ${outRoutes.length} routes.',
  );

  final outPath = o['out'] ?? 'assets/data/transit_data.json';
  final data = loadDataset(outPath);
  final skipped = mergeSource(
    data,
    sourceInfo: sourceInfo,
    stations: stationItems,
    lines: lines,
    routes: outRoutes,
  );
  if (skipped > 0) {
    stdout.writeln(
      'Skipped $skipped item(s): the id already belongs to another source.',
    );
  }
  final problems = validateDataset(data);
  printSummary(data, problems);
  if (o.containsKey('dry-run')) {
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

String _transportType(int routeType, String names) {
  final text = names.toLowerCase();
  if (text.contains('microbus') ||
      text.contains('minibus') ||
      text.contains('ميكروباص')) {
    return 'microbus';
  }
  if (routeType == 0 || (routeType >= 900 && routeType <= 906)) return 'tram';
  if (routeType == 1 || (routeType >= 400 && routeType <= 405)) return 'metro';
  if (routeType == 2 || (routeType >= 100 && routeType <= 117)) return 'train';
  if (routeType == 4 || (routeType >= 1000 && routeType <= 1021)) {
    return 'ferry';
  }
  return 'bus';
}

/// "08:35:00" -> 515. Hours above 23 are allowed (after midnight).
int? _minutes(String text) {
  final parts = text.trim().split(':');
  if (parts.length < 2) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return null;
  return h * 60 + m;
}

String _clock(int minutes) {
  final capped = minutes.clamp(0, 47 * 60 + 59).toInt();
  final h = (capped ~/ 60).toString().padLeft(2, '0');
  final m = (capped % 60).toString().padLeft(2, '0');
  return '$h:$m';
}
