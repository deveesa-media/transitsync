import 'package:flutter/foundation.dart';

import 'transit_data.dart';
import 'urban_transit_network.dart';

@immutable
class MetroStationPreview {
  const MetroStationPreview({
    required this.id,
    required this.name,
    required this.governorate,
    required this.lineId,
    required this.line,
    required this.order,
    required this.transfer,
    required this.verified,
    required this.branches,
    this.interchangeGroup,
    this.interchangeName,
  });

  final String id;
  final String name;
  final String? governorate;
  final String lineId;
  final int line;
  final int order;
  final bool transfer;
  final bool verified;
  final List<String> branches;
  final String? interchangeGroup;
  final String? interchangeName;

  Map<String, Object?> toJson() => {
    'name': name,
    if (governorate != null) 'governorate': governorate,
    'transportType': 'metro',
    'line': line,
    'order': order,
    'transfer': transfer,
    'verified': verified,
    if (branches.isNotEmpty) 'branches': branches,
  };
}

@immutable
class MetroFareBand {
  const MetroFareBand({
    required this.minStations,
    required this.maxStations,
    required this.standardPriceEgp,
    required this.discountedPriceEgp,
  });

  final int minStations;
  final int maxStations;
  final int standardPriceEgp;
  final int discountedPriceEgp;
}

enum MetroFareCategory { standard, seniorMilitaryPolice, accessibility }

@immutable
class MetroFareQuote {
  const MetroFareQuote({
    required this.stationCount,
    required this.priceEgp,
    required this.transferStations,
  });

  final int stationCount;
  final int? priceEgp;
  final List<String> transferStations;
}

@immutable
class MetroMonthlyPass {
  const MetroMonthlyPass({required this.zoneLabel, required this.priceEgp});

  final String zoneLabel;
  final int priceEgp;
}

@immutable
class MetroNetworkPreview {
  const MetroNetworkPreview._({
    required this.stations,
    required this._graph,
    required this._stationIndices,
    required this.uniqueStationCount,
  });

  factory MetroNetworkPreview.fromNetworkData(
    UrbanTransitNetworkData network,
    TransitDataset sourceDataset,
  ) {
    final lines = <String, NetworkLine>{};
    for (final line in network.linesFor(UrbanTransportMode.metro)) {
      lines[line.id] = line;
    }

    const expectedCounts = {'m1': 35, 'm2': 20, 'm3': 34};
    for (final entry in expectedCounts.entries) {
      final line = lines[entry.key];
      if (line == null || line.stations.length != entry.value) {
        throw FormatException(
          'Metro preview requires ${entry.value} stations on ${entry.key}.',
        );
      }
    }

    final records = <MetroStationPreview>[];
    final recordsByLine = <String, List<MetroStationPreview>>{};
    for (final entry in expectedCounts.entries) {
      final line = lines[entry.key]!;
      final stations = line.stations.toList()
        ..sort((first, second) => first.order.compareTo(second.order));
      final lineNumber = int.parse(entry.key.substring(1));
      final lineRecords = <MetroStationPreview>[];
      for (var index = 0; index < stations.length; index++) {
        final station = stations[index];
        final order = index + 1;
        final interchange = _interchangeFor(entry.key, order);
        final record = MetroStationPreview(
          id: '${entry.key}-$order',
          name: station.name,
          governorate: _governorateFor(
            station,
            sourceDataset,
            lineNumber == 3 && order == 1,
          ),
          lineId: entry.key,
          line: lineNumber,
          order: order,
          transfer: interchange != null,
          verified: false,
          branches: _branchesFor(lineNumber, order),
          interchangeGroup: interchange?.$1,
          interchangeName: interchange?.$2,
        );
        lineRecords.add(record);
        records.add(record);
      }
      recordsByLine[entry.key] = lineRecords;
    }

    final indices = <String, int>{
      for (var index = 0; index < records.length; index++)
        records[index].id: index,
    };
    final graph = List.generate(records.length, (_) => <_MetroGraphEdge>[]);
    void connect(int first, int second, int cost) {
      graph[first].add(_MetroGraphEdge(second, cost));
      graph[second].add(_MetroGraphEdge(first, cost));
    }

    for (final lineId in const ['m1', 'm2']) {
      final lineRecords = recordsByLine[lineId]!;
      for (var index = 1; index < lineRecords.length; index++) {
        connect(
          indices[lineRecords[index - 1].id]!,
          indices[lineRecords[index].id]!,
          1,
        );
      }
    }

    final line3 = recordsByLine['m3']!;
    for (var index = 1; index < 23; index++) {
      connect(indices[line3[index - 1].id]!, indices[line3[index].id]!, 1);
    }
    for (var index = 23; index < 29; index++) {
      connect(indices[line3[index - 1].id]!, indices[line3[index].id]!, 1);
    }
    connect(indices[line3[22].id]!, indices[line3[29].id]!, 1);
    for (var index = 30; index < line3.length; index++) {
      connect(indices[line3[index - 1].id]!, indices[line3[index].id]!, 1);
    }

    final interchangeNodes = <String, List<int>>{};
    for (var index = 0; index < records.length; index++) {
      final group = records[index].interchangeGroup;
      if (group != null) {
        interchangeNodes.putIfAbsent(group, () => []).add(index);
      }
    }
    var uniqueStationCount = records.length;
    for (final nodes in interchangeNodes.values) {
      uniqueStationCount -= nodes.length - 1;
      for (var index = 1; index < nodes.length; index++) {
        connect(nodes.first, nodes[index], 0);
      }
    }

    return MetroNetworkPreview._(
      stations: List.unmodifiable(records),
      graph: graph,
      stationIndices: Map.unmodifiable(indices),
      uniqueStationCount: uniqueStationCount,
    );
  }

