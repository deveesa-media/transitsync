import 'dart:math';

import 'package:app/ai/calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SYNTHETIC SIMULATION: estimator beats zero on patterned data', () {
    final random = Random(20261203);
    final patterned = <_Observation>[];
    for (var day = 1; day <= 100; day++) {
      final date = DateTime(2026, 1, 1).add(Duration(days: day));
      patterned.add(
        _Observation(
          date: date,
          slot: hourSlotAt(8),
          actualDelay: 8 + random.nextInt(5),
        ),
      );
    }
    final split = (patterned.length * 0.8).floor();
    final train = patterned.take(split).toList();
    final holdout = patterned.skip(split).toList();
    var estimatorError = 0.0;
    var zeroError = 0.0;
    for (final observation in holdout) {
      final sameSlot = train
          .where((item) => item.slot == observation.slot)
          .map((item) => item.actualDelay)
          .toList();
      final estimate = sameSlot.isEmpty
          ? 0
          : (sameSlot.reduce((a, b) => a + b) / sameSlot.length).round();
      estimatorError += (estimate - observation.actualDelay).abs();
      zeroError += observation.actualDelay.abs();
    }
    final estimatorMae = estimatorError / holdout.length;
    final zeroMae = zeroError / holdout.length;
    debugPrint(
      'SYNTHETIC patterned estimator MAE=$estimatorMae; naive zero MAE=$zeroMae',
    );
    expect(estimatorMae, lessThan(zeroMae - 5));
  });

  test(
    'SYNTHETIC SIMULATION: estimator is not worse than zero by 1 min on noise',
    () {
      final random = Random(20261203);
      final observations = <_Observation>[];
      for (var day = 1; day <= 100; day++) {
        final date = DateTime(2026, 1, 1).add(Duration(days: day));
        observations.add(
          _Observation(
            date: date,
            slot: hourSlotAt(8),
            actualDelay: random.nextInt(21),
          ),
        );
      }
      final split = (observations.length * 0.8).floor();
      final train = observations.take(split).toList();
      final holdout = observations.skip(split).toList();
      var estimatorError = 0.0;
      var zeroError = 0.0;
      for (final observation in holdout) {
        final values = train
            .where((item) => item.slot == observation.slot)
            .map((item) => item.actualDelay)
            .toList();
        final estimate = values.isEmpty
            ? 0
            : (values.reduce((a, b) => a + b) / values.length).round();
        estimatorError += (estimate - observation.actualDelay).abs();
        zeroError += observation.actualDelay.abs();
      }
      final estimatorMae = estimatorError / holdout.length;
      final zeroMae = zeroError / holdout.length;
      debugPrint(
        'SYNTHETIC noise estimator MAE=$estimatorMae; naive zero MAE=$zeroMae',
      );
      expect(estimatorMae, lessThanOrEqualTo(zeroMae + 1));
    },
  );
}

class _Observation {
  const _Observation({
    required this.date,
    required this.slot,
    required this.actualDelay,
  });

  final DateTime date;
  final HourSlot slot;
  final int actualDelay;
}
