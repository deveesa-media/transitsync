import 'package:app/core/services/carbon_impact_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('persists actual trip details once and summarizes them', () async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'transitsync.carbon_impact.v2',
      '[{"tripId":"old","netSavingsKgCo2e":1.25,"recordedAt":"2026-11-29T00:00:00Z"}]',
    );
    final service = CarbonImpactService(preferences);

    expect(service.load(), isEmpty);
    expect(
      await service.recordCompletedJourney(
        tripId: 'trip-1',
        distanceKm: 10.5,
        durationMinutes: 42,
        ticketFareEgp: 12,
        alternativeFareEgp: 45,
        mode: 'train',
        co2SavedKg: 1.41,
      ),
      isTrue,
    );
    expect(
      await service.recordCompletedJourney(
        tripId: 'trip-1',
        distanceKm: 10.5,
        durationMinutes: 42,
        ticketFareEgp: 12,
        alternativeFareEgp: 45,
        mode: 'train',
        co2SavedKg: 1.41,
      ),
      isFalse,
    );
    expect(
      await service.recordCompletedJourney(
        tripId: 'trip-2',
        distanceKm: 5,
        durationMinutes: 20,
        ticketFareEgp: 8,
        alternativeFareEgp: 20,
        mode: 'metro',
        co2SavedKg: 0.71,
      ),
      isTrue,
    );

    final reopened = CarbonImpactService(await SharedPreferences.getInstance());
    final summary = reopened.summarize();
    expect(reopened.load(), hasLength(2));
    expect(summary.journeyCount, 2);
    expect(summary.moneySavedEgp, 45);
    expect(summary.co2SavedKg, closeTo(2.12, 0.0001));
    expect(summary.distanceKm, 15.5);
    expect(summary.durationMinutes, 62);
  });

  test('keeps CO2 unavailable if any saved journey lacks a factor', () async {
    final service = CarbonImpactService(await SharedPreferences.getInstance());
    await service.recordCompletedJourney(
      tripId: 'unsupported-mode-trip',
      distanceKm: 4,
      durationMinutes: 18,
      ticketFareEgp: 7,
      alternativeFareEgp: 25,
      mode: 'microbus',
      co2SavedKg: null,
    );

    expect(service.summarize().co2SavedKg, isNull);
  });

  test('rejects invalid journey values instead of storing them', () async {
    final service = CarbonImpactService(await SharedPreferences.getInstance());

    await expectLater(
      service.recordCompletedJourney(
        tripId: '',
        distanceKm: 1,
        durationMinutes: 10,
        ticketFareEgp: 1,
        alternativeFareEgp: 5,
        mode: 'train',
        co2SavedKg: 1,
      ),
      throwsArgumentError,
    );
    await expectLater(
      service.recordCompletedJourney(
        tripId: 'invalid-distance',
        distanceKm: double.nan,
        durationMinutes: 10,
        ticketFareEgp: 1,
        alternativeFareEgp: 5,
        mode: 'train',
        co2SavedKg: 1,
      ),
      throwsArgumentError,
    );
    await expectLater(
      service.recordCompletedJourney(
        tripId: 'invalid-fare',
        distanceKm: 1,
        durationMinutes: 10,
        ticketFareEgp: -1,
        alternativeFareEgp: 5,
        mode: 'train',
        co2SavedKg: 1,
      ),
      throwsArgumentError,
    );
  });
}
