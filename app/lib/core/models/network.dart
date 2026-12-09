import 'package:flutter/foundation.dart';

import 'enums.dart';
import 'localized_text.dart';
import 'transit_data.dart';

@immutable
class Station {
  const Station({
    required this.id,
    required this.name,
    required this.governorateId,
    this.city = '',
    this.region,
    this.metroLines = const <String>[],
    this.latitude = 0,
    this.longitude = 0,
    bool? hasCoordinates,
    this.modes = const <TransitMode>[],
    this.source = DataSource.openData,
    this.lit,
    this.verificationStatus,
    this.isDemo = false,
  }) : hasCoordinates = hasCoordinates ?? (latitude != 0 || longitude != 0);

  final String id;
  final LocalizedText name;
  final String governorateId;
  final String city;
  final String? region;

  /// Metro lines that stop here (for example `['M1', 'M2']`). Empty if none.
  final List<String> metroLines;

  // Real data from transit_data.json - no mock.
  final double latitude;
  final double longitude;
  final bool hasCoordinates;
  final List<TransitMode> modes;
  final DataSource source;
  final bool? lit;
  final String? verificationStatus;
  final bool isDemo;

  bool get isMetro => modes.contains(TransitMode.metro);
  bool get isTrain => modes.contains(TransitMode.train);
}

@immutable
class LineStatus {
  const LineStatus({
    required this.code,
    required this.mode,
    required this.name,
    required this.loadPercent,
    required this.vehicles,
    required this.health,
  });

  final String code;
  final TransitMode mode;
  final LocalizedText name;
  final int loadPercent;
  final int vehicles;
  final LineHealth health;

  CrowdLevel get crowd => crowdLevelFromLoad(loadPercent);
}
