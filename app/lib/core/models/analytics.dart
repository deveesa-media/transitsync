import 'package:flutter/foundation.dart';

import 'enums.dart';

@immutable
class OverviewStats {
  const OverviewStats({
    required this.passengersToday,
    required this.avgWaitMinutes,
    required this.busyLines,
    required this.fleetUsePercent,
  });

  final int passengersToday;
  final double avgWaitMinutes;
  final int busyLines;
  final int fleetUsePercent;
}

@immutable
class DemandPoint {
  const DemandPoint({
    required this.hour,
    required this.predicted,
    this.actual,
  });

  final int hour;
  final int predicted;

  /// Only present for hours that already happened today.
  final int? actual;
}

@immutable
class LineDemand {
  const LineDemand({
    required this.code,
    required this.mode,
    required this.points,
  });

  final String code;
  final TransitMode mode;
  final List<DemandPoint> points;

  DemandPoint get peak =>
      points.reduce((a, b) => a.predicted >= b.predicted ? a : b);
}

@immutable
class FleetAllocation {
  const FleetAllocation({
    required this.code,
    required this.mode,
    required this.current,
    required this.suggested,
  });

  final String code;
  final TransitMode mode;
  final int current;
  final int suggested;

  int get delta => suggested - current;
}

enum PerformanceMetricId { avgWait, utilization, crowdedHours }

@immutable
class PerformanceMetric {
  const PerformanceMetric({
    required this.id,
    required this.traditional,
    required this.transitSync,
    required this.lowerIsBetter,
  });

  final PerformanceMetricId id;
  final double traditional;
  final double transitSync;
  final bool lowerIsBetter;

  int get improvementPercent {
    if (traditional == 0) return 0;
    final diff =
        lowerIsBetter ? traditional - transitSync : transitSync - traditional;
    return (diff / traditional * 100).round();
  }
}
