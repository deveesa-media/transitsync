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

  test('governorate search normalizes Cairo and Alexandria spellings', () {
    bool matches(String query, String name) =>
        normalizeArabic(name).contains(normalizeArabic(query));
    expect(matches('القاهره', 'القاهرة'), isTrue);
    expect(matches('اسكندرية', 'الإسكندرية'), isTrue);
  });
}
