import 'package:flutter/widgets.dart';

import 'core/config/firebase_setup.dart';
import 'passenger/passenger_app.dart';

/// Passenger app entry point.
/// Run: flutter run -t lib/main_passenger.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeTransitFirebase();
  runApp(const TransitSyncApp());
}
