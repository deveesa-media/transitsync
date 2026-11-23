import 'dart:math' as math;

import '../models/analytics.dart';
import '../models/enums.dart';
import '../models/governorate.dart';
import '../models/localized_text.dart';
import '../models/network.dart';
import '../models/trip.dart';
import 'cairo_metro.dart';
import 'transit_repository.dart';

class _GovDef {
  const _GovDef({
    required this.id,
    required this.en,
    required this.ar,
    required this.fr,
    required this.es,
    required this.lat,
    required this.lng,
    required this.capitalEn,
    required this.capitalAr,
    this.openData = false,
  });

  final String id;
  final String en;
  final String ar;
  final String fr;
  final String es;
  final double lat;
  final double lng;
  final String capitalEn;
  final String capitalAr;
  final bool openData;
}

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

/// Prototype data. Everything here is SIMULATED, including the trips.
///
/// * All 27 governorates exist, each with two sample places.
/// * Cairo, Giza and Alexandria have open GTFS data that a backend can import
///   later (see docs/data-sources.md). Until then they are simulated too.
class MockTransitRepository implements TransitRepository {
  MockTransitRepository({this.latency = const Duration(milliseconds: 450)});

  final Duration latency;

  static const _govDefs = <_GovDef>[
    _GovDef(
      id: 'cairo',
      en: 'Cairo',
      ar: 'القاهرة',
      fr: 'Le Caire',
      es: 'El Cairo',
      lat: 30.04,
      lng: 31.24,
      capitalEn: 'Cairo',
      capitalAr: 'القاهرة',
      openData: true,
    ),
    _GovDef(
      id: 'giza',
      en: 'Giza',
      ar: 'الجيزة',
      fr: 'Gizeh',
      es: 'Guiza',
      lat: 30.01,
      lng: 31.21,
      capitalEn: 'Giza',
      capitalAr: 'الجيزة',
      openData: true,
    ),
    _GovDef(
      id: 'alexandria',
      en: 'Alexandria',
      ar: 'الإسكندرية',
      fr: 'Alexandrie',
      es: 'Alejandría',
      lat: 31.2,
      lng: 29.92,
      capitalEn: 'Alexandria',
      capitalAr: 'الإسكندرية',
      openData: true,
    ),
    _GovDef(
      id: 'qalyubia',
      en: 'Qalyubia',
      ar: 'القليوبية',
      fr: 'Qalyubiya',
      es: 'Qalyubia',
      lat: 30.46,
      lng: 31.18,
      capitalEn: 'Banha',
      capitalAr: 'بنها',
      openData: false,
    ),
    _GovDef(
      id: 'sharqia',
      en: 'Sharqia',
      ar: 'الشرقية',
      fr: 'Charqiya',
      es: 'Sharqia',
      lat: 30.58,
      lng: 31.5,
      capitalEn: 'Zagazig',
      capitalAr: 'الزقازيق',
      openData: false,
    ),
    _GovDef(
      id: 'dakahlia',
      en: 'Dakahlia',
      ar: 'الدقهلية',
      fr: 'Dakahlia',
      es: 'Dakahlia',
      lat: 31.04,
      lng: 31.38,
      capitalEn: 'Mansoura',
      capitalAr: 'المنصورة',
      openData: false,
    ),
    _GovDef(
      id: 'gharbia',
      en: 'Gharbia',
      ar: 'الغربية',
      fr: 'Gharbiya',
      es: 'Gharbia',
      lat: 30.79,
      lng: 31.0,
      capitalEn: 'Tanta',
      capitalAr: 'طنطا',
      openData: false,
    ),
    _GovDef(
      id: 'monufia',
      en: 'Monufia',
      ar: 'المنوفية',
      fr: 'Menoufia',
      es: 'Monufia',
      lat: 30.56,
      lng: 31.01,
      capitalEn: 'Shebin El-Kom',
      capitalAr: 'شبين الكوم',
      openData: false,
    ),
    _GovDef(
      id: 'beheira',
      en: 'Beheira',
      ar: 'البحيرة',
      fr: 'Béhéra',
      es: 'Beheira',
      lat: 31.03,
      lng: 30.47,
      capitalEn: 'Damanhour',
      capitalAr: 'دمنهور',
      openData: false,
    ),
    _GovDef(
      id: 'kafr-el-sheikh',
      en: 'Kafr El-Sheikh',
      ar: 'كفر الشيخ',
      fr: 'Kafr el-Cheikh',
      es: 'Kafr el-Sheij',
      lat: 31.11,
      lng: 30.94,
      capitalEn: 'Kafr El-Sheikh',
      capitalAr: 'كفر الشيخ',
      openData: false,
    ),
    _GovDef(
      id: 'damietta',
      en: 'Damietta',
      ar: 'دمياط',
      fr: 'Damiette',
      es: 'Damieta',
      lat: 31.42,
      lng: 31.81,
      capitalEn: 'Damietta',
      capitalAr: 'دمياط',
      openData: false,
    ),
    _GovDef(
      id: 'port-said',
      en: 'Port Said',
      ar: 'بورسعيد',
      fr: 'Port-Saïd',
      es: 'Port Said',
      lat: 31.26,
      lng: 32.3,
      capitalEn: 'Port Said',
      capitalAr: 'بورسعيد',
      openData: false,
    ),
    _GovDef(
      id: 'ismailia',
      en: 'Ismailia',
      ar: 'الإسماعيلية',
      fr: 'Ismaïlia',
      es: 'Ismailia',
      lat: 30.6,
      lng: 32.27,
      capitalEn: 'Ismailia',
      capitalAr: 'الإسماعيلية',
      openData: false,
    ),
    _GovDef(
      id: 'suez',
      en: 'Suez',
      ar: 'السويس',
      fr: 'Suez',
      es: 'Suez',
      lat: 29.97,
      lng: 32.55,
      capitalEn: 'Suez',
      capitalAr: 'السويس',
      openData: false,
    ),
    _GovDef(
      id: 'north-sinai',
      en: 'North Sinai',
      ar: 'شمال سيناء',
      fr: 'Nord-Sinaï',
      es: 'Sinaí del Norte',
      lat: 31.13,
      lng: 33.8,
      capitalEn: 'Arish',
      capitalAr: 'العريش',
      openData: false,
    ),
    _GovDef(
      id: 'south-sinai',
      en: 'South Sinai',
      ar: 'جنوب سيناء',
      fr: 'Sud-Sinaï',
      es: 'Sinaí del Sur',
      lat: 28.24,
      lng: 33.62,
      capitalEn: 'El-Tor',
      capitalAr: 'الطور',
      openData: false,
    ),
    _GovDef(
      id: 'matrouh',
      en: 'Matrouh',
      ar: 'مطروح',
      fr: 'Matrouh',
      es: 'Matruh',
      lat: 31.35,
      lng: 27.24,
      capitalEn: 'Marsa Matruh',
      capitalAr: 'مرسى مطروح',
      openData: false,
    ),
    _GovDef(
      id: 'fayoum',
      en: 'Fayoum',
      ar: 'الفيوم',
      fr: 'Fayoum',
      es: 'Fayún',
      lat: 29.31,
      lng: 30.84,
      capitalEn: 'Fayoum',
      capitalAr: 'الفيوم',
      openData: false,
    ),
    _GovDef(
      id: 'beni-suef',
      en: 'Beni Suef',
      ar: 'بني سويف',
      fr: 'Beni Souef',
      es: 'Beni Suef',
      lat: 29.07,
      lng: 31.1,
      capitalEn: 'Beni Suef',
      capitalAr: 'بني سويف',
      openData: false,
    ),
    _GovDef(
      id: 'minya',
      en: 'Minya',
      ar: 'المنيا',
      fr: 'Minya',
      es: 'Minia',
      lat: 28.11,
      lng: 30.75,
      capitalEn: 'Minya',
      capitalAr: 'المنيا',
      openData: false,
    ),
    _GovDef(
      id: 'assiut',
      en: 'Assiut',
      ar: 'أسيوط',
      fr: 'Assiout',
      es: 'Asiut',
      lat: 27.18,
      lng: 31.18,
      capitalEn: 'Assiut',
      capitalAr: 'أسيوط',
      openData: false,
    ),
    _GovDef(
      id: 'sohag',
      en: 'Sohag',
      ar: 'سوهاج',
      fr: 'Sohag',
      es: 'Sohag',
      lat: 26.56,
      lng: 31.7,
      capitalEn: 'Sohag',
      capitalAr: 'سوهاج',
      openData: false,
    ),
    _GovDef(
      id: 'qena',
      en: 'Qena',
      ar: 'قنا',
      fr: 'Qéna',
      es: 'Qena',
      lat: 26.16,
      lng: 32.72,
      capitalEn: 'Qena',
      capitalAr: 'قنا',
      openData: false,
    ),
    _GovDef(
      id: 'luxor',
      en: 'Luxor',
      ar: 'الأقصر',
      fr: 'Louxor',
      es: 'Luxor',
      lat: 25.69,
      lng: 32.64,
      capitalEn: 'Luxor',
      capitalAr: 'الأقصر',
      openData: false,
    ),
    _GovDef(
      id: 'aswan',
      en: 'Aswan',
      ar: 'أسوان',
      fr: 'Assouan',
      es: 'Asuán',
      lat: 24.09,
      lng: 32.9,
      capitalEn: 'Aswan',
      capitalAr: 'أسوان',
      openData: false,
    ),
    _GovDef(
      id: 'red-sea',
      en: 'Red Sea',
      ar: 'البحر الأحمر',
      fr: 'Mer Rouge',
      es: 'Mar Rojo',
      lat: 27.26,
      lng: 33.81,
      capitalEn: 'Hurghada',
      capitalAr: 'الغردقة',
      openData: false,
    ),
    _GovDef(
      id: 'new-valley',
      en: 'New Valley',
      ar: 'الوادي الجديد',
      fr: 'Nouvelle-Vallée',
      es: 'Nuevo Valle',
      lat: 25.45,
      lng: 30.55,
      capitalEn: 'Kharga',
      capitalAr: 'الخارجة',
      openData: false,
    ),
  ];

