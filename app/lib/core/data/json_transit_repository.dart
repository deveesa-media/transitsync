import '../models/analytics.dart';
import '../models/enums.dart';
import '../models/governorate.dart';
import '../models/localized_text.dart';
import '../models/network.dart';
import '../models/transit_data.dart';
import '../models/trip.dart';
import '../services/api_service.dart';
import 'transit_repository.dart';

/// Loads typed source data through ApiService and exposes Egyptian stations.
/// Trips remain empty until the dataset contains complete timetable records.
class JsonTransitRepository implements TransitRepository {
  JsonTransitRepository({
    ApiService? apiService,
    this.dataset,
    this.datasetLoader,
  }) : _apiService = apiService ?? ApiService();

  final ApiService _apiService;
  final TransitDataset? dataset;
  final Future<TransitDataset> Function()? datasetLoader;
  List<Governorate>? _governorates;
  List<Station>? _stations;

  Future<void> _load() async {
    if (_stations != null) return;
    final data =
        dataset ?? await (datasetLoader?.call() ?? _apiService.fetchDataset());

    final govMap = <String, Governorate>{};
    final stationMap = <String, Station>{};

    for (final m in data.stations) {
      if (m.country != 'EG') continue;

      final city = m.city.trim();
      if (city.isEmpty) continue;

      final nameEn = m.nameEn.trim();
      final nameAr = m.nameAr.trim();
      if (nameEn.isEmpty && nameAr.isEmpty) continue;

      // 2. Only the 27 Egyptian governorates. Unknown city = skip.
      final governorateId = _cityToGovId(m.governorate);
      final govId = governorateId == 'unknown'
          ? _cityToGovId(city)
          : governorateId;
      if (govId == 'unknown') continue;

      final id = m.id.trim();

      // Governorate from real data
      govMap.putIfAbsent(govId, () {
        final g = _govInfo(govId);
        return Governorate(
          id: govId,
          name: LocalizedText({'en': g.$1, 'ar': g.$2, 'fr': g.$1, 'es': g.$1}),
          latitude: g.$3,
          longitude: g.$4,
          hasOpenData: true,
        );
      });

      // 3. Dedupe by ID only - NOT by name.
      // Before we deduped by name, so 50 stations named "Minya" became 1.
      // Now each real station keeps its own ID.
      if (stationMap.containsKey(id)) {
        final existing = stationMap[id]!;
        final types = m.types.map((type) => type.json).toList();
        final modes = types
            .map(_toMode)
            .whereType<TransitMode>()
            .toSet()
            .toList();
        final merged = {...existing.modes, ...modes}.toList();
        stationMap[id] = Station(
          id: existing.id,
          name: existing.name,
          governorateId: existing.governorateId,
          metroLines: existing.metroLines,
          latitude: existing.hasCoordinates ? existing.latitude : m.lat,
          longitude: existing.hasCoordinates ? existing.longitude : m.lng,
          hasCoordinates: existing.hasCoordinates || m.hasCoordinates,
          modes: merged,
          source: _preferredSource(existing.source, m.source),
          lit: _mergeLighting(existing.lit, m.lit),
        );
        continue;
      }

      final types = m.types.map((type) => type.json).toList();
      final modes = types
          .map(_toMode)
          .whereType<TransitMode>()
          .toSet()
          .toList();

      stationMap[id] = Station(
        id: id,
        name: LocalizedText({
          if (nameEn.isNotEmpty) 'en': nameEn,
          if (nameAr.isNotEmpty) 'ar': nameAr,
        }),
        governorateId: govId,
        latitude: m.lat,
        longitude: m.lng,
        hasCoordinates: m.hasCoordinates,
        modes: modes,
        source: m.source,
        lit: m.lit,
      );
    }

    _governorates = govMap.values.toList()
      ..sort((a, b) => a.name.of('en').compareTo(b.name.of('en')));
    _stations = stationMap.values.toList();
  }

