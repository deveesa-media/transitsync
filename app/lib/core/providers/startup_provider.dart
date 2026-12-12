import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'local_transit_provider.dart';
import 'settings_provider.dart';
import 'transit_data_provider.dart';
import '../utils/non_fatal_error.dart';

final startupReadinessProvider = FutureProvider<void>((ref) async {
  ref.read(settingsProvider);
  ref.read(placesProvider);

  await Future.wait<void>([_waitForFonts(), _waitForTransitDataset(ref)]);
});

Future<void> _waitForFonts() async {
  try {
    await GoogleFonts.pendingFonts();
  } on Object catch (error, stackTrace) {
    reportNonFatalError(
      error,
      stackTrace: stackTrace,
      operation: 'Waiting for bundled font assets',
    );
  }
}

Future<void> _waitForTransitDataset(Ref ref) async {
  try {
    await ref.read(transitDatasetProvider.future);
  } on Object catch (error, stackTrace) {
    reportNonFatalError(
      error,
      stackTrace: stackTrace,
      operation: 'Waiting for transit data at startup',
    );
  }
}
