import 'package:app/core/data/plan_trip_regions.dart';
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
}
