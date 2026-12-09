import 'dart:convert';
import 'dart:io';

import 'package:app/core/models/transit_data.dart';
import 'package:app/core/services/api_service.dart';
import 'package:app/core/services/station_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _CountingTransitDataSource implements TransitDataSource {
  _CountingTransitDataSource(this.dataset);

  final TransitDataset dataset;
  var calls = 0;

  @override
  Future<TransitDataset> load() async {
    calls++;
    return dataset;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'default station service loads the canonical 991-station asset',
    () async {
      final dataset = await StationService().load();

      expect(dataset.stations, hasLength(991));
      expect(dataset.meta!.stationCount, 991);
    },
  );

  test('station service caches the shared canonical dataset', () async {
    final dataset = TransitDataset.fromJson(
      jsonDecode(File('assets/data/transit_data.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    final source = _CountingTransitDataSource(dataset);
    final service = StationService(source: source);

    final firstLoad = service.load();
    final secondLoad = service.load();
    expect(identical(firstLoad, secondLoad), isTrue);
    expect(identical(await firstLoad, await secondLoad), isTrue);
    expect(source.calls, 1);
  });
}
