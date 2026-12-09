import 'dart:convert';

import 'package:app/offline_submission_app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late OfflineTransitData data;

  setUpAll(() async {
    final contents = await rootBundle.loadString(
      'assets/data/egypt_transit_FINAL.json',
    );
    data = OfflineTransitData.fromJson(
      jsonDecode(contents) as Map<String, dynamic>,
    );
  });

  test('FINAL direct trips retain their recorded fares', () {
    final cairo = data.stationNamed('القاهرة');
    final giza = data.stationNamed('الجيزة');

    expect(cairo, isNotNull);
    expect(giza, isNotNull);
    final journey = data.journey(cairo!.id, giza!.id);
    expect(journey, isNotNull);
    expect(journey!.noDirectTrain, isFalse);
    expect(journey.legs, hasLength(1));
    expect(journey.legs.single.from.name, 'القاهرة');
    expect(journey.legs.single.to.name, 'الجيزة');
    expect(journey.legs.single.firstClassEgp, 110);
    expect(journey.legs.single.secondClassEgp, 110);
  });

  test(
    'only stations with source-backed coordinates appear as map markers',
    () {
      expect(data.verifiedMapStations, hasLength(412));
      expect(data.stationsWithoutVerifiedCoordinates, isNotEmpty);
      expect(data.journeyStations, hasLength(415));
      expect(
        data.stationsWithoutVerifiedCoordinates.every(
          (station) => !station.hasVerifiedCoordinates,
        ),
        isTrue,
      );
    },
  );

  testWidgets('demo reports its unrecorded legacy station pair', (
    tester,
  ) async {
    await tester.pumpWidget(OfflineDemoApp(data: Future.value(data)));
    await tester.tap(find.text('Demo: Minya -> Alexandria'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not load the demo:'), findsOneWidget);
    expect(find.textContaining('not in the master'), findsOneWidget);
  });
}
