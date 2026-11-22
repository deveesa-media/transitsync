import 'dart:math' as math;

import '../models/analytics.dart';
import '../models/enums.dart';
import '../models/localized_text.dart';
import '../models/network.dart';
import '../models/trip.dart';
import 'transit_repository.dart';

class _LineDef {
  const _LineDef({
    required this.code,
    required this.mode,
    required this.name,
    required this.dailyScale,
    required this.loadPercent,
    required this.vehiclesNow,
    required this.vehiclesSuggested,
    this.delayed = false,
  });

  final String code;
  final TransitMode mode;
  final LocalizedText name;
  final double dailyScale;
  final int loadPercent;
  final int vehiclesNow;
  final int vehiclesSuggested;
  final bool delayed;
}

/// Realistic-looking Cairo data for the prototype. The numbers are simulated.
class MockTransitRepository implements TransitRepository {
  MockTransitRepository({this.latency = const Duration(milliseconds: 450)});

  final Duration latency;

  static const _stations = <Station>[
    Station(id: 'helwan', name: LocalizedText({'en': 'Helwan', 'ar': 'حلوان'})),
    Station(id: 'maadi', name: LocalizedText({'en': 'Maadi', 'ar': 'المعادي'})),
    Station(
      id: 'dar-el-salam',
      name: LocalizedText({'en': 'Dar El-Salam', 'ar': 'دار السلام'}),
    ),
    Station(
      id: 'sayeda-zeinab',
      name: LocalizedText({'en': 'Sayeda Zeinab', 'ar': 'السيدة زينب'}),
    ),
    Station(
      id: 'sadat',
      name: LocalizedText({'en': 'Sadat (Downtown)', 'ar': 'السادات (وسط البلد)'}),
    ),
    Station(id: 'ramses', name: LocalizedText({'en': 'Ramses', 'ar': 'رمسيس'})),
    Station(id: 'giza', name: LocalizedText({'en': 'Giza', 'ar': 'الجيزة'})),
    Station(id: 'dokki', name: LocalizedText({'en': 'Dokki', 'ar': 'الدقي'})),
    Station(
      id: 'cairo-university',
      name: LocalizedText({'en': 'Cairo University', 'ar': 'جامعة القاهرة'}),
    ),
    Station(
      id: 'shubra',
      name: LocalizedText({'en': 'Shubra El-Kheima', 'ar': 'شبرا الخيمة'}),
    ),
    Station(
      id: 'nasr-city',
      name: LocalizedText({'en': 'Nasr City', 'ar': 'مدينة نصر'}),
    ),
    Station(
      id: 'heliopolis',
      name: LocalizedText({'en': 'Heliopolis', 'ar': 'مصر الجديدة'}),
    ),
  ];

  static const _lines = <_LineDef>[
    _LineDef(
      code: 'M1',
      mode: TransitMode.metro,
      name: LocalizedText({'en': 'Helwan – New El-Marg', 'ar': 'حلوان – المرج الجديدة'}),
      dailyScale: 3400,
      loadPercent: 86,
      vehiclesNow: 18,
      vehiclesSuggested: 20,
    ),
    _LineDef(
      code: 'M2',
      mode: TransitMode.metro,
      name: LocalizedText({'en': 'Shubra El-Kheima – El-Monib', 'ar': 'شبرا الخيمة – المنيب'}),
      dailyScale: 2900,
      loadPercent: 78,
      vehiclesNow: 14,
      vehiclesSuggested: 15,
    ),
    _LineDef(
      code: 'B7',
      mode: TransitMode.bus,
      name: LocalizedText({'en': 'Ramses – Maadi', 'ar': 'رمسيس – المعادي'}),
      dailyScale: 900,
      loadPercent: 44,
      vehiclesNow: 10,
      vehiclesSuggested: 8,
    ),
    _LineDef(
      code: 'B12',
      mode: TransitMode.bus,
      name: LocalizedText({'en': 'Giza – Nasr City', 'ar': 'الجيزة – مدينة نصر'}),
      dailyScale: 1100,
      loadPercent: 58,
      vehiclesNow: 9,
      vehiclesSuggested: 8,
    ),
    _LineDef(
      code: 'B20',
      mode: TransitMode.bus,
      name: LocalizedText({'en': 'Dokki – Heliopolis', 'ar': 'الدقي – مصر الجديدة'}),
      dailyScale: 700,
      loadPercent: 31,
      vehiclesNow: 8,
      vehiclesSuggested: 6,
    ),
    _LineDef(
      code: 'MB3',
      mode: TransitMode.microbus,
      name: LocalizedText({'en': 'Maadi – Downtown', 'ar': 'المعادي – وسط البلد'}),
      dailyScale: 1500,
      loadPercent: 91,
      vehiclesNow: 12,
      vehiclesSuggested: 14,
    ),
    _LineDef(
      code: 'MB9',
      mode: TransitMode.microbus,
      name: LocalizedText({'en': 'Shubra – Ramses', 'ar': 'شبرا – رمسيس'}),
      dailyScale: 1200,
      loadPercent: 67,
      vehiclesNow: 11,
      vehiclesSuggested: 11,
      delayed: true,
    ),
  ];

