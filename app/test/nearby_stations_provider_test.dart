import 'dart:convert';
import 'dart:io';

import 'package:app/core/data/json_transit_repository.dart';
import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/nearby_stations_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Station _station(
  String id,
  String governorateId, {
  TransitMode mode = TransitMode.metro,
}) => Station(
  id: id,
  name: LocalizedText({'en': id}),
  governorateId: governorateId,
  latitude: 28,
  longitude: 30,
  modes: [mode],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'shows governorate-sorted fallback stations without a GPS position',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final stations = [
        _station('cairo', 'cairo'),
        _station('Maghagha', 'minya', mode: TransitMode.train),
        for (var index = 0; index < 21; index++)
          _station('minya-$index', 'minya'),
      ];
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          localNearbyStationsProvider.overrideWith((ref) async => stations),
        ],
      );
      addTearDown(container.dispose);

      await container.read(localNearbyStationsProvider.future);
      final results = container.read(nearestStationsProvider).requireValue;

      expect(results, hasLength(20));
      expect(results.first.station.governorateId, 'minya');
      expect(results.any((result) => result.station.id == 'Maghagha'), isTrue);
      expect(
        results.any(
          (result) => result.station.modes.contains(TransitMode.train),
        ),
        isTrue,
      );
      expect(results.every((result) => !result.locationAvailable), isTrue);
    },
  );

  test(
    'includes rail stations in fallback suggestions and shows all modes',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final dataset = TransitDataset.fromJson(
        jsonDecode(File('assets/data/transit_data.json').readAsStringSync())
            as Map<String, dynamic>,
      );
      final fixtureStations = await JsonTransitRepository(dataset: dataset)
          .getStations();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          localNearbyStationsProvider.overrideWith(
            (ref) async => fixtureStations,
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(localNearbyStationsProvider.future);
      final stations = container.read(localNearbyStationsProvider).requireValue;
      final results = container.read(nearestStationsProvider).requireValue;
      final maghagha = stations.singleWhere(
        (station) => station.name.of('ar') == 'مغاغة',
      );

      expect(maghagha.modes, contains(TransitMode.train));
      expect(maghagha.latitude, closeTo(28.65, 0.01));
      expect(maghagha.longitude, closeTo(30.84, 0.01));
      expect(stations.every((station) => station.modes.isNotEmpty), isTrue);
      expect(
        results.any((result) => result.station.name.of('ar') == 'مغاغة'),
        isTrue,
      );
      expect(container.read(nearbyStationsProvider).modeFilter, isNull);
    },
  );
}
