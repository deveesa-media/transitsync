import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local_transit_provider.dart';
import 'settings_provider.dart';

final startupReadinessProvider = FutureProvider<void>((ref) async {
  ref.read(settingsProvider);
  ref.read(placesProvider);
});