  static const fareBands = <MetroFareBand>[
    MetroFareBand(
      minStations: 1,
      maxStations: 9,
      standardPriceEgp: 10,
      discountedPriceEgp: 5,
    ),
    MetroFareBand(
      minStations: 10,
      maxStations: 16,
      standardPriceEgp: 12,
      discountedPriceEgp: 6,
    ),
    MetroFareBand(
      minStations: 17,
      maxStations: 23,
      standardPriceEgp: 15,
      discountedPriceEgp: 8,
    ),
    MetroFareBand(
      minStations: 24,
      maxStations: 39,
      standardPriceEgp: 20,
      discountedPriceEgp: 10,
    ),
  ];

  static const monthlyPasses = <MetroMonthlyPass>[
    MetroMonthlyPass(zoneLabel: 'منطقة واحدة - 60 رحلة', priceEgp: 390),
    MetroMonthlyPass(zoneLabel: 'منطقتان - 60 رحلة', priceEgp: 440),
    MetroMonthlyPass(zoneLabel: '3-4 مناطق - 60 رحلة', priceEgp: 510),
    MetroMonthlyPass(zoneLabel: '5-6 مناطق - 60 رحلة', priceEgp: 600),
  ];

  static const firstTrip = '05:15';
  static const lastTrip = '00:30';
  static const peakFrequencyRange = (min: 4, max: 6);
  static const nightFrequencyRange = (min: 8, max: 10);
  static const journeyDurationMinutes = {1: 75, 2: 38, 3: 60};

  final List<MetroStationPreview> stations;
  final int uniqueStationCount;
  final List<List<_MetroGraphEdge>> _graph;
  final Map<String, int> _stationIndices;

  List<MetroStationPreview> stationsForLine(int line) =>
      stations.where((station) => station.line == line).toList(growable: false);

  MetroStationPreview stationAt(int line, int order) => stations.singleWhere(
    (station) => station.line == line && station.order == order,
  );

  MetroFareQuote calculateMetroPrice(
    MetroStationPreview fromStation,
    MetroStationPreview toStation, {
    MetroFareCategory category = MetroFareCategory.standard,
  }) {
    final start = _stationIndices[fromStation.id];
    final end = _stationIndices[toStation.id];
    if (start == null || end == null) {
      throw ArgumentError('Both stations must belong to this metro preview.');
    }

    final distances = List<int>.filled(stations.length, 1 << 30);
    final previous = List<int?>.filled(stations.length, null);
    final visited = List<bool>.filled(stations.length, false);
    distances[start] = 0;

    for (var step = 0; step < stations.length; step++) {
      var current = -1;
      for (var index = 0; index < stations.length; index++) {
        if (!visited[index] &&
            (current == -1 || distances[index] < distances[current])) {
          current = index;
        }
      }
      if (current == -1 || distances[current] == 1 << 30) break;
      if (current == end) break;
      visited[current] = true;
      for (final edge in _graph[current]) {
        final candidate = distances[current] + edge.cost;
        if (candidate < distances[edge.destination]) {
          distances[edge.destination] = candidate;
          previous[edge.destination] = current;
        }
      }
    }
    if (distances[end] == 1 << 30) {
      throw StateError('No metro route connects the selected stations.');
    }

    final path = <int>[];
    int? current = end;
    while (current != null) {
      path.add(current);
      current = previous[current];
    }
    final orderedPath = path.reversed.toList(growable: false);
    final transferStations = <String>[];
    for (var index = 1; index < orderedPath.length; index++) {
      final first = stations[orderedPath[index - 1]];
      final second = stations[orderedPath[index]];
      if (first.interchangeGroup != null &&
          first.interchangeGroup == second.interchangeGroup &&
          first.line != second.line) {
        final name = first.interchangeName ?? second.interchangeName;
        if (name != null && !transferStations.contains(name)) {
          transferStations.add(name);
        }
      }
    }

    final stationCount = distances[end];
    final price = _priceFor(stationCount, category);
    return MetroFareQuote(
      stationCount: stationCount,
      priceEgp: price,
      transferStations: List.unmodifiable(transferStations),
    );
  }
}

