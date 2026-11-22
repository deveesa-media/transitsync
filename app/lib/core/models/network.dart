import 'package:flutter/foundation.dart';

import 'enums.dart';
import 'localized_text.dart';

@immutable
class Station {
  const Station({required this.id, required this.name});

  final String id;
  final LocalizedText name;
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
