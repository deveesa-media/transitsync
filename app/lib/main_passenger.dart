import 'package:flutter/widgets.dart';

import 'passenger/passenger_app.dart';

/// Passenger app entry point.
/// Run: flutter run -t lib/main_passenger.dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TransitSyncApp());
}
