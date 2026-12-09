import 'dart:convert';
import 'dart:io';

import 'package:app/core/data/egypt_governorates.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/services/api_service.dart';
import 'package:app/core/utils/egypt_transit_regions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Egypt has exactly 27 administrative governorates', () {
    expect(egyptGovernorates, hasLength(27));
  });

  test('station picker gets all 27 governorates regardless of data coverage', (
    ) async {
    final source = await BundledTransitDataSource().load();
    final dataset = TransitDataset(
      meta: source.meta,
      stations: [
        source.stations.firstWhere((station) => station.governorate == 'Minya'),
        source.stations.firstWhere((station) => station.governorate == 'Cairo'),
      ],
      lines: const [],
      routes: const [],
    );
    final container = ProviderContainer(
      overrides: [
        stationDatasetProvider.overrideWith((ref) async => dataset),
      ],
    );
    addTearDown(container.dispose);

    final governorates = await container.read(governoratesProvider.future);
    final stations = await container.read(stationsProvider.future);
    final planTripStations = await container.read(
      planTripStationsProvider.future,
    );

    expect(
      governorates.map((item) => item.id).toSet(),
      egyptGovernorates.map((item) => item.id).toSet(),
    );
    expect(stations, hasLength(2));
    expect(planTripStations, hasLength(2));
  });

  test('all FINAL stations map to one of the Egyptian governorates', () {
    final dataset = parseTransitDataset(
      File('assets/data/egypt_transit_FINAL.json').readAsStringSync(),
    );
    final governorateNames = egyptGovernorates
        .map((item) => item.name.of('en'))
        .toSet();

    expect(dataset.stations, hasLength(415));
    for (final station in dataset.stations) {
      expect(
        governorateNames,
        contains(station.governorate),
        reason: '${station.nameAr} should map to an Egyptian governorate',
      );
    }
    expect(egyptGovernorateName('EG', 'Maghagha'), 'المنيا');
    expect(egyptGovernorateName('EG', 'Samalut'), 'المنيا');
    expect(egyptGovernorateName('EG', 'Beni Mazar'), 'المنيا');
  });

  test('FINAL station without GPS remains in its mapped governorate', () {
    final data = Map<String, dynamic>.from(
      jsonDecode(
            File('assets/data/egypt_transit_FINAL.json').readAsStringSync(),
          )
          as Map<String, dynamic>,
    );
    final records = List<dynamic>.from(data['stations'] as List);
    final stationIndex = records.indexWhere(
      (record) =>
          (record as Map<String, dynamic>)['name'] == 'مغاغة',
    );
    final stationData = Map<String, dynamic>.from(
      records[stationIndex] as Map<String, dynamic>,
    )
      ..remove('lat')
      ..remove('lng');
    records[stationIndex] = stationData;
    data['stations'] = records;

    final dataset = parseTransitDataset(jsonEncode(data));
    final station = dataset.stations.singleWhere(
      (item) => item.nameAr == 'مغاغة',
    );

    expect(dataset.stations, hasLength(415));
    expect(station.hasCoordinates, isFalse);
    expect(station.governorate, 'Minya');
  });
}