  Future<T> _respond<T>(T Function() build) async {
    await Future<void>.delayed(latency);
    return build();
  }

  // ---------------------------------------------------------------- passenger

  @override
  Future<List<Station>> getStations() => _respond(() => _stations);

  @override
  Future<List<Trip>> searchTrips(TripQuery query) =>
      _respond(() => _buildTrips(query));

  @override
  Future<Trip?> getTrip(String id) {
    return _respond<Trip?>(() {
      final parts = id.split('~');
      if (parts.length != 4) return null;
      final depart = int.tryParse(parts[2]);
      if (depart == null) return null;
      final trips = _buildTrips(
        TripQuery(fromId: parts[0], toId: parts[1], departMinuteOfDay: depart),
      );
      for (final trip in trips) {
        if (trip.id == id) return trip;
      }
      return null;
    });
  }

  List<Trip> _buildTrips(TripQuery q) {
    if (q.fromId == q.toId) return const <Trip>[];
    final from = _station(q.fromId);
    final to = _station(q.toId);
    if (from == null || to == null) return const <Trip>[];

    final hub = _hubFor(q);
    final base = q.departMinuteOfDay ?? _nowMinute();
    final peak = _isPeak(base);
    String idFor(int n) => '${q.fromId}~${q.toId}~$base~$n';

    return <Trip>[
      Trip(
        id: idFor(1),
        departureMinuteOfDay: (base + 3) % 1440,
        totalMinutes: 38,
        waitMinutes: 3,
        transfers: 1,
        crowd: peak ? CrowdLevel.medium : CrowdLevel.low,
        crowdSource: CrowdSource.live,
        isLive: true,
        legs: <TripLeg>[
          TripLeg(
            mode: TransitMode.metro,
            lineCode: 'M1',
            from: from.name,
            to: hub.name,
            minutes: 22,
          ),
          TripLeg(
            mode: TransitMode.bus,
            lineCode: 'B7',
            from: hub.name,
            to: to.name,
            minutes: 13,
          ),
        ],
      ),
      Trip(
        id: idFor(2),
        departureMinuteOfDay: (base + 6) % 1440,
        totalMinutes: 47,
        waitMinutes: 6,
        transfers: 0,
        crowd: peak ? CrowdLevel.high : CrowdLevel.medium,
        crowdSource: CrowdSource.predicted,
        isLive: false,
        legs: <TripLeg>[
          TripLeg(
            mode: TransitMode.microbus,
            lineCode: 'MB3',
            from: from.name,
            to: to.name,
            minutes: 41,
          ),
        ],
      ),
      Trip(
        id: idFor(3),
        departureMinuteOfDay: (base + 9) % 1440,
        totalMinutes: 61,
        waitMinutes: 9,
        transfers: 0,
        crowd: CrowdLevel.low,
        crowdSource: CrowdSource.predicted,
        isLive: false,
        legs: <TripLeg>[
          TripLeg(
            mode: TransitMode.bus,
            lineCode: 'B12',
            from: from.name,
            to: to.name,
            minutes: 52,
          ),
        ],
      ),
    ];
  }

