import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unverified route data is archived outside the app assets', () {
    final backup = jsonDecode(
      File(r'..\backups\unverified_transit_routes.disabled.json')
          .readAsStringSync(),
    ) as Map<String, dynamic>;
    final metadata = backup['metadata'] as Map<String, dynamic>;
    final counts = metadata['counts'] as Map<String, dynamic>;
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(metadata['status'], 'disabled');
    expect(metadata['not_for_application_runtime'], isTrue);
    expect(counts['route_only_routes'], 3489);
    expect(counts['unverified_train_routes'], 46);
    expect(backup['route_only_routes'], hasLength(3489));
    expect(backup['unverified_train_routes'], hasLength(46));
    expect(pubspec, isNot(contains('egypt_transit_UNVERIFIED.json')));
    expect(pubspec, isNot(contains('assets/data/transit_data.json')));
    expect(pubspec, isNot(contains('assets/data/stations.json')));
  });

  test('the unverified OSM seed is disabled and retained for reference', () {
    final seed = jsonDecode(
      File(r'..\backups\egypt_transit_seed.disabled.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final routeGroups = seed['routes'] as Map<String, dynamic>;
    final routeCount = routeGroups.values.fold<int>(
      0,
      (total, routes) => total + (routes as List).length,
    );
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect((seed['stations'] as List), hasLength(1304));
    expect(routeCount, 45);
    expect(pubspec, isNot(contains('assets/data/egypt_transit_seed.json')));
  });
}
