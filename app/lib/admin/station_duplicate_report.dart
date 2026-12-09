import 'dart:math' as math;

import '../core/utils/arabic_normalize.dart';
import 'firestore_admin_service.dart';

class StationDuplicatePair {
  const StationDuplicatePair({
    required this.first,
    required this.second,
    required this.distanceMeters,
  });

  final StationDuplicateCandidate first;
  final StationDuplicateCandidate second;
  final double distanceMeters;

  String get key {
    final ids = [first.id, second.id]..sort();
    return '${ids.first}|${ids.last}';
  }
}

class StationAutoMergePlan {
  const StationAutoMergePlan({
    required this.autoMerges,
    required this.reviewPairs,
  });

  final List<StationAutoMergePair> autoMerges;
  final List<StationDuplicatePair> reviewPairs;
}

bool isProtectedSeedStationId(String id, Set<String> seedIds) =>
    seedIds.contains(id) || id.startsWith('osm-');

StationAutoMergePlan buildStationAutoMergePlan(
  Iterable<StationDuplicateCandidate> stations,
  Set<String> seedIds,
) {
  final visibleStations = stations
      .where((station) => !station.isHidden)
      .toList();
  final groups = <String, List<StationDuplicateCandidate>>{};
  for (final station in visibleStations) {
    if (!seedIds.contains(station.id) ||
        !_hasCoordinates(station) ||
        station.name == null ||
        station.name!.isEmpty) {
      continue;
    }
    final key = '${normalizeArabic(station.governorate!)}\u0000${station.name}';
    groups.putIfAbsent(key, () => []).add(station);
  }

  final autoMerges = <StationAutoMergePair>[];
  final clusterByStationId = <String, int>{};
  var clusterId = 0;
  for (final group in groups.values) {
    group.sort(compareStationCoordinateQuality);
    final remaining = [...group];
    while (remaining.isNotEmpty) {
      final canonical = remaining.removeAt(0);
      final clusterStations = [canonical];
      final aliases = <StationDuplicateCandidate>[];
      for (final candidate in [...remaining]) {
        final isCloseToEveryClusterMember = clusterStations.every(
          (station) => stationDistanceMeters(station, candidate) < 100,
        );
        if (isCloseToEveryClusterMember) {
          aliases.add(candidate);
          clusterStations.add(candidate);
          remaining.remove(candidate);
        }
      }

      clusterByStationId[canonical.id] = clusterId;
      for (final alias in aliases) {
        clusterByStationId[alias.id] = clusterId;
        autoMerges.add(
          StationAutoMergePair(
            canonical: canonical,
            alias: alias,
            distanceMeters: stationDistanceMeters(canonical, alias),
          ),
        );
      }
      clusterId++;
    }
  }

  final reviewPairs = findStationDuplicatePairs(visibleStations)
      .where(
        (pair) =>
            clusterByStationId[pair.first.id] == null ||
            clusterByStationId[pair.first.id] !=
                clusterByStationId[pair.second.id],
      )
      .toList(growable: false);
  return StationAutoMergePlan(
    autoMerges: List.unmodifiable(autoMerges),
    reviewPairs: reviewPairs,
  );
}

List<StationDuplicatePair> findStationDuplicatePairs(
  Iterable<StationDuplicateCandidate> stations, {
  double maxDistanceMeters = 500,
}) {
  final groups = <String, List<StationDuplicateCandidate>>{};
  for (final station in stations) {
    if (!_hasCoordinates(station)) continue;
    final governorate = normalizeArabic(station.governorate ?? '');
    if (governorate.isEmpty) continue;
    final nameKeys = {
      normalizeArabic(station.name ?? ''),
      normalizeArabic(station.englishName ?? ''),
    }..removeWhere((name) => name.isEmpty);
    for (final name in nameKeys) {
      groups.putIfAbsent('$governorate\u0000$name', () => []).add(station);
    }
  }

  final pairsByKey = <String, StationDuplicatePair>{};
  for (final group in groups.values) {
    for (var firstIndex = 0; firstIndex < group.length; firstIndex++) {
      for (
        var secondIndex = firstIndex + 1;
        secondIndex < group.length;
        secondIndex++
      ) {
        final first = group[firstIndex];
        final second = group[secondIndex];
        if (first.id == second.id) continue;
        final distance = stationDistanceMeters(first, second);
        if (distance >= maxDistanceMeters) continue;
        final ordered = first.id.compareTo(second.id) < 0
            ? (first, second)
            : (second, first);
        final pair = StationDuplicatePair(
          first: ordered.$1,
          second: ordered.$2,
          distanceMeters: distance,
        );
        pairsByKey.putIfAbsent(pair.key, () => pair);
      }
    }
  }

  return pairsByKey.values.toList()..sort((first, second) {
    final governorateComparison = normalizeArabic(first.first.governorate ?? '')
        .compareTo(normalizeArabic(second.first.governorate ?? ''));
    if (governorateComparison != 0) return governorateComparison;
    final nameComparison = normalizeArabic(first.first.name ?? '')
        .compareTo(normalizeArabic(second.first.name ?? ''));
    if (nameComparison != 0) return nameComparison;
    return first.distanceMeters.compareTo(second.distanceMeters);
  });
}

double stationDistanceMeters(
  StationDuplicateCandidate first,
  StationDuplicateCandidate second,
) {
  if (!_hasCoordinates(first) || !_hasCoordinates(second)) {
    return double.infinity;
  }
  const earthRadiusMeters = 6371000.0;
  double radians(double degrees) => degrees * math.pi / 180;
  final firstLatitude = radians(first.lat!);
  final secondLatitude = radians(second.lat!);
  final latitudeDelta = secondLatitude - firstLatitude;
  final longitudeDelta = radians(second.lng! - first.lng!);
  final haversine =
      math.pow(math.sin(latitudeDelta / 2), 2) +
      math.cos(firstLatitude) *
          math.cos(secondLatitude) *
          math.pow(math.sin(longitudeDelta / 2), 2);
  final boundedHaversine = haversine.clamp(0.0, 1.0).toDouble();
  return 2 * earthRadiusMeters * math.asin(math.sqrt(boundedHaversine));
}

bool _hasCoordinates(StationDuplicateCandidate station) =>
    !station.isHidden &&
    ((station.name?.trim().isNotEmpty ?? false) ||
        (station.englishName?.trim().isNotEmpty ?? false)) &&
    station.governorate != null &&
    station.governorate!.trim().isNotEmpty &&
    station.lat != null &&
    station.lng != null &&
    station.lat!.isFinite &&
    station.lng!.isFinite &&
    station.lat! >= -90 &&
    station.lat! <= 90 &&
    station.lng! >= -180 &&
    station.lng! <= 180;
