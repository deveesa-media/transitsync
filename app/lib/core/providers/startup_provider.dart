import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'local_transit_provider.dart';
import 'settings_provider.dart';
import 'transit_data_provider.dart';

final startupReadinessProvider = FutureProvider<void>((ref) async {
  ref.read(settingsProvider);
  ref.read(placesProvider);

  await Future.wait<void>([_waitForFonts(), _waitForTransitDataset(ref)]);
});

Future<void> _waitForFonts() async {
  try {
    await GoogleFonts.pendingFonts();
  } on Object catch (error, stackTrace) {
    debugPrint('Splash font readiness failed: $error\n$stackTrace');
  }
}

Future<void> _waitForTransitDataset(Ref ref) async {
  try {
    await ref.read(transitDatasetProvider.future);
  } on Object catch (error, stackTrace) {
    debugPrint('Splash transit data readiness failed: $error\n$stackTrace');
  }
}
