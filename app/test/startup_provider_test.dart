import 'dart:async';

import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/startup_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'startup readiness waits for transit data, including an error result',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final pendingTransitData = Completer<void>();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith((ref) async {
            await pendingTransitData.future;
            throw StateError('Expected test transit data failure.');
          }),
        ],
      );
      addTearDown(container.dispose);

      final readiness = container.read(startupReadinessProvider.future);
      var readinessCompleted = false;
      unawaited(
        readiness.then<void>((_) {
          readinessCompleted = true;
        }),
      );
      await Future<void>.delayed(Duration.zero);
      expect(readinessCompleted, isFalse);

      pendingTransitData.complete();
      await readiness.timeout(const Duration(seconds: 1));
      expect(pendingTransitData.isCompleted, isTrue);
    },
  );

  test('a broken FINAL asset resolves to an empty passenger dataset', () async {
    final container = ProviderContainer(
      overrides: [
        apiServiceProvider.overrideWithValue(
          ApiService(finalSource: _FailingFinalDataSource()),
        ),
      ],
    );
    addTearDown(container.dispose);

    final dataset = await container.read(transitDatasetProvider.future);

    expect(dataset.stations, isEmpty);
    expect(dataset.lines, isEmpty);
    expect(dataset.routes, isEmpty);
  });
}

class _FailingFinalDataSource implements FinalTransitDataSource {
  @override
  Future<FinalTransitDataset> load() async {
    throw const ApiException('Test FINAL asset failure.');
  }
}