  TransitMode? _toMode(String t) {
    switch (t.toLowerCase().trim()) {
      case 'metro':
      case 'subway':
        return TransitMode.metro;
      case 'monorail':
        return TransitMode.monorail;
      case 'electric_train':
      case 'light_rail':
      case 'lrt':
        return TransitMode.electricTrain;
      case 'brt':
        return TransitMode.brt;
      case 'train':
      case 'rail':
      case 'railway':
        return TransitMode.train;
      case 'tram':
        return TransitMode.tram;
      case 'bus':
        return TransitMode.bus;
      case 'microbus':
      case 'minibus':
        return TransitMode.microbus;
      case 'ferry':
        return TransitMode.ferry;
      default:
        return null;
    }
  }

  DataSource _preferredSource(DataSource first, DataSource second) {
    const priority = {
      DataSource.official: 0,
      DataSource.googleMaps: 1,
      DataSource.openData: 2,
      DataSource.osm: 3,
      DataSource.unknown: 4,
    };
    return priority[first]! <= priority[second]! ? first : second;
  }

  bool? _mergeLighting(bool? first, bool? second) {
    if (first == null) return second;
    if (second == null || first == second) return first;
    return null;
  }

  String _cityToGovId(String city) {
    var c = city.toLowerCase().trim().replaceAll(RegExp(r'\s+\d+$'), '');
    // Normalize: "El-Minya", "Al-Minya", "El Minya" -> "minya"
    c = c
        .replaceAll('el-', '')
        .replaceAll('al-', '')
        .replaceAll('el ', '')
        .replaceAll('al ', '');
    c = c.replaceAll('_', ' ').replaceAll('-', ' ').trim();
    c = c.replaceAll(RegExp(r'\s+'), ' ');

    const map = {
      'cairo': 'cairo',
      'egypt': 'cairo',
      'greater cairo': 'cairo',
      'giza': 'giza',
      'alexandria': 'alexandria',
      'qalyubia': 'qalyubia',
      'qalyubiya': 'qalyubia',
      'sharqia': 'sharqia',
      'sharqiya': 'sharqia',
      'dakahlia': 'dakahlia',
      'gharbia': 'gharbia',
      'gharbiya': 'gharbia',
      'monufia': 'monufia',
      'menoufia': 'monufia',
      'beheira': 'beheira',
      'kafr el sheikh': 'kafr-el-sheikh',
      'kafr sheikh': 'kafr-el-sheikh',
      'damietta': 'damietta',
      'port said': 'port-said',
      'ismailia': 'ismailia',
      'suez': 'suez',
      'north sinai': 'north-sinai',
      'south sinai': 'south-sinai',
      'matrouh': 'matrouh',
      'matruh': 'matrouh',
      'fayoum': 'fayoum',
      'faiyum': 'fayoum',
      'beni suef': 'beni-suef',
      'minya': 'minya',
      'minia': 'minya',
      'assiut': 'assiut',
      'asyut': 'assiut',
      'sohag': 'sohag',
      'qena': 'qena',
      'luxor': 'luxor',
      'aswan': 'aswan',
      'red sea': 'red-sea',
      'new valley': 'new-valley',
      'القاهرة': 'cairo',
      'الجيزة': 'giza',
      'الإسكندرية': 'alexandria',
      'القليوبية': 'qalyubia',
      'الشرقية': 'sharqia',
      'الدقهلية': 'dakahlia',
      'الغربية': 'gharbia',
      'المنوفية': 'monufia',
      'البحيرة': 'beheira',
      'كفر الشيخ': 'kafr-el-sheikh',
      'دمياط': 'damietta',
      'بورسعيد': 'port-said',
      'الإسماعيلية': 'ismailia',
      'السويس': 'suez',
      'شمال سيناء': 'north-sinai',
      'جنوب سيناء': 'south-sinai',
      'مطروح': 'matrouh',
      'الفيوم': 'fayoum',
      'بني سويف': 'beni-suef',
      'المنيا': 'minya',
      'أسيوط': 'assiut',
      'سوهاج': 'sohag',
      'قنا': 'qena',
      'الأقصر': 'luxor',
      'أسوان': 'aswan',
      'البحر الأحمر': 'red-sea',
      'الوادي الجديد': 'new-valley',
      // Cities inside governorates - map them to their governorate
      'maghagha': 'minya',
      'maghaghah': 'minya',
      'mallawi': 'minya',
      'melawi': 'minya',
      'samalut': 'minya',
      'abu qurqas': 'minya',
      'matay': 'minya',
      'deir mawas': 'minya',
      'bani mazar': 'minya',
      'beni mazar': 'minya',
      '6th of october': 'giza',
      'sheikh zayed': 'giza',
      'nasr city': 'cairo',
      'heliopolis': 'cairo',
      'maadi': 'cairo',
      'shubra': 'cairo',
      'shubra el kheima': 'qalyubia',
      'shubra kheima': 'qalyubia',
      'zagazig': 'sharqia',
      'mansoura': 'dakahlia',
      'tanta': 'gharbia',
      'shebin el kom': 'monufia',
      'damanhour': 'beheira',
      'banha': 'qalyubia',
      'hurghada': 'red-sea',
      'sharm el sheikh': 'south-sinai',
      'arish': 'north-sinai',
      'kharga': 'new-valley',
    };
    return map[c] ?? 'unknown';
  }