  static final List<Governorate> _governorates = <Governorate>[
    for (final g in _govDefs)
      Governorate(
        id: g.id,
        name: LocalizedText({'en': g.en, 'ar': g.ar, 'fr': g.fr, 'es': g.es}),
        latitude: g.lat,
        longitude: g.lng,
        hasOpenData: g.openData,
      ),
  ];

  /// Governorates without a railway service in this simulation.
  static const _noRail = <String>{
    'red-sea',
    'north-sinai',
    'south-sinai',
    'new-valley',
  };

  /// Trips inside this area use the metro + bus model.
  static const _greaterCairo = <String>{'cairo', 'giza', 'qalyubia'};

  /// Places that are not metro stations. Cairo and Giza get the whole metro
  /// network from [CairoMetro]; Alexandria is hand-picked.
  static const _handPicked = <Station>[
    Station(id: 'nasr-city', name: LocalizedText({'en': 'Nasr City', 'ar': 'مدينة نصر'}), governorateId: 'cairo'),
    Station(id: 'alex-misr', name: LocalizedText({'en': 'Misr Station', 'ar': 'محطة مصر'}), governorateId: 'alexandria'),
    Station(id: 'alex-raml', name: LocalizedText({'en': 'Raml Station', 'ar': 'محطة الرمل'}), governorateId: 'alexandria'),
    Station(id: 'alex-montaza', name: LocalizedText({'en': 'Montaza', 'ar': 'المنتزه'}), governorateId: 'alexandria'),
    Station(id: 'alex-abu-qir', name: LocalizedText({'en': 'Abu Qir', 'ar': 'أبو قير'}), governorateId: 'alexandria'),
  ];

