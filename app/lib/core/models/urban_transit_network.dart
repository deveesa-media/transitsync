import 'package:flutter/foundation.dart';

import 'transit_data.dart';

enum UrbanTransportMode {
  metro('metro', 'metro_stations', 'المترو'),
  lrt('lrt', 'lrt_stations', 'القطار الكهربائي الخفيف'),
  monorail('monorail', 'monorail_stations', 'المونوريل'),
  brt('brt', 'brt_stations', 'الأتوبيس الترددي');

  const UrbanTransportMode(this.json, this.stationsCollection, this.label);

  final String json;
  final String stationsCollection;
  final String label;

  static UrbanTransportMode parse(String value) => values.firstWhere(
    (mode) => mode.json == value,
    orElse: () => throw FormatException('Unknown urban transport mode: $value'),
  );

  TransportType get transportType => switch (this) {
    UrbanTransportMode.metro => TransportType.metro,
    UrbanTransportMode.lrt => TransportType.lrt,
    UrbanTransportMode.monorail => TransportType.monorail,
    UrbanTransportMode.brt => TransportType.brt,
  };
}

@immutable
class NetworkFareBand {
  const NetworkFareBand({
    required this.minStations,
    required this.maxStations,
    required this.priceEgp,
  });

  factory NetworkFareBand.fromJson(Map<String, dynamic> json) {
    final min = json['minStations'];
    final max = json['maxStations'];
    final price = json['priceEgp'];
    if (min is! int ||
        min < 1 ||
        (max != null && (max is! int || max < min)) ||
        price is! num ||
        !price.isFinite ||
        price < 0 ||
        price > 10000) {
      throw const FormatException('Invalid urban transit fare band.');
    }
    return NetworkFareBand(
      minStations: min,
      maxStations: max as int?,
      priceEgp: price.toDouble(),
    );
  }

  final int minStations;
  final int? maxStations;
  final double priceEgp;

  bool includes(int stationCount) =>
      stationCount >= minStations &&
      (maxStations == null || stationCount <= maxStations!);

  Map<String, Object?> toJson() => {
    'minStations': minStations,
    'maxStations': maxStations,
    'priceEgp': priceEgp,
  };
}

@immutable
class NetworkOperatingSettings {
  const NetworkOperatingSettings({
    this.firstTrip,
    this.lastTrip,
    this.peakFrequency,
    this.offPeakFrequency,
  });

  final String? firstTrip;
  final String? lastTrip;
  final int? peakFrequency;
  final int? offPeakFrequency;
}

@immutable
class NetworkStation {
  const NetworkStation({
    required this.id,
    required this.lineId,
    required this.name,
    required this.order,
    required this.mode,
    this.lat,
    this.lng,
    this.lineName,
    this.lineColor,
    this.stationListStatus,
    this.expectedStationCount,
    this.coordinateSource,
    this.coordinateSourceUrl,
    this.coordinateSourceRef,
    this.isVerified = false,
  });

  factory NetworkStation.fromFirestore(
    UrbanTransportMode mode,
    Map<String, dynamic> data,
  ) {
    final id = data['id'];
    final lineId = data['lineId'];
    final name = data['name'];
    final order = data['order'];
    final rawLat = data['lat'];
    final rawLng = data['lng'];
    final coordinates = normalizeUrbanCoordinateOrder(rawLat, rawLng);
    final lat = coordinates.lat;
    final lng = coordinates.lng;
    final lineName = data['lineName'];
    final lineColor = data['lineColor'];
    final stationListStatus = data['stationListStatus'];
    final expectedStationCount = data['expectedStationCount'];
    final coordinateSource = data['coordinateSource'];
    final coordinateSourceUrl = data['coordinateSourceUrl'];
    final coordinateSourceRef = data['coordinateSourceRef'];
    final isVerified = data['isVerified'];
    if (id is! String ||
        id.isEmpty ||
        id.length > 128 ||
        lineId is! String ||
        lineId.isEmpty ||
        lineId.length > 80 ||
        name is! String ||
        name.trim().isEmpty ||
        name.length > 120 ||
        order is! int ||
        order < 0 ||
        order > 250 ||
        (lat != null && (lat is! num || lat < -90 || lat > 90)) ||
        (lng != null && (lng is! num || lng < -180 || lng > 180)) ||
        (lat == null) != (lng == null) ||
        (lineName != null &&
            (lineName is! String ||
                lineName.trim().isEmpty ||
                lineName.length > 120)) ||
        (lineColor != null &&
            (lineColor is! String ||
                !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(lineColor))) ||
        (stationListStatus != null &&
            (stationListStatus is! String || stationListStatus.length > 300)) ||
        (expectedStationCount != null &&
            (expectedStationCount is! int ||
                expectedStationCount < 1 ||
                expectedStationCount > 250)) ||
        (coordinateSource != null && coordinateSource != 'openstreetmap') ||
        (coordinateSourceUrl != null &&
            (coordinateSourceUrl is! String ||
                coordinateSourceUrl.length > 2048)) ||
        (coordinateSourceRef != null &&
            (coordinateSourceRef is! String ||
                coordinateSourceRef.length > 2048)) ||
        (isVerified != null && isVerified is! bool) ||
        (isVerified == true &&
            (lat == null ||
                lng == null ||
                coordinateSource != 'openstreetmap' ||
                coordinateSourceUrl is! String ||
                coordinateSourceUrl.isEmpty))) {
      throw FormatException(
        'Invalid ${mode.stationsCollection} station document.',
      );
    }
    return NetworkStation(
      id: id,
      lineId: lineId,
      name: name,
      order: order,
      mode: mode,
      lat: (lat as num?)?.toDouble(),
      lng: (lng as num?)?.toDouble(),
      lineName: lineName as String?,
      lineColor: lineColor as String?,
      stationListStatus: stationListStatus as String?,
      expectedStationCount: expectedStationCount as int?,
      coordinateSource: coordinateSource as String?,
      coordinateSourceUrl: coordinateSourceUrl as String?,
      coordinateSourceRef: coordinateSourceRef as String?,
      isVerified: isVerified == true,
    );
  }

