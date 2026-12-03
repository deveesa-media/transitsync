import 'dart:async';

import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/startup_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('startup readiness does not wait for remote transit data', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final pendingTransitData = Completer<void>();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        transitDatasetProvider.overrideWith((ref) async {
          await pendingTransitData.future;
          throw StateError('Test transit data should remain pending.');
        }),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(startupReadinessProvider.future)
        .timeout(const Duration(seconds: 1));
    expect(pendingTransitData.isCompleted, isFalse);
  });
}