  /// The metro network, a few hand-picked places, and two sample places
  /// (center + main station) in every other governorate capital.
  static final List<Station> _stations = _buildStations();

  static List<Station> _buildStations() {
    final result = <Station>[...CairoMetro.stations, ..._handPicked];
    for (final g in _govDefs) {
      final hasHandPicked = g.id == 'cairo' || g.id == 'giza' || g.id == 'alexandria';
      if (hasHandPicked) continue;
      result
        ..add(
          Station(
            id: '${g.id}-center',
            governorateId: g.id,
            name: LocalizedText({
              'en': '${g.capitalEn} Center',
              'ar': 'وسط ${g.capitalAr}',
              'fr': 'Centre de ${g.capitalEn}',
              'es': 'Centro de ${g.capitalEn}',
            }),
          ),
        )
        ..add(
          Station(
            id: '${g.id}-main',
            governorateId: g.id,
            name: LocalizedText({
              'en': '${g.capitalEn} Main Station',
              'ar': 'محطة ${g.capitalAr} الرئيسية',
              'fr': 'Gare principale de ${g.capitalEn}',
              'es': 'Estación principal de ${g.capitalEn}',
            }),
          ),
        );
    }
    return result;
  }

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
      code: 'M3',
      mode: TransitMode.metro,
      name: LocalizedText({'en': 'Adly Mansour – Rod El-Farag Corridor', 'ar': 'عدلي منصور – محور روض الفرج'}),
      dailyScale: 2600,
      loadPercent: 72,
      vehiclesNow: 12,
      vehiclesSuggested: 12,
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
  Future<List<Governorate>> getGovernorates() => _respond(() => _governorates);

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

