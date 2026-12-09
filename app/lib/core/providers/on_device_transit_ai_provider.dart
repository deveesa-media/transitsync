import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/on_device_transit_ai_service.dart';
import 'settings_provider.dart';

final onDeviceTransitAiProvider = Provider<OnDeviceTransitAiService>(
  (ref) => OnDeviceTransitAiService(ref.watch(sharedPreferencesProvider)),
);
