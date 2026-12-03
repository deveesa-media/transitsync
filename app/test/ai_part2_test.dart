import 'package:app/ai/leave_now.dart';
import 'package:app/ai/pattern.dart';
import 'package:app/ai/pattern_service.dart';
import 'package:app/ai/savings.dart';
import 'package:app/ai/calendar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Calendar', () {
    test('maps Thu Fri Sat and all slot edges', () {
      expect(dayKeyFromWeekday(DateTime(2026, 12, 3).weekday), DayKey.thu);
      expect(dayKeyFromWeekday(DateTime(2026, 12, 4).weekday), DayKey.fri);
      expect(dayKeyFromWeekday(DateTime(2026, 12, 5).weekday), DayKey.sat);
      expect(hourSlotAt(5), HourSlot.earlyMorning);
      expect(hourSlotAt(6), HourSlot.morning);
      expect(hourSlotAt(9), HourSlot.morning);
      expect(hourSlotAt(10), HourSlot.midday);
      expect(hourSlotAt(23), HourSlot.night);
      expect(holidayStatus(date: DateTime(2026, 12, 3)), 'unknown');
    });
  });

  group('Leave now', () {
    test('800m 20 minutes away produces prepare', () {
      final now = DateTime(2026, 12, 3, 10, 0);
      final scheduled = now.add(const Duration(minutes: 20));
      final result = shouldLeaveNow(
        distanceMeters: 800,
        scheduledDeparture: scheduled,
        now: now,
        walkingSpeedMetersPerMin: 80,
        predictedDelay: null,
      );
      expect(result.state, LeaveState.prepare);
      expect(result.shouldAlert, isTrue);
      expect(result.leaveBy, now.add(const Duration(minutes: 2)));
    });

    test('100m 60 minutes away is too early', () {
      final now = DateTime(2026, 12, 3, 10);
      final result = shouldLeaveNow(
        distanceMeters: 100,
        scheduledDeparture: now.add(const Duration(minutes: 60)),
        now: now,
        walkingSpeedMetersPerMin: 80,
      );
      expect(result.state, LeaveState.tooEarly);
      expect(result.shouldAlert, isFalse);
    });

    test('1500m 10 minutes away is probably missed', () {
      final now = DateTime(2026, 12, 3, 10);
      final result = shouldLeaveNow(
        distanceMeters: 1500,
        scheduledDeparture: now.add(const Duration(minutes: 10)),
        now: now,
        walkingSpeedMetersPerMin: 80,
      );
      expect(result.state, LeaveState.probablyMissed);
    });

    test('predicted delay does not extend deadline', () {
      final now = DateTime(2026, 12, 3, 10);
      final scheduled = now.add(const Duration(minutes: 20));
      final withDelay = shouldLeaveNow(
        distanceMeters: 800,
        scheduledDeparture: scheduled,
        now: now,
        walkingSpeedMetersPerMin: 80,
        predictedDelay: 15,
      );
      final withoutDelay = shouldLeaveNow(
        distanceMeters: 800,
        scheduledDeparture: scheduled,
        now: now,
        walkingSpeedMetersPerMin: 80,
      );
      expect(withDelay.leaveBy, withoutDelay.leaveBy);
    });

    test('negative distance is invalid', () {
      final now = DateTime(2026, 12, 3);
      final result = shouldLeaveNow(
        distanceMeters: -1,
        scheduledDeparture: now.add(const Duration(minutes: 20)),
        now: now,
        walkingSpeedMetersPerMin: 80,
      );
      expect(result.state, LeaveState.invalid);
    });
  });

  group('User pattern', () {
    test('three searches are frequent; two are not', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = PatternService(prefs);
      await service.setOptIn(true);
      final now = DateTime(2026, 12, 3, 8);
      await service.record(
        fromStationId: 'a',
        toStationId: 'b',
        slot: HourSlot.morning,
        now: now,
      );
      await service.record(
        fromStationId: 'a',
        toStationId: 'b',
        slot: HourSlot.morning,
        now: now,
      );
      expect(
        service.isFrequent(
          fromStationId: 'a',
          toStationId: 'b',
          slot: HourSlot.morning,
          now: now,
        ),
        isFalse,
      );
      await service.record(
        fromStationId: 'a',
        toStationId: 'b',
        slot: HourSlot.morning,
        now: now,
      );
      expect(
        service.isFrequent(
          fromStationId: 'a',
          toStationId: 'b',
          slot: HourSlot.morning,
          now: now,
        ),
        isTrue,
      );
    });

    test('different slots do not merge', () {
      final now = DateTime(2026, 12, 3, 12);
      final entries = PatternCore.record(
        entries: const [],
        fromStationId: 'a',
        toStationId: 'b',
        slot: HourSlot.morning,
        now: now,
      );
      expect(
        PatternCore.isFrequent(
          entries,
          fromStationId: 'a',
          toStationId: 'b',
          slot: HourSlot.midday,
          now: now,
        ),
        isFalse,
      );
    });

    test('entries expire after 90 days', () {
      final seen = DateTime(2026, 1, 1);
      final entries = <PatternEntry>[
        PatternEntry(
          fromStationId: 'a',
          toStationId: 'b',
          slot: HourSlot.morning,
          count: 3,
          lastSeen: seen,
        ),
      ];
      expect(
        PatternCore.expire(entries, seen.add(const Duration(days: 91))),
        isEmpty,
      );
    });

    test('opt-out stores nothing and clearAll wipes', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = PatternService(prefs);
      final now = DateTime(2026, 12, 3);
      await service.record(
        fromStationId: 'a',
        toStationId: 'b',
        slot: HourSlot.morning,
        now: now,
      );
      expect(prefs.getString(PatternCore.storageKey), isNull);
      await service.setOptIn(true);
      await service.record(
        fromStationId: 'a',
        toStationId: 'b',
        slot: HourSlot.morning,
        now: now,
      );
      await service.clearAll();
      expect(prefs.getString(PatternCore.storageKey), isNull);
    });

    test('corrupted JSON ignored', () async {
      SharedPreferences.setMockInitialValues({
        PatternCore.storageKey: '{garbage',
      });
      final prefs = await SharedPreferences.getInstance();
      final service = PatternService(prefs);
      expect(service.load(now: DateTime(2026, 12, 3)), isEmpty);
    });
  });

  group('Savings', () {
    test('published factors calculate positive savings', () {
      final result = calculateSavings(
        km: 10,
        carFactor: EmissionFactors2024.car,
        modeFactor: EmissionFactors2024.train,
      );
      expect(result.savedCo2Kg, closeTo(1.3438, 0.0001));
    });

    test('mode at or above car factor returns zero', () {
      final result = calculateSavings(
        km: 10,
        carFactor: EmissionFactors2024.car,
        modeFactor: EmissionFactors2024.car,
      );
      expect(result.savedCo2Kg, 0);
    });

    test('missing factor is unavailable', () {
      final result = calculateSavings(
        km: 10,
        carFactor: EmissionFactors2024.car,
        modeFactor: EmissionFactors2024.microbus,
      );
      expect(result.sourceStatus, SavingsSourceStatus.unavailable);
      expect(result.savedCo2Kg, isNull);
    });

    test('fuel cost needs user inputs', () {
      expect(
        calculateCarFuelCost(
          km: 10,
          fuelPricePerUnit: null,
          consumptionPer100Km: null,
        ).status,
        SavingsSourceStatus.unavailable,
      );
    });
  });
}