    final base = q.departMinuteOfDay ?? _nowMinute();
    final peak = _isPeak(base);

    final inGreaterCairo = _greaterCairo.contains(from.governorateId) &&
        _greaterCairo.contains(to.governorateId);
    return inGreaterCairo
        ? _greaterCairoTrips(q, from, to, base, peak)
        : _regionalTrips(q, from, to, base, peak);
  }

  /// Cairo, Giza and Qalyubia: the real metro network first (when both places
  /// are metro stations), then road alternatives. Times are simulated:
  /// 2.2 minutes per station and 5 minutes to change lines.
  List<Trip> _greaterCairoTrips(
    TripQuery q,
    Station from,
    Station to,
    int base,
    bool peak,
  ) {
    final seed = _seed(from.id, to.id);
    final route = CairoMetro.network.route(from.id, to.id);
    final km = 6 + (seed % 13).toDouble();

    return <Trip>[
      if (route != null) _metroTrip(q, route, base, peak, seed),
      _roadTrip(
        q,
        from,
        to,
        base,
        n: 2,
        mode: TransitMode.microbus,
        line: 'MB${seed % 9 + 1}',
        ride: (km / 22 * 60).round() + 4,
        wait: 4 + seed % 4,
        crowd: peak ? CrowdLevel.high : CrowdLevel.medium,
      ),
      _roadTrip(
        q,
        from,
        to,
        base,
        n: 3,
        mode: TransitMode.bus,
        line: 'B${seed % 30 + 1}',
        ride: (km / 18 * 60).round() + 5,
        wait: 8 + seed % 5,
        crowd: peak ? CrowdLevel.medium : CrowdLevel.low,
      ),
    ];
  }

  Trip _metroTrip(
    TripQuery q,
    MetroRoute route,
    int base,
    bool peak,
    int seed,
  ) {
    final transfers = route.transfers;
    final firstWait = 2 + seed % 4;
    final wait = firstWait + 3 * transfers;
    final legs = <TripLeg>[];
    var rideTotal = 0;
    for (var i = 0; i < route.segments.length; i++) {
      final segment = route.segments[i];
      // Changing lines costs a short walk between platforms.
      final minutes = MetroNetwork.rideMinutes(segment.stops) + (i > 0 ? 2 : 0);
      rideTotal += minutes;
      legs.add(
        TripLeg(
          mode: TransitMode.metro,
          lineCode: segment.lineCode,
          from: _station(segment.fromId)!.name,
          to: _station(segment.toId)!.name,
          minutes: minutes,
        ),
      );
    }
    return Trip(
      id: '${q.fromId}~${q.toId}~$base~1',
      departureMinuteOfDay: (base + firstWait) % 1440,
      totalMinutes: wait + rideTotal,
      waitMinutes: wait,
      transfers: transfers,
      crowd: peak ? CrowdLevel.high : CrowdLevel.low,
      crowdSource: CrowdSource.live,
      isLive: true,
      legs: legs,
    );
  }

  Trip _roadTrip(
    TripQuery q,
    Station from,
    Station to,
    int base, {
    required int n,
    required TransitMode mode,
    required String line,
    required int ride,
    required int wait,
    required CrowdLevel crowd,
  }) {
    return Trip(
      id: '${q.fromId}~${q.toId}~$base~$n',
      departureMinuteOfDay: (base + wait) % 1440,
      totalMinutes: ride + wait,
      waitMinutes: wait,
      transfers: 0,
      crowd: crowd,
      crowdSource: CrowdSource.predicted,
      isLive: false,
      legs: <TripLeg>[
        TripLeg(
          mode: mode,
          lineCode: line,
          from: from.name,
          to: to.name,
          minutes: ride,
        ),
      ],
    );
  }

  /// Everything else: local trips inside one governorate, or trips between
  /// governorates (train where the simulation has rail, otherwise bus).
  /// Times come from a distance estimate, so they are rough on purpose.
  List<Trip> _regionalTrips(
    TripQuery q,
    Station from,
    Station to,
    int base,
    bool peak,
  ) {
    final seed = _seed(from.id, to.id);

    Trip make({
      required int n,
      required TransitMode mode,
      required String line,
      required int ride,
      required int wait,
      required CrowdLevel crowd,
    }) {
      return Trip(
        id: '${q.fromId}~${q.toId}~$base~$n',
        departureMinuteOfDay: (base + wait) % 1440,
        totalMinutes: ride + wait,
        waitMinutes: wait,
        transfers: 0,
        crowd: crowd,
        crowdSource: CrowdSource.predicted,
        isLive: false,
        legs: <TripLeg>[
          TripLeg(
            mode: mode,
            lineCode: line,
            from: from.name,
            to: to.name,
            minutes: ride,
          ),
        ],
      );
    }

    final microLine = 'MB${seed % 9 + 1}';
    final busLine = 'B${seed % 30 + 1}';

    if (from.governorateId == to.governorateId) {
      final km = 5 + (seed % 9).toDouble();
      return <Trip>[
        make(
          n: 1,
          mode: TransitMode.microbus,
          line: microLine,
          ride: (km / 22 * 60).round() + 4,
          wait: 4 + seed % 4,
          crowd: peak ? CrowdLevel.high : CrowdLevel.medium,
        ),
        make(
          n: 2,
          mode: TransitMode.bus,
          line: busLine,
          ride: (km / 18 * 60).round() + 5,
          wait: 8 + seed % 5,
          crowd: peak ? CrowdLevel.medium : CrowdLevel.low,
        ),
      ];
    }

    final fromGov = _governorate(from.governorateId);
    final toGov = _governorate(to.governorateId);
    final km = (fromGov == null || toGov == null)
        ? 80.0
        : math.max(
            20.0,
            _haversineKm(
                  fromGov.latitude,
                  fromGov.longitude,
                  toGov.latitude,
                  toGov.longitude,
                ) *
                1.25,
          );
    final hasRail = !_noRail.contains(from.governorateId) &&
        !_noRail.contains(to.governorateId);

    return <Trip>[
      if (hasRail)
        make(
          n: 1,
          mode: TransitMode.train,
          line: '',
          ride: (km / 70 * 60).round() + 10,
          wait: 10 + seed % 12,
          crowd: CrowdLevel.medium,
        ),
      make(
        n: 2,
        mode: TransitMode.microbus,
        line: microLine,
        ride: (km / 70 * 60).round() + 6,
        wait: 5 + seed % 6,
        crowd: peak ? CrowdLevel.high : CrowdLevel.medium,
      ),
      make(
        n: 3,
        mode: TransitMode.bus,
        line: busLine,
        ride: (km / 55 * 60).round() + 8,
        wait: 8 + seed % 8,
        crowd: CrowdLevel.low,
      ),
    ];
  }

  Station? _station(String id) {
    for (final station in _stations) {
      if (station.id == id) return station;
    }
    return null;
  }

  Governorate? _governorate(String id) {
    for (final governorate in _governorates) {
      if (governorate.id == id) return governorate;
    }
    return null;
  }

  /// Stable pseudo-random number from two ids (same input, same trips).
  int _seed(String a, String b) {
    var value = 0;
    for (final unit in '$a|$b'.codeUnits) {
      value = (value * 31 + unit) & 0x7fffffff;
    }
    return value;
  }

  double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const earthRadiusKm = 6371.0;
    final dLat = _radians(lat2 - lat1);
    final dLon = _radians(lon2 - lon1);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_radians(lat1)) *
            math.cos(_radians(lat2)) *
            math.pow(math.sin(dLon / 2), 2);
    return 2 * earthRadiusKm * math.asin(math.sqrt(a));
  }

  double _radians(double degrees) => degrees * math.pi / 180;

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
