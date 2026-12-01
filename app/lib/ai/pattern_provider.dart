import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/settings_provider.dart';
import 'calendar.dart';
import 'pattern.dart';
import 'pattern_service.dart';

final patternServiceProvider = Provider<PatternService>((ref) {
  return PatternService(ref.watch(sharedPreferencesProvider));
});

final patternEntriesProvider = Provider<List<PatternEntry>>((ref) {
  final service = ref.watch(patternServiceProvider);
  return service.load(now: DateTime.now());
});

final frequentPatternProvider =
    Provider.family<bool, ({String from, String to, HourSlot slot})>((
      ref,
      route,
    ) {
      final service = ref.watch(patternServiceProvider);
      return service.isFrequent(
        fromStationId: route.from,
        toStationId: route.to,
        slot: route.slot,
        now: DateTime.now(),
      );
    });