  final String id;
  final String lineId;
  final String name;
  final int order;
  final UrbanTransportMode mode;
  final double? lat;
  final double? lng;
  final String? lineName;
  final String? lineColor;
  final String? stationListStatus;
  final int? expectedStationCount;
  final String? coordinateSource;
  final String? coordinateSourceUrl;
  final String? coordinateSourceRef;
  final bool isVerified;

  bool get hasCoordinates => lat != null && lng != null;

  String get documentId => '$lineId--$id';

  Map<String, Object?> toFirestore() => {
    'id': id,
    'lineId': lineId,
    'name': name,
    'order': order,
    'lat': lat,
    'lng': lng,
    'lineName': lineName,
    'lineColor': lineColor,
    'stationListStatus': stationListStatus,
    'expectedStationCount': expectedStationCount,
    'coordinateSource': coordinateSource,
    'coordinateSourceUrl': coordinateSourceUrl,
    'coordinateSourceRef': coordinateSourceRef,
    'isVerified': isVerified,
  };
}

({Object? lat, Object? lng}) normalizeUrbanCoordinateOrder(
  Object? latitude,
  Object? longitude,
) {
  if (latitude is! num || longitude is! num) {
    return (lat: latitude, lng: longitude);
  }
  final lat = latitude.toDouble();
  final lng = longitude.toDouble();
  final looksLikeSwappedCairoPair =
      lat >= 30.5 && lat <= 32.5 && lng >= 29 && lng <= 31.7 && lat > lng;
  return looksLikeSwappedCairoPair
      ? (lat: lng, lng: lat)
      : (lat: lat, lng: lng);
}

@immutable
class NetworkLine {
  const NetworkLine({
    required this.id,
    required this.name,
    required this.color,
    required this.mode,
    required this.stations,
    this.expectedStationCount,
    this.firstTrip,
    this.lastTrip,
    this.peakFrequency,
    this.offPeakFrequency,
    this.stationListStatus,
  });

  final String id;
  final String name;
  final String color;
  final UrbanTransportMode mode;
  final List<NetworkStation> stations;
  final int? expectedStationCount;
  final String? firstTrip;
  final String? lastTrip;
  final int? peakFrequency;
  final int? offPeakFrequency;
  final String? stationListStatus;

  bool get isVerified =>
      stationListStatus == null &&
      expectedStationCount != null &&
      stations.length == expectedStationCount &&
      stations.isNotEmpty &&
      stations.every((station) => station.name.trim().isNotEmpty);

  Map<String, Object?> toFirestore() => {
    'id': id,
    'name': name,
    'color': color,
    'firstTrip': firstTrip,
    'lastTrip': lastTrip,
    'peakFrequency': peakFrequency,
    'offPeakFrequency': offPeakFrequency,
  };
}

@immutable
class UrbanTransitNetworkData {
  const UrbanTransitNetworkData({
    required this.lines,
    required this.fareBands,
    required this.operatingSettings,
  });

  factory UrbanTransitNetworkData.empty() => UrbanTransitNetworkData(
    lines: const [],
    fareBands: {
      for (final mode in UrbanTransportMode.values)
        mode: const <NetworkFareBand>[],
    },
    operatingSettings: {
      for (final mode in UrbanTransportMode.values)
        mode: const NetworkOperatingSettings(),
    },
  );