  Station? _station(String id) {
    for (final station in _stations) {
      if (station.id == id) return station;
    }
    return null;
  }

  Station _hubFor(TripQuery q) {
    for (final id in const ['sadat', 'ramses', 'giza']) {
      if (id != q.fromId && id != q.toId) {
        return _stations.firstWhere((s) => s.id == id);
      }
    }
    return _stations.first;
  }

  int _nowMinute() {
    final now = DateTime.now();
    return now.hour * 60 + now.minute;
  }

  bool _isPeak(int minuteOfDay) {
    return (minuteOfDay >= 7 * 60 && minuteOfDay < 10 * 60) ||
        (minuteOfDay >= 15 * 60 && minuteOfDay < 19 * 60);
  }

  // -------------------------------------------------------------------- admin

  @override
  Future<OverviewStats> getOverview() {
    return _respond(() {
      var passengers = 0;
      for (final line in _demand()) {
        for (final point in line.points) {
          passengers += point.actual ?? 0;
        }
      }
      final busy = _lines.where((l) => l.loadPercent >= 80).length;
      return OverviewStats(
        passengersToday: passengers,
        avgWaitMinutes: 6.8,
        busyLines: busy,
        fleetUsePercent: 79,
      );
    });
  }

  @override
  Future<List<LineDemand>> getDemandForecast() => _respond(_demand);

  List<LineDemand> _demand() {
    final nowHour = DateTime.now().hour;
    return <LineDemand>[
      for (var i = 0; i < _lines.length; i++)
        LineDemand(
          code: _lines[i].code,
          mode: _lines[i].mode,
          points: <DemandPoint>[
            for (var h = 0; h < 24; h++) _point(_lines[i], i, h, nowHour),
          ],
        ),
    ];
  }

  DemandPoint _point(_LineDef line, int salt, int hour, int nowHour) {
    double bump(double center, double width) =>
        math.exp(-math.pow(hour - center, 2) / width);
    final shape = bump(8, 5) + 0.9 * bump(17.5, 7) + 0.18;
    final predicted =
        (line.dailyScale * shape * (1 + 0.05 * math.sin(hour * 1.7 + salt)))
            .round();
    final actual = hour <= nowHour
        ? (predicted * (1 + 0.06 * math.sin(hour * 2.3 + salt))).round()
        : null;
    return DemandPoint(hour: hour, predicted: predicted, actual: actual);
  }

  @override
  Future<List<LineStatus>> getLineStatuses() {
    return _respond(() {
      return <LineStatus>[
        for (final line in _lines)
          LineStatus(
            code: line.code,
            mode: line.mode,
            name: line.name,
            loadPercent: line.loadPercent,
            vehicles: line.vehiclesNow,
            health: line.delayed ? LineHealth.delayed : LineHealth.normal,
          ),
      ];
    });
  }

  @override
  Future<List<FleetAllocation>> getFleetAllocation() {
    return _respond(() {
      return <FleetAllocation>[
        for (final line in _lines)
          FleetAllocation(
            code: line.code,
            mode: line.mode,
            current: line.vehiclesNow,
            suggested: line.vehiclesSuggested,
          ),
      ];
    });
  }

  @override
  Future<List<PerformanceMetric>> getPerformance() {
    return _respond(() {
      return const <PerformanceMetric>[
        PerformanceMetric(
          id: PerformanceMetricId.avgWait,
          traditional: 11.4,
          transitSync: 6.8,
          lowerIsBetter: true,
        ),
        PerformanceMetric(
          id: PerformanceMetricId.utilization,
          traditional: 58,
          transitSync: 79,
          lowerIsBetter: false,
        ),
        PerformanceMetric(
          id: PerformanceMetricId.crowdedHours,
          traditional: 34,
          transitSync: 19,
          lowerIsBetter: true,
        ),
      ];
    });
  }
}
