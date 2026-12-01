import 'dart:convert';
import 'dart:io';

import 'package:app/core/data/egypt_governorates.dart';
import 'package:app/core/data/json_transit_repository.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/transit_providers.dart';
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
        transitRepositoryProvider.overrideWithValue(
          JsonTransitRepository(dataset: dataset),
        ),
      ],
    );
    addTearDown(container.dispose);

    final governorates = await container.read(governoratesProvider.future);
    final stations = await container.read(stationsProvider.future);
    final ids = governorates.map((item) => item.id).toSet();

    expect(ids, hasLength(27));
    expect(ids, stations.map((station) => station.governorateId).toSet());
    for (final id in ['cairo', 'damietta', 'minya']) {
      expect(ids, contains(id));
      expect(
        stations.where((station) => station.governorateId == id),
        isNotEmpty,
      );
    }
  });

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
