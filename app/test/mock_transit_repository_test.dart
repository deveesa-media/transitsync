import 'package:app/core/data/mock_transit_repository.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/trip.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final repo = MockTransitRepository(latency: Duration.zero);

  test('searchTrips returns options for two different stations', () async {
    final trips = await repo.searchTrips(
      const TripQuery(fromId: 'maadi', toId: 'sadat', departMinuteOfDay: 8 * 60),
    );
    expect(trips, isNotEmpty);
    expect(trips.first.totalMinutes, greaterThan(0));
  });

  test('searchTrips returns nothing when from == to', () async {
    final trips = await repo.searchTrips(
      const TripQuery(fromId: 'maadi', toId: 'maadi', departMinuteOfDay: 480),
    );
    expect(trips, isEmpty);
  });

  test('getTrip rebuilds the same trip from its id', () async {
    final trips = await repo.searchTrips(
      const TripQuery(fromId: 'helwan', toId: 'giza', departMinuteOfDay: 600),
    );
    final again = await repo.getTrip(trips.first.id);
    expect(again?.id, trips.first.id);
  });

  test('getTrip returns null for a broken id', () async {
    expect(await repo.getTrip('nonsense'), isNull);
  });

  test('LocalizedText falls back to English', () {
    const name = LocalizedText({'en': 'Maadi', 'ar': 'المعادي'});
    expect(name.of('ar'), 'المعادي');
    expect(name.of('fr'), 'Maadi');
  });

  test('performance metrics report a positive improvement', () async {
    final metrics = await repo.getPerformance();
    for (final metric in metrics) {
      expect(metric.improvementPercent, greaterThan(0));
    }
  });
}