  final List<NetworkLine> lines;
  final Map<UrbanTransportMode, List<NetworkFareBand>> fareBands;
  final Map<UrbanTransportMode, NetworkOperatingSettings> operatingSettings;

  List<NetworkLine> linesFor(UrbanTransportMode mode) =>
      lines.where((line) => line.mode == mode).toList(growable: false);

  List<NetworkFareBand> faresFor(UrbanTransportMode mode) =>
      fareBands[mode] ?? const [];

  NetworkOperatingSettings settingsFor(UrbanTransportMode mode) =>
      operatingSettings[mode] ?? const NetworkOperatingSettings();

  List<NetworkStation> stationsForLine(String lineId) =>
      lines.where((line) => line.id == lineId).firstOrNull?.stations ??
      const [];

  UrbanTransitNetworkData withFirestoreData({
    required List<NetworkLine> metroLines,
    required Map<UrbanTransportMode, List<NetworkStation>> stations,
    required Map<UrbanTransportMode, List<NetworkFareBand>> fares,
    required Map<UrbanTransportMode, NetworkOperatingSettings> settings,
  }) {
    final mergedLines = <NetworkLine>[];
    for (final line in lines) {
      final remoteLine = line.mode == UrbanTransportMode.metro
          ? metroLines.where((item) => item.id == line.id).firstOrNull
          : null;
      final remoteStations = stations[line.mode]
          ?.where((station) => station.lineId == line.id)
          .toList(growable: false);
      mergedLines.add(
        NetworkLine(
          id: line.id,
          name: remoteLine?.name ?? line.name,
          color: remoteLine?.color ?? line.color,
          mode: line.mode,
          firstTrip: remoteLine?.firstTrip ?? line.firstTrip,
          lastTrip: remoteLine?.lastTrip ?? line.lastTrip,
          peakFrequency: remoteLine?.peakFrequency ?? line.peakFrequency,
          offPeakFrequency:
              remoteLine?.offPeakFrequency ?? line.offPeakFrequency,
          stationListStatus: line.stationListStatus,
          expectedStationCount: line.expectedStationCount,
          stations: remoteStations ?? line.stations,
        ),
      );
    }
    for (final line in metroLines) {
      if (!mergedLines.any((item) => item.id == line.id)) {
        mergedLines.add(line);
      }
    }
    for (final mode in UrbanTransportMode.values) {
      final groupedStations = <String, List<NetworkStation>>{};
      for (final station in stations[mode] ?? const <NetworkStation>[]) {
        groupedStations.putIfAbsent(station.lineId, () => []).add(station);
      }
      for (final entry in groupedStations.entries) {
        final existingIndex = mergedLines.indexWhere(
          (line) => line.id == entry.key && line.mode == mode,
        );
        final existingLine = existingIndex == -1
            ? null
            : mergedLines[existingIndex];
        final lineStations = entry.value
          ..sort((first, second) => first.order.compareTo(second.order));
        final firstStation = lineStations.first;
        final expectedCount =
            firstStation.expectedStationCount ??
            existingLine?.expectedStationCount ??
            lineStations.length;
        final stationListStatus =
            firstStation.stationListStatus ??
            existingLine?.stationListStatus ??
            (lineStations.length == expectedCount &&
                    lineStations.every((station) => station.isVerified)
                ? null
                : 'مسودة - مخفية');
        final line = NetworkLine(
          id: entry.key,
          name: firstStation.lineName ?? existingLine?.name ?? entry.key,
          color:
              firstStation.lineColor ??
              existingLine?.color ??
              _defaultNetworkLineColor(mode),
          mode: mode,
          firstTrip: existingLine?.firstTrip,
          lastTrip: existingLine?.lastTrip,
          peakFrequency: existingLine?.peakFrequency,
          offPeakFrequency: existingLine?.offPeakFrequency,
          stations: List.unmodifiable(lineStations),
          expectedStationCount: expectedCount,
          stationListStatus: stationListStatus,
        );
        if (existingIndex == -1) {
          mergedLines.add(line);
        } else {
          mergedLines[existingIndex] = line;
        }
      }
    }
    return UrbanTransitNetworkData(
      lines: List.unmodifiable(mergedLines),
      fareBands: {
        for (final mode in UrbanTransportMode.values)
          mode: fares[mode] ?? faresFor(mode),
      },
      operatingSettings: {
        for (final mode in UrbanTransportMode.values)
          mode: settings[mode] ?? settingsFor(mode),
      },
    );
  }
}

String _defaultNetworkLineColor(UrbanTransportMode mode) => switch (mode) {
  UrbanTransportMode.metro => '#1976D2',
  UrbanTransportMode.lrt => '#6A1B9A',
  UrbanTransportMode.monorail => '#00897B',
  UrbanTransportMode.brt => '#EF6C00',
};
