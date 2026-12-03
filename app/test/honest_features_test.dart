import 'package:app/ai/honest_features.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('delay 15 leaves earlier than delay 0', () {
    final now = DateTime(2026, 12, 3, 10);
    final scheduled = now.add(const Duration(minutes: 20));
    final zero = evaluateTrainDelayScenario(
      scheduledDeparture: scheduled,
      now: now,
      walkingMinutes: 18,
      delayMinutes: 0,
    );
    final late = evaluateTrainDelayScenario(
      scheduledDeparture: scheduled,
      now: now,
      walkingMinutes: 18,
      delayMinutes: 15,
    );
    expect(late.leaveAt.isBefore(zero.leaveAt), isTrue);
  });

  test('100km carbon estimate is in the requested range', () {
    final estimate = estimateCarbonSavedKg(distanceKm: 100);
    expect(estimate, inInclusiveRange(2.0, 3.5));
  });

  test('unknown distance returns unavailable estimate', () {
    expect(estimateCarbonSavedKg(distanceKm: null), -1);
  });

  test('OpenStreetMap coverage is derived and honest', () {
    final coverage = calculateOsmCoverage(
      osmStationsByGovernorate: const {
        'Cairo': 180,
        'Luxor': 6,
        'North Sinai': 2,
      },
      totalGovernorates: 27,
      thresholdN: 5,
    );
    expect(coverage, isNotNull);
    expect(coverage!.percentage, inInclusiveRange(0, 100));
    expect(coverage.thresholdN, greaterThan(0));
  });
}