  (String, String, double, double) _govInfo(String id) {
    const infos = {
      'cairo': ('Cairo', 'القاهرة', 30.04, 31.24),
      'giza': ('Giza', 'الجيزة', 30.01, 31.21),
      'alexandria': ('Alexandria', 'الإسكندرية', 31.20, 29.92),
      'qalyubia': ('Qalyubia', 'القليوبية', 30.46, 31.18),
      'sharqia': ('Sharqia', 'الشرقية', 30.58, 31.50),
      'dakahlia': ('Dakahlia', 'الدقهلية', 31.04, 31.38),
      'gharbia': ('Gharbia', 'الغربية', 30.79, 31.00),
      'monufia': ('Monufia', 'المنوفية', 30.56, 31.01),
      'beheira': ('Beheira', 'البحيرة', 31.03, 30.47),
      'kafr-el-sheikh': ('Kafr El-Sheikh', 'كفر الشيخ', 31.11, 30.94),
      'damietta': ('Damietta', 'دمياط', 31.42, 31.81),
      'port-said': ('Port Said', 'بورسعيد', 31.26, 32.30),
      'ismailia': ('Ismailia', 'الإسماعيلية', 30.60, 32.27),
      'suez': ('Suez', 'السويس', 29.97, 32.55),
      'north-sinai': ('North Sinai', 'شمال سيناء', 31.13, 33.80),
      'south-sinai': ('South Sinai', 'جنوب سيناء', 28.24, 33.62),
      'matrouh': ('Matrouh', 'مطروح', 31.35, 27.24),
      'fayoum': ('Fayoum', 'الفيوم', 29.31, 30.84),
      'beni-suef': ('Beni Suef', 'بني سويف', 29.07, 31.10),
      'minya': ('Minya', 'المنيا', 28.11, 30.75),
      'assiut': ('Assiut', 'أسيوط', 27.18, 31.18),
      'sohag': ('Sohag', 'سوهاج', 26.56, 31.70),
      'qena': ('Qena', 'قنا', 26.16, 32.72),
      'luxor': ('Luxor', 'الأقصر', 25.69, 32.64),
      'aswan': ('Aswan', 'أسوان', 24.09, 32.90),
      'red-sea': ('Red Sea', 'البحر الأحمر', 27.26, 33.81),
      'new-valley': ('New Valley', 'الوادي الجديد', 25.45, 30.55),
    };
    return infos[id] ?? (id, id, 0.0, 0.0);
  }

  @override
  Future<List<Governorate>> getGovernorates() async {
    await _load();
    return _governorates!;
  }

  @override
  Future<List<Station>> getStations() async {
    await _load();
    return _stations!;
  }

  @override
  Future<List<Trip>> searchTrips(TripQuery _) async {
    await _load();
    return const [];
  }

  @override
  Future<Trip?> getTrip(String _) async {
    await _load();
    return null;
  }

  // Admin: NO fake demand / fleet. Return real counts only.
  @override
  Future<OverviewStats> getOverview() async {
    await _load();
    return const OverviewStats(
      passengersToday: 0,
      avgWaitMinutes: 0,
      busyLines: 0,
      fleetUsePercent: 0,
    );
  }

  @override
  Future<List<LineDemand>> getDemandForecast() async => [];
  @override
  Future<List<LineStatus>> getLineStatuses() async => [];
  @override
  Future<List<FleetAllocation>> getFleetAllocation() async => [];
  @override
  Future<List<PerformanceMetric>> getPerformance() async => [];
}
