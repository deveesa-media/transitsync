import '../models/enums.dart';
import '../models/gtfs_metro_station.dart';
import '../models/network.dart';
import '../models/transit_data.dart';
import '../services/nearest_station_service.dart';

String cleanMetroStationName(String name) {
  var candidate = name.trim();
  candidate = candidate
      .replaceFirst(
        RegExp(
          r'^رصيف(?:\s+اتجاه\s+.+?)?\s+(?:ب)?محطة\s+مترو\s+',
          unicode: true,
        ),
        '',
      )
      .replaceFirst(
        RegExp(r'^(?:محطة\s+)?مترو\s+', unicode: true, caseSensitive: false),
        '',
      )
      .replaceFirst(
        RegExp(r'^(?:subway|metro)\s+station\s+', caseSensitive: false),
        '',
      )
      .replaceFirst(
        RegExp(r'\s+(?:subway|metro)\s+station$', caseSensitive: false),
        '',
      )
      .replaceFirst(RegExp(r'\s+station$', caseSensitive: false), '')
      .replaceFirst(RegExp(r'^station\s+', caseSensitive: false), '')
      .replaceFirst(RegExp(r'^محطة\s+', unicode: true), '')
      .trim();

  final key = _metroStationNameKey(candidate);
  return switch (key) {
    'الشهداء' ||
    'الشهداءرمسيس' ||
    'shuhada' ||
    'shohadaa' ||
    'alshohadaa' ||
    'alshohadaaramses' ||
    'm1shohadaa' => 'الشهداء',
    'العتبة' || 'attaba' || 'alattaba' || 'm2attaba' => 'العتبة',
    'هليوبوليس' ||
    'الهليوبوليس' ||
    'ميدانهليوبوليس' ||
    'heliopolis' => 'هليوبوليس',
    _ =>
      _arabicLetters.hasMatch(candidate) && !_stationCode.hasMatch(candidate)
          ? candidate
          : '',
  };
}

GtfsMetroStation? matchGtfsMetroStation(
  Station station,
  Iterable<GtfsMetroStation> candidates,
) {
  final stations = candidates.toList(growable: false);
  final exact = stations.where((candidate) => candidate.id == station.id);
  if (exact.isNotEmpty) return exact.first;
  if (!_hasCoordinates(station.latitude, station.longitude)) return null;

  GtfsMetroStation? nearest;
  var nearestDistance = double.infinity;
  for (final candidate in stations) {
    if (station.metroLines.isNotEmpty &&
        !station.metroLines.contains(candidate.line)) {
      continue;
    }
    final distance = NearestStationService.distanceMeters(
      station.latitude,
      station.longitude,
      candidate.latitude,
      candidate.longitude,
    );
    if (distance < nearestDistance) {
      nearest = candidate;
      nearestDistance = distance;
    }
  }
  return nearestDistance <= 700 ? nearest : null;
}

List<Station> metroStationsOnly(
  Iterable<Station> stations, {
  bool deduplicate = true,
}) {
  final candidates = stations.where((station) => station.isMetro).toList()
    ..sort(_compareStations);
  final unique = <Station>[];
  for (final station in candidates) {
    if (deduplicate &&
        station.hasCoordinates &&
        unique.any(
          (existing) =>
              existing.hasCoordinates &&
              _sameMetroStop(
                firstName: existing.name.values['ar'] ?? existing.name.of('ar'),
                firstLatitude: existing.latitude,
                firstLongitude: existing.longitude,
                secondName: station.name.values['ar'] ?? station.name.of('ar'),
                secondLatitude: station.latitude,
                secondLongitude: station.longitude,
                sameLocationGroup:
                    existing.governorateId == station.governorateId,
              ),
        )) {
      continue;
    }
    unique.add(
      Station(
        id: station.id,
        name: station.name,
        governorateId: station.governorateId,
        metroLines: station.metroLines,
        latitude: station.latitude,
        longitude: station.longitude,
        hasCoordinates: station.hasCoordinates,
        modes: const [TransitMode.metro],
        source: station.source,
        lit: station.lit,
      ),
    );
  }
  return unique;
}

List<TransitStation> metroTransitStationsOnly(
  Iterable<TransitStation> stations,
) {
  final candidates =
      stations
          .where((station) => station.types.contains(TransportType.metro))
          .toList()
        ..sort(_compareTransitStations);
  final unique = <TransitStation>[];
  for (final station in candidates) {
    if (unique.any(
      (existing) =>
          existing.hasCoordinates &&
          station.hasCoordinates &&
          _sameMetroStop(
            firstName: existing.nameAr,
            firstLatitude: existing.lat,
            firstLongitude: existing.lng,
            secondName: station.nameAr,
            secondLatitude: station.lat,
            secondLongitude: station.lng,
            sameLocationGroup: existing.country == station.country,
          ),
    )) {
      continue;
    }
    unique.add(station);
  }
  return unique;
}

bool _sameMetroStop({
  required String firstName,
  required double firstLatitude,
  required double firstLongitude,
  required String secondName,
  required double secondLatitude,
  required double secondLongitude,
  required bool sameLocationGroup,
}) {
  final firstKey = _metroStationNameKey(cleanMetroStationName(firstName));
  final secondKey = _metroStationNameKey(cleanMetroStationName(secondName));
  if (!sameLocationGroup ||
      firstKey.isEmpty ||
      firstKey != secondKey ||
      !_hasCoordinates(firstLatitude, firstLongitude) ||
      !_hasCoordinates(secondLatitude, secondLongitude)) {
    return false;
  }
  return NearestStationService.distanceMeters(
        firstLatitude,
        firstLongitude,
        secondLatitude,
        secondLongitude,
      ) <=
      300;
}

bool _hasCoordinates(double latitude, double longitude) =>
    latitude.isFinite && longitude.isFinite && latitude != 0 && longitude != 0;

int _compareStations(Station first, Station second) {
  final priority = _stationPriority(
    first.id,
    first.source.index,
  ).compareTo(_stationPriority(second.id, second.source.index));
  return priority != 0 ? priority : first.id.compareTo(second.id);
}

int _compareTransitStations(TransitStation first, TransitStation second) {
  final priority = _stationPriority(
    first.id,
    first.source.index,
  ).compareTo(_stationPriority(second.id, second.source.index));
  return priority != 0 ? priority : first.id.compareTo(second.id);
}

int _stationPriority(String id, int sourcePriority) =>
    id.startsWith('eg-metro-') ? 0 : sourcePriority + 1;

String _metroStationNameKey(String value) => value
    .toLowerCase()
    .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
    .replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF]'), '');

final _arabicLetters = RegExp(r'[\u0600-\u06FF]');
final _stationCode = RegExp(r'^(?:m[1-3]|enr)[-_]', caseSensitive: false);
