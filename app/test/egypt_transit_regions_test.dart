import 'package:app/core/data/demo_transit_stations.dart';
import 'package:app/core/data/plan_trip_regions.dart';
import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/utils/egypt_transit_regions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Greater Cairo aliases are normalized into one region', () {
    for (final city in ['Cairo 81', 'Egypt 100', 'Giza 17', 'Shubra 2']) {
      expect(egyptTransitCityGroup('EG', city), greaterCairoRegionName);
    }
    expect(egyptTransitCityGroup('EG', 'Alexandria 10'), 'Alexandria 10');
    expect(egyptTransitCityGroup('US', 'Cairo 81'), 'Cairo 81');
  });

  test('trip planning exposes exactly the requested regions', () {
    expect(planTripRegions.map((region) => region.governorate.id), [
      'greater-cairo',
      'alexandria',
      'minya',
      'assiut',
      'port-said',
      'ismailia',
      'suez',
    ]);
  });

  test('demo fallbacks fill only missing monorail and BRT modes', () {
    final fallbacks = withDemoPlanTripStations(const []);
    expect(
      fallbacks
          .where((station) => station.isDemo)
          .map((station) => station.modes.single)
          .toSet(),
      {TransitMode.monorail, TransitMode.brt},
    );

    const existingBrt = Station(
      id: 'real-brt',
      name: LocalizedText({'ar': 'محطة حقيقية'}),
      governorateId: 'cairo',
      modes: [TransitMode.brt],
    );
    final completed = withDemoPlanTripStations([existingBrt]);
    expect(
      completed.where((station) => station.modes.contains(TransitMode.brt)),
      hasLength(1),
    );
    expect(
      completed.where(
        (station) => station.modes.contains(TransitMode.monorail),
      ),
      isNotEmpty,
    );
  });

  test('map fallback stations are marked as demo data', () {
    final stations = withDemoMapStations(const []);
    expect(stations, isNotEmpty);
    expect(stations.every((station) => station.isDemo), isTrue);
    expect(
      stations.expand((station) => station.types).toSet(),
      containsAll({TransportType.monorail, TransportType.brt}),
    );
  });
}