class _MetroGraphEdge {
  const _MetroGraphEdge(this.destination, this.cost);

  final int destination;
  final int cost;
}

(String, String)? _interchangeFor(String lineId, int order) =>
    switch ('$lineId:$order') {
      'm1:19' || 'm2:11' => ('sadat', 'أنور السادات'),
      'm1:22' || 'm2:8' => ('shohadaa', 'الشهداء'),
      'm1:20' || 'm3:20' => ('nasser', 'جمال عبد الناصر'),
      'm2:9' || 'm3:19' => ('attaba', 'العتبة'),
      'm2:15' || 'm3:34' => ('cairo-university', 'جامعة القاهرة'),
      'm3:1' => ('adly-mansour-lrt', 'عدلي منصور'),
      'm3:23' => ('kitkat-branches', 'الكيت كات'),
      _ => null,
    };

List<String> _branchesFor(int line, int order) {
  if (line != 3) return const [];
  if (order <= 23) {
    return const ['trunk', 'rod-el-farag', 'cairo-university'];
  }
  if (order <= 29) return const ['rod-el-farag'];
  return const ['cairo-university'];
}

int? _priceFor(int stationCount, MetroFareCategory category) {
  if (stationCount == 0) return 0;
  if (category == MetroFareCategory.accessibility) return 5;
  final band = MetroNetworkPreview.fareBands
      .where(
        (fare) =>
            stationCount >= fare.minStations &&
            stationCount <= fare.maxStations,
      )
      .firstOrNull;
  if (band == null) return null;
  return category == MetroFareCategory.standard
      ? band.standardPriceEgp
      : band.discountedPriceEgp;
}

const _governorateAliases = <String, String>{
  'انور السادات': 'السادات',
  'جمال عبد الناصر': 'ناصر',
  'احمد عرابي': 'عرابي',
  'القوميه العربيه': 'القومية',
};

String? _governorateFor(
  NetworkStation station,
  TransitDataset dataset,
  bool isLrtInterchange,
) {
  final normalizedName = _normalizeMetroStationName(station.name);
  final alias = _governorateAliases[normalizedName];
  final lookupName = _normalizeMetroStationName(
    alias ?? station.name,
    stripPrefixes: false,
  );
  final eligible = dataset.stations
      .where((source) {
        final isMetroStation = source.types.contains(TransportType.metro);
        final isLrtStation =
            isLrtInterchange &&
            (source.types.contains(TransportType.lrt) ||
                source.types.contains(TransportType.electricTrain));
        return (isMetroStation || isLrtStation) &&
            source.governorate.isNotEmpty;
      })
      .toList(growable: false);
  final exactMatches = eligible
      .where(
        (source) =>
            _normalizeMetroStationName(source.nameAr, stripPrefixes: false) ==
            lookupName,
      )
      .toList(growable: false);
  final candidates = exactMatches.isNotEmpty
      ? exactMatches
      : eligible
            .where(
              (source) =>
                  _normalizeMetroStationName(source.nameAr) ==
                  _normalizeMetroStationName(alias ?? station.name),
            )
            .toList(growable: false);
  if (candidates.isEmpty) return null;

  if (station.hasCoordinates) {
    final withCoordinates = candidates
        .where((candidate) => candidate.hasCoordinates)
        .toList(growable: false);
    if (withCoordinates.isNotEmpty) {
      final ranked = withCoordinates.toList()
        ..sort((first, second) {
          final firstDistance = _coordinateDistanceSquared(station, first);
          final secondDistance = _coordinateDistanceSquared(station, second);
          return firstDistance.compareTo(secondDistance);
        });
      final closestDistance = _coordinateDistanceSquared(station, ranked.first);
      final closestGovernorates = ranked
          .where(
            (candidate) =>
                (_coordinateDistanceSquared(station, candidate) -
                        closestDistance)
                    .abs() <
                0.00000001,
          )
          .map((candidate) => candidate.governorate)
          .toSet();
      if (closestGovernorates.length == 1) {
        return closestGovernorates.single;
      }
    }
  }

  final governorates = candidates.map((source) => source.governorate).toSet();
  return governorates.length == 1 ? governorates.single : null;
}

double _coordinateDistanceSquared(
  NetworkStation station,
  TransitStation source,
) {
  final latitude = station.lat! - source.lat;
  final longitude = station.lng! - source.lng;
  return latitude * latitude + longitude * longitude;
}

String _normalizeMetroStationName(String value, {bool stripPrefixes = true}) {
  var normalized = value
      .replaceAll(RegExp(r'[\u200E\u200F\u202A-\u202E]'), '')
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي');
  if (stripPrefixes) {
    normalized = normalized.replaceAll(
      RegExp(r'^\s*(?:محطه\s+)?(?:مترو\s+)?'),
      '',
    );
  }
  return normalized.replaceAll(RegExp(r'\s+'), ' ').trim();
}
