import 'dart:convert';
import 'dart:io';

import 'package:app/core/models/backend_trip.dart';
import 'package:app/core/data/egypt_governorates.dart';
import 'package:app/core/data/firestore_transit_service.dart';
import 'package:app/core/data/json_transit_repository.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/utils/arabic_normalize.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  test('Egypt has exactly 27 administrative governorates', () {
    expect(egyptGovernorates, hasLength(27));
  });

  test('station choices contain only governorates with sourced data', () async {
    final dataset = TransitDataset.fromJson(
      jsonDecode(File('assets/data/transit_data.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    final container = ProviderContainer(
      overrides: [
        firestoreTransitServiceProvider.overrideWithValue(
          _TransitStore(dataset),
        ),
      ],
    );
    addTearDown(container.dispose);

    final governorates = await container.read(governoratesProvider.future);
    final stations = await container.read(stationsProvider.future);
    final planTripStations = await container.read(
      planTripStationsProvider.future,
    );
    final ids = governorates.map((item) => item.id).toSet();

    expect(ids, hasLength(27));
    expect(stations, hasLength(817));
    expect(planTripStations, hasLength(817));
    expect(
      planTripStations.map((station) => station.id).toSet(),
      hasLength(817),
    );
    expect(ids, stations.map((station) => station.governorateId).toSet());
    for (final id in ['cairo', 'damietta', 'minya']) {
      expect(ids, contains(id));
      expect(
        stations.where((station) => station.governorateId == id),
        isNotEmpty,
      );
    }
  });

  test(
    'station without GPS remains in its governorate and station list',
    () async {
      final data = Map<String, dynamic>.from(
        jsonDecode(File('assets/data/transit_data.json').readAsStringSync())
            as Map<String, dynamic>,
      );
      final records = List<dynamic>.from(data['stations'] as List);
      final missingGpsRecord =
          Map<String, dynamic>.from(records.first as Map<String, dynamic>)
            ..remove('lat')
            ..remove('lng');
      records[0] = missingGpsRecord;
      data['stations'] = records;

      final dataset = TransitDataset.fromJson(data);
      final repository = JsonTransitRepository(dataset: dataset);
      final stations = await repository.getStations();
      final station = stations.firstWhere(
        (item) => item.id == missingGpsRecord['id'],
      );

      expect(stations, hasLength(817));
      expect(station.hasCoordinates, isFalse);
      expect(
        stations.where((item) => item.governorateId == station.governorateId),
        isNotEmpty,
      );
    },
  );

  test('both station assets cover the requested rail corridors', () {
    const corridorGovernorates = {
      'القاهرة',
      'الجيزة',
      'القليوبية',
      'المنوفية',
      'الغربية',
      'الدقهلية',
      'الشرقية',
      'كفر الشيخ',
      'دمياط',
      'الإسكندرية',
      'بني سويف',
      'المنيا',
      'أسيوط',
      'سوهاج',
      'قنا',
      'الأقصر',
      'أسوان',
    };

    for (final path in [
      'assets/data/stations.json',
      'assets/data/transit_data.json',
    ]) {
      final dataset = TransitDataset.fromJson(
        jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>,
      );
      for (final governorate in corridorGovernorates) {
        expect(
          dataset.stations.where(
            (station) =>
                station.governorate == governorate &&
                station.types.contains(TransportType.train),
          ),
          isNotEmpty,
          reason: '$path should contain train stations in $governorate',
        );
      }

      expect(
        dataset.stations
            .singleWhere((station) => station.nameAr == 'مغاغة')
            .governorate,
        'المنيا',
        reason: path,
      );
      expect(
        dataset.stations
            .singleWhere((station) => station.nameAr == 'الفنت')
            .governorate,
        'بني سويف',
        reason: path,
      );
    }
  });

  test('Menoufia rail stations have verified names and coordinates', () {
    final dataset = TransitDataset.fromJson(
      jsonDecode(File('assets/data/stations.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    final stations = dataset.stations
        .where(
          (station) =>
              station.governorate == 'المنوفية' &&
              station.types.contains(TransportType.train),
        )
        .toList();

    expect(stations, hasLength(6));
    expect(
      stations.map((station) => station.nameAr),
      containsAll(['منوف', 'أشمون', 'شبين الكوم', 'قويسنا', 'تلا', 'الباجور']),
    );
    for (final station in stations) {
      expect(station.source, DataSource.googleMaps, reason: station.id);
      expect(station.sourceRef, startsWith('google_maps_egypt_rail_stations:'));
      expect(station.lastUpdated, '2026-11-30');
      expect(station.lat, inInclusiveRange(30, 31));
      expect(station.lng, inInclusiveRange(30, 32));
    }
  });

  test('governorate search normalizes Cairo and Alexandria spellings', () {
    bool matches(String query, String name) =>
        normalizeArabic(name).contains(normalizeArabic(query));
    expect(matches('القاهره', 'القاهرة'), isTrue);
    expect(matches('اسكندرية', 'الإسكندرية'), isTrue);
  });
}

class _TransitStore implements TransitFirestoreSource {
  _TransitStore(this.dataset);

  final TransitDataset dataset;

  @override
  Stream<List<TransitStation>> watchStations() =>
      Stream.value(dataset.stations);

  @override
  Stream<List<Station>> watchPassengerStations() => watchStations().map(
    (stations) => stations.map(toNetworkStation).toList(growable: false),
  );

  @override
  Stream<List<TransitFare>> watchFares({bool includeDeleted = false}) =>
      Stream.value(const []);

  @override
  Stream<List<Map<String, dynamic>>> watchRoutes() => Stream.value(const []);

  @override
  Stream<List<Map<String, dynamic>>> watchSchedules() => Stream.value(const []);

  @override
  Stream<TransitDataset> watchDataset() => Stream.value(dataset);

  @override
  Future<TransitDataset> fetchDataset() async => dataset;

  @override
  Future<List<BackendTrip>> getTrips(TripQuery query) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
